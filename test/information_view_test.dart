import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/information/information_view.dart';

void main() {
  testWidgets('tapping a question shows and hides its answer', (tester) async {
    await tester.pumpWidget(
      SettingsScope(
        settingsController: SettingsController(),
        child: const MaterialApp(home: InformationView()),
      ),
    );

    final question = find.text(
      'Co jest brane pod uwagę podczas oceny zdrowia głosu?',
    );
    final answer = find.textContaining('MFCC');

    expect(question, findsOneWidget);
    expect(answer, findsNothing);

    await tester.ensureVisible(question);
    await tester.tap(question);
    await tester.pumpAndSettle();
    expect(answer, findsOneWidget);

    await tester.ensureVisible(question);
    await tester.tap(question);
    await tester.pumpAndSettle();
    expect(answer, findsNothing);
  });
}