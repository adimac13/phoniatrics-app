import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';

import 'language_setting.dart';
import 'theme_setting.dart';
import 'information_setting.dart';
import 'display_mode_setting.dart';

class SettingsView extends StatefulWidget {
  final ProgresState? progresState;
  const SettingsView({super.key, this.progresState});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: 'Ustawienia', titleENG: 'Settings'),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              SettingsScope.of(context).color1.color,
              SettingsScope.of(context).color2.color,
            ],
          ),
        ),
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
                InformationSetting(progresState: widget.progresState),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
