import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/prevention/prevention_view.dart';

void main() {
  testWidgets('turning on notifications keeps the reminder at 18:00', (
    tester,
  ) async {
    await initializeDateFormatting('pl');
    SharedPreferences.setMockInitialValues({});
    tz.initializeTimeZones();
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('dexterous.com/flutter/local_notifications'),
      (_) async => null,
    );
    final settings = SettingsController();
    final today = DateTime.now();
    final exerciseProgress = ExerciseProgress(
      completedExercises: {},
      weekSummary: List.filled(7, 0),
      lastResetDate_weekSummary: today,
      lastResetDate_completedExercises: today,
    );
    await tester.pumpWidget(
      SettingsScope(
        settingsController: settings,
        child: MaterialApp(
          home: PreventionView(exerciseProgress: exerciseProgress),
        ),
      ),
    );

    final notificationsWidget = find.byType(SwitchListTile);
    expect(notificationsWidget, findsOneWidget);
    await tester.ensureVisible(notificationsWidget);
    await tester.tap(notificationsWidget);
    await tester.pumpAndSettle();
    expect(settings.notificationsHour, 18);
    expect(settings.notificationsMinute, 0);

    // Whether charts show proper values is checked in exercises_view_test.dart and voice_test_view_test.dart
  });
}
