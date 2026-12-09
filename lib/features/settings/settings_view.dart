/// Settings screen aggregating language, theme, display mode and data
/// management cards.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'widgets/language_setting.dart';
import 'widgets/theme_setting.dart';
import 'widgets/data_managment_setting.dart';
import 'widgets/display_mode_setting.dart';

/// Displays application configuration cards for language, theme, display mode
/// and data management.
class SettingsView extends StatefulWidget {
  final ExerciseProgress? exerciseProgress;

  /// Creates a [SettingsView] with optional [exerciseProgress] for data
  /// management.
  const SettingsView({super.key, this.exerciseProgress});

  /// Creates the mutable state for [SettingsView].
  @override
  State<SettingsView> createState() => _SettingsViewState();
}

/// State for [SettingsView].
class _SettingsViewState extends State<SettingsView> {
  /// Builds the scrollable settings screen containing all configuration cards.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: 'Ustawienia', titleENG: 'Settings'),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                LanguageSetting(),
                SizedBox(height: 16),
                ThemeSetting(),
                SizedBox(height: 16),
                DisplayModeSetting(),
                SizedBox(height: 16),
                DataManagmentSetting(exerciseProgress: widget.exerciseProgress),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
