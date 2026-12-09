/// Settings card for switching between standard and simplified display modes.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/app/settings/display_mode.dart';
import 'package:phoniatrics_app/features/settings/widgets/setting_title.dart';

/// Displays selectable cards for [DisplayMode.standard] and
/// [DisplayMode.simplified].
class DisplayModeSetting extends StatefulWidget {
  /// Creates a [DisplayModeSetting].
  const DisplayModeSetting({super.key});

  /// Creates the mutable state for [DisplayModeSetting].
  @override
  State<DisplayModeSetting> createState() => _DisplayModeSettingState();
}

/// State for [DisplayModeSetting].
class _DisplayModeSettingState extends State<DisplayModeSetting> {
  /// Builds the display mode selection card with standard and simplified
  /// buttons.
  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SettingTitle(
            titlePL: 'Tryb wyświetlania',
            titleENG: 'Display Mode',
            subtitlePL: 'Wybierz tryb wyświetlania aplikacji',
            subtitleENG: 'Select app display mode',
            icon: Icon(
              Icons.display_settings_rounded,
              size: 27,
              color: Theme.of(context).primaryColor,
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 150,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor
                          .withAlpha(130),
                      shadowColor: Colors.black26,
                      padding: const EdgeInsets.all(5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () async {
                      await SettingsScope.of(context)
                          .setDisplayMode(DisplayMode.standard);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.widgets_rounded,
                          color: Colors.white,
                          size: 24,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isPolish ? 'Standardowy' : 'Standard',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isPolish
                              ? 'Pełna funkcjonalność\ni klasyczny wygląd'
                              : 'Full features and\nclassic layout',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 12,
                            fontWeight: FontWeight.normal,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).primaryColor
                          .withAlpha(130),
                      shadowColor: Colors.black26,
                      padding: const EdgeInsets.all(5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: () async {
                      await SettingsScope.of(context)
                          .setDisplayMode(DisplayMode.simplified);
                    },
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.view_headline_rounded,
                          color: Colors.white,
                          size: 34,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          isPolish ? 'Uproszczony' : 'Simplified',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isPolish
                              ? 'Tryb uproszczony przeznaczony\ndla osób starszych'
                              : 'Simplified mode designed\nfor elderly users',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
