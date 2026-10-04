import 'package:flutter/material.dart';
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
        title: TitleText(
          textPL: titlePL,
          textENG: titleENG,
          color: Colors.white,
        ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}