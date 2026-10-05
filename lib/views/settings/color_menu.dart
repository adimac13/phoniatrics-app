import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/settings/theme_color.dart';

class ColorMenu extends StatelessWidget {
  final int color_idx;

  const ColorMenu({super.key, required this.color_idx});

  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    return Column(
          children: [
            Heading1Text(textPL: "Kolor ${color_idx}", textENG: "Color ${color_idx}"),
            DropdownMenu(
              onSelected: (themeColor){
                if (themeColor != null){
                  if (color_idx == 1) {
                    SettingsScope.of(context).setColors(themeColor, SettingsScope.of(context).color2);
                  } else if (color_idx == 2) {
                    SettingsScope.of(context).setColors(SettingsScope.of(context).color1, themeColor);
                  }
                }
              },
              initialSelection: color_idx == 1 ? SettingsScope.of(context).color1 : SettingsScope.of(context).color2,
              dropdownMenuEntries: ThemeColor.values.map((themeColor) => themeColor.toDropdownMenuEntry(isPolish)).toList(),
              //TODO use text style from text_style
              textStyle: GoogleFonts.poppins(                  
                  fontWeight: FontWeight.w400,
                  fontSize: 14,
                  color: Colors.black,
                ),
              trailingIcon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 20,
                color: Colors.black54,
              ),
              inputDecorationTheme: InputDecorationTheme(
                filled: true,
                fillColor: Colors.grey.shade50,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              menuStyle: MenuStyle(
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),

          ],
      );
  }
}