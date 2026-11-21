import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/prevention/widgets/voice_history_calendar.dart';
import 'package:phoniatrics_app/features/prevention/widgets/weekly_exercise_chart.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/prevention/widgets/notification_settings_tile.dart';

class PreventionView extends StatefulWidget {
  final ExerciseProgress exerciseProgress;
  const PreventionView({super.key, required this.exerciseProgress});

  @override
  State<PreventionView> createState() => _PreventionViewState();
}

class _PreventionViewState extends State<PreventionView> {
  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    // TODO For now it is hardcoded here. Later it will be loaded from Voice Test module

    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: "Profilaktyka",
        titleENG: "Prevention",
      ),
      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.title(
                  textPL: "Powiadomienia",
                  textENG: "Notifications",
                ),
                NotificationSettingsTile(isPolish: isPolish),
                const SizedBox(height: 16),
                AppText.title(textPL: "Podsumowanie", textENG: "Summary"),
                const SizedBox(height: 16),
                WeeklyExerciseChart(exerciseProgress: widget.exerciseProgress),

                const SizedBox(height: 16),
                VoiceHistoryCalendar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
