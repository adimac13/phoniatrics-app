/// Dropdown selector for choosing one of the two application gradient theme
/// colors.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/app/settings/theme_color.dart';

/// Displays a color indicator and dropdown menu for theme gradient slot
/// [colorIdx].
class ColorMenu extends StatelessWidget {
  final int colorIdx;

  /// Creates a [ColorMenu] for gradient slot [colorIdx] (`1` for left, `2` for
  /// right).
  const ColorMenu({super.key, required this.colorIdx});

  /// Builds the color slot label and dropdown menu backed by [SettingsScope].
  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    final labelPL = colorIdx == 1 ? "Kolor 1 (Lewo)" : "Kolor 2 (Prawo)";
    final labelENG = colorIdx == 1 ? "Color 1 (Left)" : "Color 2 (Right)";
    final currentColor = colorIdx == 1
        ? SettingsScope.of(context).color1
        : SettingsScope.of(context).color2;
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Icon(Icons.circle, color: currentColor.color, size: 12),
            const SizedBox(width: 8),
            AppText.heading4(
              textPL: labelPL,
              textENG: labelENG,
              color: const Color.fromARGB(255, 57, 55, 55),
            ),
          ],
        ),
        SizedBox(height: 8),
        DropdownMenu(
          key: ValueKey(isPolish),
          onSelected: (themeColor) {
            if (themeColor != null) {
              if (colorIdx == 1) {
                SettingsScope.of(context)
                    .setColors(themeColor, SettingsScope.of(context).color2);
              } else if (colorIdx == 2) {
                SettingsScope.of(context)
                    .setColors(SettingsScope.of(context).color1, themeColor);
              }
            }
          },
          initialSelection: colorIdx == 1
              ? SettingsScope.of(context).color1
              : SettingsScope.of(context).color2,
          dropdownMenuEntries: ThemeColor.values
              .map((themeColor) => themeColor.toDropdownMenuEntry(isPolish))
              .toList(),

          textStyle: AppText.heading4(
            textPL: '',
            textENG: '',
            color: const Color.fromARGB(255, 112, 104, 104),
          ).textStyle(context),
          trailingIcon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 20,
            color: Colors.black54,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color.fromARGB(255, 255, 255, 255),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),

            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(19),
              borderSide: const BorderSide(
                color: Color.fromARGB(255, 230, 229, 229),
              ),
            ),
          ),
          menuStyle: MenuStyle(
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
            ),
          ),
        ),
      ],
    );
  }
}
