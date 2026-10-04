import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'language_setting.dart';
import 'theme_setting.dart';

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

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
            colors: [SettingsScope.of(context).color1, SettingsScope.of(context).color2],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: const [
                LanguageSetting(), //TODO fix so user cant move it
                SizedBox(height: 16),
                ThemeSetting(), //TODO prettier layout
              ],
            ),
          ),
        ),
      ),
    );
  }
}