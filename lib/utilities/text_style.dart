import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
//TODO create a factory for these or sth | get => text style for theme_setting
class TitleText extends StatelessWidget {
  final String textPL, textENG;
  final Color color;
  const TitleText({super.key, required this.textPL, required this.textENG, this.color = Colors.black});

  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
      return 
        Text(
          isPolish ? textPL : textENG,
          style: GoogleFonts.poppins(                  
            fontWeight: FontWeight.w600,
            fontSize: 25,
            color: color,
          ),
        );
  }
}

class Heading1Text extends StatelessWidget {
  final String textPL, textENG;
  final Color color;
  const Heading1Text({super.key, required this.textPL, required this.textENG, this.color = Colors.black});

  @override
  Widget build(BuildContext context) {
     final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
     
      return 
        Text(
          isPolish ? textPL : textENG,
          style: GoogleFonts.poppins(                  
            fontWeight: FontWeight.w500,
            fontSize: 18,
            color: color,
          ),
        );
  }
}

class Heading2Text extends StatelessWidget {
  final String textPL, textENG;
  final Color color;
  const Heading2Text({super.key, required this.textPL, required this.textENG, this.color = Colors.black});

  @override
  Widget build(BuildContext context) {
     final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';

      return 
        Text(
          isPolish ? textPL : textENG,
          style: GoogleFonts.poppins(                  
            fontWeight: FontWeight.w400,
            fontSize: 14,
            color: color,
          ),
        );
  }
}

class Heading3Text extends StatelessWidget {
  final String textPL, textENG;
  final Color color;
  const Heading3Text({super.key, required this.textPL, required this.textENG, this.color = Colors.black});

  @override
  Widget build(BuildContext context) {
     final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';

      return 
        Text(
          isPolish ? textPL : textENG,
          style: GoogleFonts.poppins(                  
            fontWeight: FontWeight.w500,
            fontSize: 12,
            color: color,
          ),
        );
  }
}

class MainText extends StatelessWidget {
  final String textPL, textENG;
  final Color color;
  const MainText({super.key, required this.textPL, required this.textENG, this.color = Colors.black});

  @override
  Widget build(BuildContext context) {
     final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
      return 
        Text(
          isPolish ? textPL : textENG,
          style: GoogleFonts.poppins(                  
            fontWeight: FontWeight.w600,
            fontSize: 40,
            color: color,
          ),
        );
  }
}

class TileText extends StatelessWidget {
  final String textPL, textENG;
  final Color color;
  const TileText({super.key, required this.textPL, required this.textENG, this.color = Colors.black});

  @override
  Widget build(BuildContext context) {
     final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
     
      return 
        Text(
          isPolish ? textPL : textENG,
          style: GoogleFonts.poppins(                  
            fontWeight: FontWeight.w600,
            fontSize: 15,
            color: color,
          ),
        );
  }
}