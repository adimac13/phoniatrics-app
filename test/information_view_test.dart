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
      'Dlaczego temat chorób głosu jest tak ważny?',
    );
    final answer = find.textContaining('2711');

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