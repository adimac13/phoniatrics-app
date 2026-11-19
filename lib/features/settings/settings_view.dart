import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'widgets/language_setting.dart';
import 'widgets/theme_setting.dart';
import 'widgets/data_managment_setting.dart';
import 'widgets/display_mode_setting.dart';

class SettingsView extends StatefulWidget {
  final ExerciseProgress? exerciseProgress;
  const SettingsView({super.key, this.exerciseProgress});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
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
