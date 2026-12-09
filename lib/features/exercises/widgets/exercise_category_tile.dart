/// Card widget displaying an exercise category with its completion progress bar.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/exercise_category.dart';
import 'package:phoniatrics_app/features/exercises/exercise_category_view.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

/// Tappable tile showing category details, completion count and a progress bar.
class ExerciseCategoryTile extends StatelessWidget {
  final ExerciseCategory exerciseCategory;
  final ExerciseProgress? exerciseProgress;

  /// Creates an [ExerciseCategoryTile] for [exerciseCategory] and optional [exerciseProgress].
  const ExerciseCategoryTile({
    super.key,
    required this.exerciseCategory,
    this.exerciseProgress,
  });

  /// Builds the category card and navigates to [ExerciseCategoryView] when tapped.
  @override
  Widget build(BuildContext context) {
    final completed =
        exerciseProgress?.getCompletedCount(exerciseCategory.exercises) ?? 0;
    final val = exerciseCategory.exercises.isEmpty
        ? 0.0
        : completed / exerciseCategory.exercises.length;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ExerciseCategoryView(
                exerciseCategory: exerciseCategory,
                exerciseProgress: exerciseProgress,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  exerciseCategory.icon,
                  size: 29,
                  color: Colors.blue.shade700,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText.heading1(
                      textPL: exerciseCategory.titlePL,
                      textENG: exerciseCategory.titleENG,
                    ),

                    const SizedBox(height: 4),
                    AppText.heading3(
                      textPL: exerciseCategory.subtitlePL,
                      textENG: exerciseCategory.subtitleENG,
                      color: Colors.grey.shade600,
                    ),
                    const SizedBox(height: 16),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        AppText.heading3(
                          textPL:
                              '$completed z ${exerciseCategory.exercises.length} ćwiczeń ukończonych',
                          textENG:
                              '$completed of ${exerciseCategory.exercises.length} exercises completed',
                          color: Colors.grey.shade600,
                        ),
                        AppText.heading3(
                          textPL: '${(val * 100).toInt()}%',
                          textENG: '${(val * 100).toInt()}%',
                          color: Colors.blue.shade700,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),

                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: LinearProgressIndicator(
                        value: val,
                        minHeight: 6,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
