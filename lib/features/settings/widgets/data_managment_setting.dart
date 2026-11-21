import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/features/voice_test/history/voice_subjective_score_history.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/settings/widgets/setting_title.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';

class DataManagmentSetting extends StatelessWidget {
  final ExerciseProgress? exerciseProgress;
  const DataManagmentSetting({super.key, this.exerciseProgress});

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
  void _showInformationDialog(BuildContext context) async {
    final information = SettingsScope.of(context).settingsMap;
    String informationText = information.entries.map((e) => '${e.key}: ${e.value}').join('\n');
    informationText += '\n${exerciseProgress!.progressInformation.entries.map((e) => '${e.key}: ${e.value}').join('\n')}';
    final voiceSubjectiveScores = await loadVoiceSubjectiveScore();
    informationText += '\nvoice_subjective_scores:';
    informationText += '\n${voiceSubjectiveScores.entries.map((e) => '${e.key}: ${e.value}').join('\n')}';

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

  //TODO Probably data deletion could be handled more ellegnat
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
                await clearVoiceSubjectiveScores();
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
