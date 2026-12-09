/// Root application widget configuring [SettingsScope], theme and routing.
library;

import 'package:color_type_converter/color_type_converter.dart';
import 'package:phoniatrics_app/app/app_routes.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/features/home/home_view.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';

/// Root widget that provides [SettingsController] and builds the [MaterialApp].
class PhoniatricsApp extends StatelessWidget {
  final SettingsController settingsController;
  final ExerciseProgress exerciseProgress;

  /// Creates the root app with [settingsController] and [exerciseProgress].
  const PhoniatricsApp({
    super.key,
    required this.settingsController,
    required this.exerciseProgress,
  });

  /// Wraps [MaterialApp] in [SettingsScope] and builds the UI.
  @override
  Widget build(BuildContext context) {
    return SettingsScope(
      settingsController: settingsController,
      child: Builder(
        builder: (context) {
          final mainColor = SettingsScope.of(context).mainColor;

          return MaterialApp(
            theme: ThemeData(
              useMaterial3: false,
              primarySwatch: ColorConverter<MaterialColor>().convert(mainColor),
            ),
            home: HomeView(),
            routes: appRoutes(exerciseProgress),
          );
        },
      ),
    );
  }
}
