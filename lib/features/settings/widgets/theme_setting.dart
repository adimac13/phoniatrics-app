/// Settings card containing the two gradient theme color pickers.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/settings/widgets/setting_title.dart';
import 'package:phoniatrics_app/features/settings/widgets/color_menu.dart';

/// Displays the theme section header and side-by-side [ColorMenu] selectors.
class ThemeSetting extends StatelessWidget {
  /// Creates a [ThemeSetting].
  const ThemeSetting({super.key});

  /// Builds the theme settings card with left and right color menus.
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
            titlePL: 'Motyw',
            titleENG: 'Theme',
            subtitlePL: 'Wybierz motyw aplikacji',
            subtitleENG: 'Select app theme',
            icon: Icon(
              Icons.palette_outlined,
              size: 27,
              color: Theme.of(context).primaryColor,
            ),
          ),

          SizedBox(height: 16),

          const SizedBox(height: 30),
          Row(
            children: [
              Expanded(child: ColorMenu(colorIdx: 1)),
              const SizedBox(width: 16),
              Expanded(child: ColorMenu(colorIdx: 2)),
            ],
          ),
        ],
      ),
    );
  }
}
