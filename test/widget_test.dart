import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:study_focus_lock/main.dart';

void main() {
  testWidgets('requires the correct passcode to end a session', (tester) async {
    await tester.pumpWidget(const StudyFocusApp());

    await tester.enterText(find.byType(TextField).at(0), '2468');
    await tester.enterText(find.byType(TextField).at(1), '2468');
    await tester.tap(find.text('Start focus session'));
    await tester.pump();

    expect(find.text('You’re in focus mode'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);

    await tester.tap(find.text('End session with passcode'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '1357');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('You’re in focus mode'), findsOneWidget);
    expect(find.text('That passcode is not correct.'), findsOneWidget);

    await tester.tap(find.text('End session with passcode'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '2468');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('Make room to focus'), findsOneWidget);
  });

  testWidgets('completes a session when its countdown reaches zero',
      (tester) async {
    await tester.pumpWidget(const StudyFocusApp());
    await tester.enterText(find.byType(TextField).at(0), '2468');
    await tester.enterText(find.byType(TextField).at(1), '2468');
    await tester.tap(find.text('Start focus session'));
    await tester.pump();

    await tester.pump(const Duration(minutes: 25));
    await tester.pumpAndSettle();

    expect(find.text('Session complete'), findsOneWidget);
    expect(find.text('You’re in focus mode'), findsNothing);
  });

  testWidgets('rejects a mismatched passcode confirmation', (tester) async {
    await tester.pumpWidget(const StudyFocusApp());

    await tester.enterText(find.byType(TextField).at(0), '2468');
    await tester.enterText(find.byType(TextField).at(1), '1357');
    await tester.tap(find.text('Start focus session'));
    await tester.pump();

    expect(find.text('Those passcodes do not match.'), findsOneWidget);
    expect(find.text('You’re in focus mode'), findsNothing);
  });
}
