/// Screen displaying the exercises within a single [ExerciseCategory].
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/exercise_category.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/features/exercises/widgets/exercise_tile.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';

/// Lists all exercises belonging to [exerciseCategory].
class ExerciseCategoryView extends StatelessWidget {
  final ExerciseCategory exerciseCategory;
  final ExerciseProgress? exerciseProgress;

  /// Creates an [ExerciseCategoryView] for [exerciseCategory] and optional [exerciseProgress].
  const ExerciseCategoryView({
    super.key,
    required this.exerciseCategory,
    this.exerciseProgress,
  });

  /// Builds the scrollable list of [ExerciseTile] items for the selected category.
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPhoniatrics(titlePL: 'Ćwiczenia', titleENG: 'Exercises'),
      body: AppBackground(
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
                    for (var exercise in exerciseCategory.exercises)
                      ExerciseTile(
                        exercise: exercise,
                        exerciseProgress: exerciseProgress,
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
