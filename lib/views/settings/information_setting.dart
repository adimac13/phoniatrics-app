import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/settings/setting_title.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';

class InformationSetting extends StatelessWidget {
  final ProgresState? progresState;
  const InformationSetting({super.key, this.progresState});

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
              AppText.heading2(textPL: "Sprawdź przechowywane informacje", textENG: "Check stored information"),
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
  void _showInformationDialog(BuildContext context) {
    final information = SettingsScope.of(context).settingsMap;
    String informationText = information.entries.map((e) => '${e.key}: ${e.value}').join('\n');
    informationText += '\n${progresState!.progressInformation.entries.map((e) => '${e.key}: ${e.value}').join('\n')}';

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
              onPressed: () {
                progresState!.forceResetStatistics();
                SettingsScope.of(context).resetSettings();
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
