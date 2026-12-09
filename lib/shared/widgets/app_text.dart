/// Text widget with typography presets adapted to [DisplayMode].
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/app/settings/display_mode.dart';

/// Renders [textPL] or [textENG] using the Poppins font with sizes and weights
/// scaled according to the active [DisplayMode] in [SettingsScope].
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

  /// Internal constructor configuring text strings and normal/simplified
  /// typography values.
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

  /// Resolves the [TextStyle] for [context] using the current [DisplayMode].
  TextStyle textStyle(BuildContext context) => TextStyle(
    fontFamily: 'Poppins',
    fontSize: SettingsScope.of(context).displayMode == DisplayMode.standard
        ? fontSizeNormal
        : fontSizeSimplified,
    fontWeight: SettingsScope.of(context).displayMode == DisplayMode.standard
        ? fontWeightNormal
        : fontWeightSimplified,
    color: color,
    fontStyle: fontStyle,
  );

  /// Creates a title-styled text widget (25/27 pt, w600/w700).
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

  /// Creates a level-1 heading text widget (18/20 pt, w500/w600).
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

  /// Creates a level-2 heading text widget (14/16 pt, w400/w500).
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

  /// Creates a level-3 heading text widget (12/14 pt, w500/w600).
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

  /// Creates a bold level-4 heading text widget (14/16 pt, w600/w700).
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

  /// Creates a large main-display text widget (40/42 pt, w600/w700).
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

  /// Creates a tile label text widget (15/17 pt, w600/w700).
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

  /// Builds a [Text] widget choosing [textPL] or [textENG] and typography based
  /// on [SettingsScope].
  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    final displayMode = SettingsScope.of(context).displayMode;
    return Text(
      isPolish ? textPL : textENG,
      style: TextStyle(
        fontFamily: 'Poppins',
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
