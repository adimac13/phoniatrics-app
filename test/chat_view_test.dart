import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/chat/chat_view.dart';

void main() {
  testWidgets('tapping a chat hint sends it and shows the HTTP error', (
    tester,
  ) async {
    await tester.pumpWidget(
      SettingsScope(
        settingsController: SettingsController(),
        child: const MaterialApp(home: ChatView()),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    final question = find.text("Jak mogę dbać o swój głos?");
    final answer = find.text('Server error: 400'); // Assume the server is down

    expect(question, findsOneWidget);
    expect(answer, findsNothing);

    await tester.ensureVisible(question);
    await tester.tap(question);
    await tester.pump(const Duration(milliseconds: 400));
    expect(answer, findsOneWidget);
    expect(question, findsNWidgets(2));
  });
}
