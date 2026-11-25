import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:phoniatrics_app/app/phoniatrics_app.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/features/chat/chat_view.dart';
import 'package:phoniatrics_app/features/exercises/exercises_view.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/features/home/menu_tile.dart';
import 'package:phoniatrics_app/features/information/information_view.dart';
import 'package:phoniatrics_app/features/prevention/prevention_view.dart';
import 'package:phoniatrics_app/features/settings/settings_view.dart';
import 'package:phoniatrics_app/features/voice_test/instructions/voice_instructions_view.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() => initializeDateFormatting('pl'));
  setUp(() => SharedPreferences.setMockInitialValues({}));

  final destinations = <String, Type>{
    'Badanie głosu': VoiceInstructionsView,
    'Ćwiczenia głosowe': ExercisesView,
    'Profilaktyka': PreventionView,
    'Czat': ChatView,
    'Ustawienia': SettingsView,
    'Dowiedz się więcej': InformationView,
  };

  for (final entry in destinations.entries) {
    testWidgets('${entry.key} opens ${entry.value}', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(600, 1000);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      final today = DateTime.now();
      await tester.pumpWidget(
        PhoniatricsApp(
          settingsController: SettingsController(),
          exerciseProgress: ExerciseProgress(
            completedExercises: <int>{},
            weekSummary: List<int>.filled(7, 0),
            lastResetDate_weekSummary: today,
            lastResetDate_completedExercises: today,
          ),
        ),
      );

      final tile = find.widgetWithText(MenuTile, entry.key);
      expect(tile, findsOneWidget);

      await tester.ensureVisible(tile);
      await tester.tap(tile);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump();

      expect(find.byType(entry.value), findsOneWidget);
    });
  }
}