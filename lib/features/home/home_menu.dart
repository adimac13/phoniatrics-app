/// Home screen navigation menu.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/home/menu_tile.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/app/settings/display_mode.dart';

/// Renders navigation [MenuTile] items adapted to display mode and language.
class HomeMenu extends StatelessWidget {
  /// Creates a [HomeMenu].
  const HomeMenu({super.key});

  /// Builds the vertical list of core menu tiles for simplified display mode,
  /// using Polish labels when [isPolish] is true.
  Widget simplifiedLayout(bool isPolish) {
    return Expanded(
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            SizedBox(height: 20),
            MenuTile(
              title: isPolish ? 'Badanie głosu' : 'Voice test',
              icon: Icons.record_voice_over_outlined,
              routeName: '/checking',
            ),
            MenuTile(
              title: isPolish ? 'Ćwiczenia głosowe' : 'Voice excersises',
              icon: Icons.fitness_center,
              routeName: '/exerciseRoute',
            ),
            MenuTile(
              title: isPolish ? 'Ustawienia' : 'Settings',
              icon: Icons.settings,
              routeName: '/settingsRoute',
            ),
          ],
        ),
      ),
    );
  }

  /// Builds the two-column grid of all menu tiles for standard display mode,
  /// using Polish labels when [isPolish] is true.
  Widget standardLayout(bool isPolish) {
    return Expanded(
      child: GridView.count(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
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
            title: isPolish ? 'Ćwiczenia głosowe' : 'Voice excersises',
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
            title: isPolish ? 'Dowiedz się więcej' : 'Learn more',
            icon: Icons.medical_information,
            routeName: '/informationRoute',
          ),
        ],
      ),
    );
  }

  /// Selects [standardLayout] or [simplifiedLayout] based on [SettingsScope].
  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    final isStandard =
        SettingsScope.of(context).displayMode == DisplayMode.standard;

    return isStandard ? standardLayout(isPolish) : simplifiedLayout(isPolish);
  }
}
