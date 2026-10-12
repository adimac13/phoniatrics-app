import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/excercise_v2_tile.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/constants.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class ArticulationExcercisesView extends StatelessWidget {
  final ProgresState? progresState;
  const ArticulationExcercisesView({
    super.key,
    required this.progresState,
  });

  @override
  Widget build(BuildContext context) {
    
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: "Ćwiczenia", titleENG: "Exercises"),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [SettingsScope.of(context).color1.color, SettingsScope.of(context).color2.color],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                AppText.title(
                  textPL: 'Wybierz ćwiczenie',
                  textENG: 'Choose excercise',
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 40, width: 80),
                Expanded(
                  child: Column(
                    spacing: 20,
                    children: [
                      Excercisesv2Tile(
                        exercise: articulationExercises[0],
                        // languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        exercise: articulationExercises[1],
                        // languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        exercise: articulationExercises[2],
                        // languageState: languageState,
                        progresState: progresState,
                      ),
                      Excercisesv2Tile(
                        exercise: articulationExercises[3],
                        // languageState: languageState,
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
