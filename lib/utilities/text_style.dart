import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';

class AppText extends StatelessWidget {
  final String textPL;
  final String textENG;
  final Color color;
  final FontStyle fontStyle;
  final TextAlign textAlign;
  final double fontSize;
  final FontWeight fontWeight;

  const AppText._({
    super.key,
    required this.textPL,
    required this.textENG,
    required this.fontSize,
    required this.fontWeight,
    this.color = Colors.black,
    this.fontStyle = FontStyle.normal,
    this.textAlign = TextAlign.start,
  });

  TextStyle get textStyle => GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        fontStyle: fontStyle,
  );

  factory AppText.title({
    Key? key,
    required String textPL,
    required String textENG,
    Color color = Colors.black,
    FontStyle fontStyle = FontStyle.normal,
    TextAlign textAlign = TextAlign.start,
  }) {
    return AppText._(
      key: key,
      textPL: textPL,
      textENG: textENG,
      fontSize: 25,
      fontWeight: FontWeight.w600,
      color: color,
      fontStyle: fontStyle,
      textAlign: textAlign,
    );
  }

  factory AppText.heading1({
    Key? key,
    required String textPL,
    required String textENG,
    Color color = Colors.black,
    FontStyle fontStyle = FontStyle.normal,
    TextAlign textAlign = TextAlign.start,
  }) {
    return AppText._(
      key: key,
      textPL: textPL,
      textENG: textENG,
      fontSize: 18,
      fontWeight: FontWeight.w500,
      color: color,
      fontStyle: fontStyle,
      textAlign: textAlign,
    );
  }

  factory AppText.heading2({
    Key? key,
    required String textPL,
    required String textENG,
    Color color = Colors.black,
    FontStyle fontStyle = FontStyle.normal,
    TextAlign textAlign = TextAlign.start,
  }) {
    return AppText._(
      key: key,
      textPL: textPL,
      textENG: textENG,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      color: color,
      fontStyle: fontStyle,
      textAlign: textAlign,
    );
  }

  factory AppText.heading3({
    Key? key,
    required String textPL,
    required String textENG,
    Color color = Colors.black,
    FontStyle fontStyle = FontStyle.normal,
    TextAlign textAlign = TextAlign.start,
  }) {
    return AppText._(
      key: key,
      textPL: textPL,
      textENG: textENG,
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: color,
      fontStyle: fontStyle,
      textAlign: textAlign,
    );
  }

    factory AppText.heading4({
    Key? key,
    required String textPL,
    required String textENG,
    Color color = Colors.black,
    FontStyle fontStyle = FontStyle.normal,
    TextAlign textAlign = TextAlign.start,
  }) {
    return AppText._(
      key: key,
      textPL: textPL,
      textENG: textENG,
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: color,
      fontStyle: fontStyle,
      textAlign: textAlign,
    );
  }

    factory AppText.main({
    Key? key,
    required String textPL,
    required String textENG,
    Color color = Colors.black,
    FontStyle fontStyle = FontStyle.normal,
    TextAlign textAlign = TextAlign.start,
  }) {
    return AppText._(
      key: key,
      textPL: textPL,
      textENG: textENG,
      fontSize: 40,
      fontWeight: FontWeight.w600,
      color: color,
      fontStyle: fontStyle,
      textAlign: textAlign,
    );
  }

  factory AppText.tile({
    Key? key,
    required String textPL,
    required String textENG,
    Color color = Colors.black,
    FontStyle fontStyle = FontStyle.normal,
    TextAlign textAlign = TextAlign.start,
  }) {
    return AppText._(
      key: key,
      textPL: textPL,
      textENG: textENG,
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: color,
      fontStyle: fontStyle,
      textAlign: textAlign,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    return Text(
      isPolish ? textPL : textENG,
      style: GoogleFonts.poppins(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        fontStyle: fontStyle,
      ),
      textAlign: textAlign,
    );
  }
}