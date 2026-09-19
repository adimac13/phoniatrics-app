import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TitleText extends StatelessWidget {
  final String textPL, textENG;
  final bool isPolish;
  const TitleText({super.key, required this.textPL, required this.textENG, required this.isPolish});

  @override
  Widget build(BuildContext context) {
      return 
        Text(
          isPolish ? textPL : textENG,
          style: GoogleFonts.poppins(                  
            fontWeight: FontWeight.w600,
            fontSize: 20
          ),
        );
  }
}

class Heading1Text extends StatelessWidget {
  final String textPL, textENG;
  final bool isPolish;
  const Heading1Text({super.key, required this.textPL, required this.textENG, required this.isPolish});

  @override
  Widget build(BuildContext context) {
      return 
        Text(
          isPolish ? textPL : textENG,
          style: GoogleFonts.poppins(                  
            fontWeight: FontWeight.w500,
            fontSize: 15
          ),
        );
  }
}

class Heading2Text extends StatelessWidget {
  final String textPL, textENG;
  final bool isPolish;
  const Heading2Text({super.key, required this.textPL, required this.textENG, required this.isPolish});

  @override
  Widget build(BuildContext context) {
      return 
        Text(
          isPolish ? textPL : textENG,
          style: GoogleFonts.poppins(                  
            fontWeight: FontWeight.w400,
            fontSize: 14
          ),
        );
  }
}