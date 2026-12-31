import 'dart:async';
import 'dart:ui' show FontFeature;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const StudyFocusApp());
}

class StudyFocusApp extends StatelessWidget {
  const StudyFocusApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF5267D8);
    return MaterialApp(
      title: 'Study Focus',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F7FB),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const FocusHomePage(),
    );
  }
}

class FocusHomePage extends StatefulWidget {
  const FocusHomePage({super.key});

  @override
  State<FocusHomePage> createState() => _FocusHomePageState();
}

class _FocusHomePageState extends State<FocusHomePage>
    with WidgetsBindingObserver {
  final _passcodeController = TextEditingController();
  final _confirmController = TextEditingController();
  int _selectedMinutes = 25;
  int _secondsRemaining = 0;
  DateTime? _sessionEndsAt;
  String? _sessionPasscode;
  String? _setupError;
  bool _isActive = false;
  bool _justCompleted = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _passcodeController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _isActive) {
      _updateCountdown();
    }
  }

  void _startSession() {
    final passcode = _passcodeController.text;
    if (!RegExp(r'^\d{4,12}$').hasMatch(passcode)) {
      setState(() => _setupError = 'Choose a passcode with 4–12 digits.');
      return;
    }
    if (passcode != _confirmController.text) {
      setState(() => _setupError = 'Those passcodes do not match.');
      return;
    }

    FocusScope.of(context).unfocus();
    _timer?.cancel();
    _sessionEndsAt = DateTime.now().add(Duration(minutes: _selectedMinutes));
    setState(() {
      _setupError = null;
      _sessionPasscode = passcode;
      _secondsRemaining = _selectedMinutes * 60;
      _isActive = true;
      _justCompleted = false;
      _passcodeController.clear();
      _confirmController.clear();
    });
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _updateCountdown(),
    );
  }

  void _updateCountdown() {
    final endsAt = _sessionEndsAt;
    if (!mounted || !_isActive || endsAt == null) return;

    final remainingDuration = endsAt.difference(DateTime.now());
    if (remainingDuration <= Duration.zero) {
      _finishSession(completed: true);
      return;
    }
    final remaining =
        (remainingDuration.inMilliseconds / Duration.millisecondsPerSecond)
            .ceil();
    if (remaining != _secondsRemaining) {
      setState(() => _secondsRemaining = remaining);
    }
  }

  void _finishSession({required bool completed}) {
    _timer?.cancel();
    setState(() {
      _sessionEndsAt = null;
      _sessionPasscode = null;
      _secondsRemaining = 0;
      _isActive = false;
      _justCompleted = completed;
    });
  }

  Future<void> _requestEarlyEnd() async {
    final enteredPasscode = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => const _UnlockDialog(),
    );
    if (!mounted || enteredPasscode == null) return;

    if (enteredPasscode != _sessionPasscode) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('That passcode is not correct.')),
        );
      return;
    }

    _finishSession(completed: false);
  }

  String get _timeLabel {
    final minutes = (_secondsRemaining ~/ 60).toString().padLeft(2, '0');
    final seconds = (_secondsRemaining % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 260),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _isActive
                    ? _buildFocusSession()
                    : _buildSetupOrComplete(),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSetupOrComplete() {
    return SingleChildScrollView(
      key: const ValueKey('setup'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 32),
          const Icon(
            Icons.menu_book_rounded,
            size: 44,
            color: Color(0xFF5267D8),
          ),
          const SizedBox(height: 16),
          Text(
            _justCompleted ? 'Session complete' : 'Make room to focus',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            _justCompleted
                ? 'Nice work. Take a short break, then start another session.'
                : 'Choose a study block. Your passcode will let you end it early.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.black54,
                ),
          ),
          const SizedBox(height: 32),
          _buildCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SESSION LENGTH',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        letterSpacing: 1.2,
                        color: Colors.black54,
                      ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 10,
                  children: [25, 50, 90].map((minutes) {
                    return ChoiceChip(
                      label: Text('$minutes min'),
                      selected: _selectedMinutes == minutes,
                      tooltip: 'Select a $minutes minute session',
                      onSelected: (_) =>
                          setState(() => _selectedMinutes = minutes),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: _passcodeController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  obscureText: true,
                  maxLength: 12,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => _clearSetupError(),
                  decoration: const InputDecoration(
                    labelText: 'Create a passcode',
                    hintText: '4–12 digits',
                    counterText: '',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _confirmController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  obscureText: true,
                  maxLength: 12,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => _clearSetupError(),
                  onSubmitted: (_) => _startSession(),
                  decoration: const InputDecoration(
                    labelText: 'Confirm passcode',
                    prefixIcon: Icon(Icons.verified_user_outlined),
                    counterText: '',
                  ),
                ),
                if (_setupError != null) ...[
                  const SizedBox(height: 12),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      _setupError!,
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _startSession,
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text('Start focus session'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const Semantics(
            child: Text(
              'This focus screen only applies inside the app. Your device controls '
              'remain available, and closing the app ends the session.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFocusSession() {
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        key: const ValueKey('focus'),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.spa_outlined,
                  size: 48, color: Color(0xFF5267D8)),
              const SizedBox(height: 24),
              Text(
                'You’re in focus mode',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 10),
              const Text(
                'One thing at a time. You’ve got this.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 38),
              Center(
                child: SizedBox.square(
                  dimension: 224,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox.square(
                        dimension: 224,
                        child: CircularProgressIndicator(
                          value: _secondsRemaining / (_selectedMinutes * 60),
                          strokeWidth: 8,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .primary
                              .withAlpha(30),
                        ),
                      ),
                      Semantics(
                        label: '$_secondsRemaining seconds remaining',
                        child: Text(
                          _timeLabel,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w600,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'of $_selectedMinutes minutes',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.black54),
              ),
              const SizedBox(height: 40),
              OutlinedButton(
                onPressed: _requestEarlyEnd,
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: const Text('End session with passcode'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      child: Padding(padding: const EdgeInsets.all(22), child: child),
    );
  }

  void _clearSetupError() {
    if (_setupError != null) {
      setState(() => _setupError = null);
    }
  }
}

class _UnlockDialog extends StatefulWidget {
  const _UnlockDialog();

  @override
  State<_UnlockDialog> createState() => _UnlockDialogState();
}

class _UnlockDialogState extends State<_UnlockDialog> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('End focus session?'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        obscureText: true,
        maxLength: 12,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          labelText: 'Enter your passcode',
          prefixIcon: Icon(Icons.lock_outline),
          counterText: '',
        ),
        onSubmitted: (_) => Navigator.of(context).pop(_controller.text),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Keep focusing'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: const Text('Unlock'),
        ),
      ],
    );
  }
}
