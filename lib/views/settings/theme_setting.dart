import 'package:flutter/material.dart';
import 'package:phoniatrics_app/views/settings/color_menu.dart';
import 'package:phoniatrics_app/views/settings/section_tile.dart';

class ThemeSetting extends StatelessWidget {
  const ThemeSetting({super.key});
  //TODO more toned colors (beige, pastel)
  @override
  Widget build(BuildContext context) {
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
              child: ColorMenu(color_idx: 1),
            ),
  
            Expanded(
              child: ColorMenu(color_idx: 2),
            ),
          ],
        ),
        ],
      ),
    );
  }
}