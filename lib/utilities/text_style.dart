import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/views/settings/display_mode.dart';

class AppText extends StatelessWidget {
  final String textPL;
  final String textENG;
  final Color color;
  final FontStyle fontStyle;
  final TextAlign textAlign;
  final double fontSizeNormal;
  final double fontSizeSimplified;
  final FontWeight fontWeightNormal;
  final FontWeight fontWeightSimplified;

  const AppText._({
    super.key,
    required this.textPL,
    required this.textENG,
    required this.fontSizeNormal,
    required this.fontSizeSimplified,
    required this.fontWeightNormal,
    required this.fontWeightSimplified,
    this.color = Colors.black,
    this.fontStyle = FontStyle.normal,
    this.textAlign = TextAlign.start,
  });

  TextStyle textStyle(BuildContext context) => GoogleFonts.poppins(
    fontSize: SettingsScope.of(context).displayMode == DisplayMode.standard
        ? fontSizeNormal
        : fontSizeSimplified,
    fontWeight: SettingsScope.of(context).displayMode == DisplayMode.standard
        ? fontWeightNormal
        : fontWeightSimplified,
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
      fontSizeNormal: 25,
      fontSizeSimplified: 27,

      fontWeightNormal: FontWeight.w600,
      fontWeightSimplified: FontWeight.w700,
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
      fontSizeNormal: 18,
      fontSizeSimplified: 20,
      fontWeightNormal: FontWeight.w500,
      fontWeightSimplified: FontWeight.w600,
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
      fontSizeNormal: 14,
      fontSizeSimplified: 16,
      fontWeightNormal: FontWeight.w400,
      fontWeightSimplified: FontWeight.w500,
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
      fontSizeNormal: 12,
      fontSizeSimplified: 14,
      fontWeightNormal: FontWeight.w500,
      fontWeightSimplified: FontWeight.w600,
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
      fontSizeNormal: 14,
      fontSizeSimplified: 16,
      fontWeightNormal: FontWeight.w600,
      fontWeightSimplified: FontWeight.w700,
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
      fontSizeNormal: 40,
      fontSizeSimplified: 42,
      fontWeightNormal: FontWeight.w600,
      fontWeightSimplified: FontWeight.w700,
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
      fontSizeNormal: 15,
      fontSizeSimplified: 17,
      fontWeightNormal: FontWeight.w600,
      fontWeightSimplified: FontWeight.w700,
      color: color,
      fontStyle: fontStyle,
      textAlign: textAlign,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    final displayMode = SettingsScope.of(context).displayMode;
    return Text(
      isPolish ? textPL : textENG,
      style: GoogleFonts.poppins(
        fontSize: displayMode == DisplayMode.standard
            ? fontSizeNormal
            : fontSizeSimplified,
        fontWeight: displayMode == DisplayMode.standard
            ? fontWeightNormal
            : fontWeightSimplified,
        color: color,
        fontStyle: fontStyle,
      ),
      textAlign: textAlign,
    );
  }
}
