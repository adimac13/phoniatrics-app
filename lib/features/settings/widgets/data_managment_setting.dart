/// Settings card for inspecting stored app data and resetting persisted state.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/history/voice_parameters_score_history.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/settings/widgets/setting_title.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';

/// Displays options to inspect locally stored data or clear all app data.
class DataManagmentSetting extends StatelessWidget {
  final ExerciseProgress? exerciseProgress;

  /// Creates a [DataManagmentSetting] optionally linked to [exerciseProgress].
  const DataManagmentSetting({super.key, this.exerciseProgress});

  /// Builds the data management card with inspect and delete action buttons.
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SettingTitle(
            titlePL: 'Zarządzanie danymi',
            titleENG: 'Data Management',
            subtitlePL: 'Zarządzaj informacjami zapisanymi przez aplikację',
            subtitleENG: 'Manage the information stored by the app',
            icon: Icon(
              Icons.storage_outlined,
              size: 27,
              color: Theme.of(context).primaryColor,
            ),
          ),
          const SizedBox(height: 16),
                    Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: AppText.heading2(
                  textPL: "Sprawdź przechowywane informacje",
                  textENG: "Check stored information",
                ),
              ),
              const SizedBox(width: 8),
              Material(
                type: MaterialType.transparency,
                child: IconButton(
                  onPressed: () {
                    _showInformationDialog(context);
                  },
                  style: IconButton.styleFrom(
                    overlayColor: Theme.of(context).primaryColor.withAlpha(50),
                  ),
                  icon: Icon(
                    Icons.info_outline,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText.heading2(textPL: "Usuń dane", textENG: "Delete data"),
              Material(
                type: MaterialType.transparency,
                child: IconButton(
                  onPressed: () {
                    _showDeleteDataDialog(context);
                  },
                  icon: Icon(
                    Icons.delete_outline,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
  /// Loads settings, exercise progress and voice scores, then displays them in
  /// an alert dialog.
  void _showInformationDialog(BuildContext context) async {
    final information = SettingsScope.of(context).settingsMap;
    String informationText = information.entries.map((e) => '${e.key}: ${e.value}').join('\n');
    informationText += '\n${exerciseProgress!.progressInformation.entries.map((e) => '${e.key}: ${e.value}').join('\n')}';
    final voiceParametersScores = await loadVoiceParametersScore();
    informationText += '\nvoice_parameters_scores:';
    informationText +=
        '\n${voiceParametersScores.entries.map((e) => '${e.key}: ${e.value}').join('\n')}';

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: AppText.heading1(textPL: 'Przechowywane informacje', textENG: 'Stored Information'),
          content: AppText.heading2(textPL: informationText, textENG: informationText),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  /// Prompts for confirmation and resets exercise statistics, settings and
  /// voice scores when accepted.
  void _showDeleteDataDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: AppText.heading1(textPL: 'Usuń dane', textENG: 'Delete Data'),
          content: AppText.heading2(
              textPL: 'Czy na pewno chcesz usunąć wszystkie dane?',
              textENG: 'Are you sure you want to delete all data?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                exerciseProgress!.forceResetStatistics();
                SettingsScope.of(context).resetSettings();
                await clearVoiceParametersScores();
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
