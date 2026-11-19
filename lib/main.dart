import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/phoniatrics_app.dart';
import 'package:phoniatrics_app/features/exercises/progress/progress_store.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();


  //TODo it should be done outside main
  final settingsController = SettingsController();
  await settingsController.init();

  final (
    weekSummary,
    completedExercises,
    lastResetDate_weekSummary,
    lastResetDate_completedExercises,
  ) = await readData();
  final exerciseProgress = ExerciseProgress(
    completedExercises: completedExercises,
    weekSummary: weekSummary,
    lastResetDate_weekSummary: lastResetDate_weekSummary,
    lastResetDate_completedExercises: lastResetDate_completedExercises,
  );

  initializeDateFormatting().then(
    (_) => runApp(
      PhoniatricsApp(
        settingsController: settingsController,
        exerciseProgress: exerciseProgress,
      ),
    ),
  );
}
