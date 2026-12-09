/// Class for grouping related exercises into a category.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/exercise.dart';


/// A category of exercises with headings, an [icon] and its [exercises] list.
class ExerciseCategory{
  final String titlePL, titleENG, subtitlePL, subtitleENG;
  final List<Exercise> exercises;
  final IconData icon;

  /// Creates an [ExerciseCategory] with titles, subtitles, [exercises] and [icon].
  ExerciseCategory({
    required this.titlePL,
    required this.titleENG,
    required this.subtitlePL,
    required this.subtitleENG,
    required this.exercises,
    required this.icon,
  });
}
