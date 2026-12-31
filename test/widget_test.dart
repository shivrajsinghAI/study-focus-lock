import 'package:flutter/material.dart' show TextField;
import 'package:flutter_test/flutter_test.dart';
import 'package:study_focus_lock/main.dart';

void main() {
  testWidgets('starts a focus session after passcode confirmation',
      (tester) async {
    await tester.pumpWidget(const StudyFocusApp());

    await tester.enterText(find.byType(TextField).at(0), '2468');
    await tester.enterText(find.byType(TextField).at(1), '2468');
    await tester.tap(find.text('Start focus session'));
    await tester.pump();

    expect(find.text('You’re in focus mode'), findsOneWidget);
    expect(find.text('25:00'), findsOneWidget);

    await tester.tap(find.text('End session with passcode'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, '2468');
    await tester.tap(find.text('Unlock'));
    await tester.pumpAndSettle();

    expect(find.text('Make room to focus'), findsOneWidget);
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
