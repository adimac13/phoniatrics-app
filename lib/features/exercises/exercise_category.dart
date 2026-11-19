import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/exercise.dart';


class ExerciseCategory{
  final String titlePL, titleENG, subtitlePL, subtitleENG;
  final List<Exercise> exercises;
  final IconData icon;

  ExerciseCategory({
    required this.titlePL,
    required this.titleENG,
    required this.subtitlePL,
    required this.subtitleENG,
    required this.exercises,
    required this.icon,
  });
}
