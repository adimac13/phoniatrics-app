import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/excercise_v2_tile.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/constants.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class ArticulationExcercisesView extends StatelessWidget {
  final ProgresState? progresState;
  const ArticulationExcercisesView({super.key, required this.progresState});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: "Ćwiczenia", titleENG: "Exercises"),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              SettingsScope.of(context).color1.color,
              SettingsScope.of(context).color2.color,
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                AppText.title(
                  textPL: 'Wybierz ćwiczenie',
                  textENG: 'Choose excercise',
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 40, width: 80),
                Column(
                  spacing: 20,
                  children: [
                    for (var exercise in articulationExercises)
                      Excercisesv2Tile(
                        exercise: exercise,
                        progresState: progresState,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
