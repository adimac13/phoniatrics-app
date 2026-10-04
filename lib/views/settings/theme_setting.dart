import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/settings/section_tile.dart';
import 'theme_color.dart';

class ThemeSetting extends StatelessWidget {
  const ThemeSetting({super.key});
  
  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    return SizedBox(
      width: MediaQuery.sizeOf(context).width,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        SectionTile(namePL: 'Motyw', nameENG: 'Theme'),
        const SizedBox(height: 30),
        Row(
          children: [
            Expanded(
              child: Column(
              children: [
                Heading2Text(textPL: "Kolor 1", textENG: "Color 1"),
                DropdownMenu(
                  onSelected: (themeColor){
                    if (themeColor != null){
                      SettingsScope.of(context).setColors(themeColor, SettingsScope.of(context).color2);
                    }
                  },
                  initialSelection: SettingsScope.of(context).color1,
                  dropdownMenuEntries: ThemeColor.values.map((themeColor) => themeColor.toDropdownMenuEntry(isPolish)).toList(), 
                ),

              ],
              ),
            ),
  
            Expanded(
              child: Column(
              children: [
                Heading2Text(textPL: "Kolor 2", textENG: "Color 2"),
                DropdownMenu(
                  onSelected: (themeColor){
                    
                    if (themeColor != null){
                      SettingsScope.of(context).setColors(SettingsScope.of(context).color1, themeColor);
                    }
                  },
                  initialSelection: SettingsScope.of(context).color2,
                  dropdownMenuEntries: ThemeColor.values.map((themeColor) => themeColor.toDropdownMenuEntry(isPolish)).toList(), 
                ),
              ],
            ),
            ),
          ],
        ),
        ],
      ),
    );
  }
}