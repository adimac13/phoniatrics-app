import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/menu_tile.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class HomeMenuView extends StatelessWidget {
  const HomeMenuView({super.key});

  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';

    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: "Zdrowie głosu", titleENG: "Voice health"),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [SettingsScope.of(context).color1.color, SettingsScope.of(context).color2.color],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                AppText.main(
                  textPL: 'Na co masz ochotę?',
                  textENG: 'What do you want to do?',
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                    children: [
                      MenuTile(
                        title: isPolish ? 'Badanie głosu' : 'Voice test',
                        icon: Icons.record_voice_over_outlined,
                        routeName: '/checking',
                      ),
                      MenuTile(
                        title: isPolish
                            ? 'Ćwiczenia głosowe'
                            : 'Voice excersises',
                        icon: Icons.fitness_center,
                        routeName: '/exerciseRoute',
                      ),
                      MenuTile(
                        title: isPolish ? 'Profilaktyka' : 'Prevention',
                        icon: Icons.health_and_safety,
                        routeName: '/preventionRoute',
                      ),
                      MenuTile(
                        title: isPolish ? 'Czat' : 'Chat',
                        icon: Icons.question_answer_outlined,
                        routeName: '/chatRoute',
                      ),
                      MenuTile(
                        title: isPolish ? 'Ustawienia' : 'Settings',
                        icon: Icons.settings,
                        routeName: '/settingsRoute',
                      ),
                      MenuTile(
                        title: isPolish ? 'Profil użytkownika' : 'User Profile',
                        icon: Icons.person,
                        routeName: '/userProfileRoute',
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
