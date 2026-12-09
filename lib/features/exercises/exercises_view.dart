/// Screen listing all available exercise categories and overall progress.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/exercise_catalog.dart';
import 'package:phoniatrics_app/features/exercises/widgets/exercise_category_tile.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

/// Displays the catalog of exercise categories and updates when progress changes.
class ExercisesView extends StatelessWidget {
  final ExerciseProgress? exerciseProgress;
  /// Creates an [ExercisesView] bound to [exerciseProgress].
  const ExercisesView({super.key, required this.exerciseProgress});

  /// Resets stale statistics and builds the scrollable list of category tiles.
  @override
  Widget build(BuildContext context) {
    exerciseProgress?.resetStatistics();

    return AnimatedBuilder(
      animation: Listenable.merge([exerciseProgress]),
      builder: (context, child) {

        return Scaffold(
          appBar: AppBarPhoniatrics(
            titlePL: "Ćwiczenia głosowe",
            titleENG: "Voice excersises",
          ),
          body: AppBackground(
            child: SafeArea(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.title(
                        textPL: 'Jakie ćwiczenia cię interesują?',
                        textENG: 'What exercises are you interested in?',
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(height: 40, width: 80),
                      Column(
                        spacing: 20,
                        children: [
                          for (var category in exerciseCategories)
                            ExerciseCategoryTile(
                              exerciseCategory: category,
                              exerciseProgress: exerciseProgress,
                            ), 
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
