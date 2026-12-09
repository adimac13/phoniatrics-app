/// Card widget representing a single exercise within a category list.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/exercise.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/exercises/exercise_detail_view.dart';

/// Tappable tile displaying an exercise's title, subtitle, duration and completion icon.
class ExerciseTile extends StatelessWidget {
  final Exercise exercise;
  final ExerciseProgress? exerciseProgress;

  /// Creates an [ExerciseTile] for [exercise] and [exerciseProgress].
  const ExerciseTile({
    super.key,
    required this.exercise,
    required this.exerciseProgress,
  });

  /// Builds the reactive exercise card and navigates to [ExerciseDetailView] on tap.
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([exerciseProgress]),
      builder: (context, child) {
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          elevation: 2,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ExerciseDetailView(
                    exercise: exercise,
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.heading1(
                          textPL: exercise.titlePL,
                          textENG: exercise.titleENG,
                          color: Colors.black87,
                        ),
                        const SizedBox(height: 4),
                        AppText.heading3(
                          textPL: exercise.subtitlePL,
                          textENG: exercise.subtitleENG,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 10),
                        AppText.heading3(
                          textPL: exercise.time,
                          textENG: exercise.time,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  exerciseProgress!.isCompleted(exercise.id)
                      ? Icon(
                          Icons.check_circle,
                          size: 29,
                          color: Colors.green.shade700,
                        )
                      : Icon(
                          Icons.arrow_forward_ios,
                          size: 29,
                          color: Colors.blue.shade700,
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
