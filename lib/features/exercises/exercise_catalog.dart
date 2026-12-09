/// Static catalog grouping all phoniatric exercises into categories.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/data/articulation_exercises.dart';
import 'package:phoniatrics_app/features/exercises/data/breathing_exercises.dart';
import 'package:phoniatrics_app/features/exercises/data/relaxation_exercises.dart';
import 'package:phoniatrics_app/features/exercises/data/vocal_exercises.dart';
import 'package:phoniatrics_app/features/exercises/exercise_category.dart';

/// All exercise categories shown in the exercises menu.
List<ExerciseCategory> exerciseCategories = [
  ExerciseCategory(
    titlePL: 'Ćwiczenia oddechowe',
    titleENG: 'Breathing Exercises',
    subtitlePL: 'Popraw kontrolę oddechu',
    subtitleENG: 'Improve breath control',
    exercises: breathingExercises,
    icon: Icons.air,
  ),
  ExerciseCategory(
    titlePL: 'Ćwiczenia wokalne',
    titleENG: 'Vocal Exercises',
    subtitlePL: 'Przygotuj swój głos do pracy',
    subtitleENG: 'Prepare your voice for work',
    exercises: vocalExercises,
    icon: Icons.music_note,
  ),
  ExerciseCategory(
    titlePL: 'Ćwiczenia artykulacyjne',
    titleENG: 'Articulation Exercises',
    subtitlePL: 'Ćwicz wyraźną wymowę',
    subtitleENG: 'Practice clear pronunciation',
    exercises: articulationExercises,
    icon: Icons.theater_comedy,
  ),
  ExerciseCategory(
    titlePL: 'Ćwiczenia relaksacyjne',
    titleENG: 'Relaxation Exercises',
    subtitlePL: 'Zmniejsz napięcie mięśniowe',
    subtitleENG: 'Reduce muscle tension',
    exercises: relaxationExercises,
    icon: Icons.self_improvement,
  ),
];

  

