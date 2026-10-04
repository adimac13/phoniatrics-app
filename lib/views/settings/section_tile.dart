import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class SectionTile extends StatelessWidget {
  final String namePL, nameENG;
  const SectionTile({super.key, required this.namePL, required this.nameENG});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 20, right: 20, top: 10, bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.5),
            blurRadius: 10,
          ),
        ],
      ),
      child: Heading1Text(textPL: namePL, textENG: nameENG)
    );
  }
}