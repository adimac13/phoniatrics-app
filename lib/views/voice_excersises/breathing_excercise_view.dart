import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/constants.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/excercise_v2_tile.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';

class BreathingView extends StatelessWidget {
  final ProgresState? progresState;
  const BreathingView({
    super.key,
    required this.progresState,
  });

  @override
  Widget build(BuildContext context) {
    // final isPolish = languageState?.locale.languageCode == 'pl';
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: "Ćwiczenia", titleENG: "Excersises"),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF7FAFF), Color.fromARGB(255, 223, 108, 127)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Text(
                  isPolish ? 'Wybierz ćwiczenie?' : 'Choose excercise?',
                  style: GoogleFonts.poppins(
                    color: Colors.red,
                    fontSize: 25.0,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 40, width: 80),
                Expanded(
                  child: Column(
                    spacing: 20,
                    children: [
                      Excercisesv2Tile(
                        exercise: breathingExercises[0],
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        exercise: breathingExercises[1],
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        exercise: breathingExercises[2],
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        exercise: breathingExercises[3],
                        progresState: progresState,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
