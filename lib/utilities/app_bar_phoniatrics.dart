import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class AppBarPhoniatrics extends StatelessWidget implements PreferredSizeWidget{
  final String titlePL, titleENG;

  const AppBarPhoniatrics({
    super.key,
    required this.titlePL,
    required this.titleENG,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
        title: AppText.title(
          textPL: titlePL,
          textENG: titleENG,
          color: Colors.white,
        ),
        backgroundColor: Color.lerp(
          SettingsScope.of(context).color1.color,
          SettingsScope.of(context).color2.color,
          0.5,
        ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}