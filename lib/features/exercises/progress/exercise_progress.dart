/// ChangeNotifier tracking daily completed exercises and weekly practice counts.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/data/articulation_exercises.dart';
import 'package:phoniatrics_app/features/exercises/data/breathing_exercises.dart';
import 'package:phoniatrics_app/features/exercises/data/relaxation_exercises.dart';
import 'package:phoniatrics_app/features/exercises/data/vocal_exercises.dart';
import 'package:phoniatrics_app/features/exercises/progress/progress_store.dart';
import 'package:phoniatrics_app/features/exercises/exercise.dart';

/// Holds and persists the user's daily exercise completions and 7-day summary.
class ExerciseProgress extends ChangeNotifier {
  Set<int> completedExercises;
  List<int> weekSummary;
  DateTime? lastResetDate_weekSummary, lastResetDate_completedExercises;

  /// Creates an [ExerciseProgress] state initialized from persisted values.
  ExerciseProgress({
    required this.completedExercises,
    required this.weekSummary,
    required this.lastResetDate_weekSummary,
    this.lastResetDate_completedExercises,
  });

  /// Returns whether the exercise with [excerciseID] has been completed today.
  bool isCompleted(int excerciseID) {
    return completedExercises.contains(excerciseID);
  }

  /// Marks [excerciseID] as completed, increments today's count, persists data
  /// and notifies listeners.
  void markAsCompleted(int excerciseID) {
    completedExercises.add(excerciseID);
    weekSummary[getCurrentDay()] += 1;
    saveData('weekSummary', getStringWeekSummary());
    saveData('completedExcercises', getStringCompletedExcersises());
    notifyListeners();
  }

  /// Returns how many exercises in [categoryTitles] are currently marked as completed.
  int getCompletedCount(List<Exercise> categoryTitles) {
    int count = 0;
    for (Exercise exercise in categoryTitles) {
      if (completedExercises.contains(exercise.id)) {
        count++;
      }
    }
    return count;
  }

  /// Returns the set of exercise IDs completed today.
  Set<int> getCompletedExcersises() {
    return completedExercises;
  }

  /// Returns the total number of unique exercises completed today.
  int getAllCompletedCount() {
    return completedExercises.length;
  }

  /// Returns the index of today's weekday (`0` for Monday through `6` for Sunday).
  int getCurrentDay() {
    // 0 - Monday, 1 - Tuesday ...
    return DateTime.now().weekday - 1;
  }

  /// Returns the 7-element list of daily completion counts for the current week.
  List<int> getWeekSummary() {
    return weekSummary;
  }

  /// Serializes [weekSummary] entries to strings for `SharedPreferences` storage.
  List<String> getStringWeekSummary() {
    // for proper data saving
    return weekSummary.map((e) => e.toString()).toList();
  }

  /// Serializes [completedExercises] IDs to strings for `SharedPreferences` storage.
  List<String> getStringCompletedExcersises() {
    return completedExercises.map((e) => e.toString()).toList();
  }

  /// Resets daily completions on a new day and clears [weekSummary] on a new week.
  void resetStatistics() {
    DateTime now = DateTime.now();

    if (lastResetDate_weekSummary == null) {
      lastResetDate_weekSummary = now;
      saveData(
        'lastResetDate_weekSummary',
        getStringDate(lastResetDate_weekSummary!),
      );
    }

    if (lastResetDate_completedExercises == null) {
      lastResetDate_completedExercises = now;
      saveData(
        'lastResetDate_completedExercises',
        getStringDate(lastResetDate_completedExercises!),
      );
    }

    int diff = daysBetween(lastResetDate_weekSummary!, now);

    if (diff >= 7 ||
        (lastResetDate_weekSummary!.weekday > now.weekday && diff > 0)) {
      lastResetDate_weekSummary = now;
      weekSummary = List.filled(7, 0);
      saveData(
        'lastResetDate_weekSummary',
        getStringDate(lastResetDate_weekSummary!),
      );
      saveData('weekSummary', getStringWeekSummary());
    }

    if (!(now.day == lastResetDate_completedExercises!.day &&
        now.month == lastResetDate_completedExercises!.month &&
        now.year == lastResetDate_completedExercises!.year)) {
      lastResetDate_completedExercises = now;
      completedExercises.clear();
      saveData('completedExcercises', getStringCompletedExcersises());
      saveData(
        'lastResetDate_completedExercises',
        getStringDate(lastResetDate_completedExercises!),
      );
    }

    notifyListeners();
  }

  /// Returns the number of whole calendar days between [from] and [to] in UTC.
  int daysBetween(DateTime from, DateTime to) {
    from = DateTime.utc(from.year, from.month, from.day);
    to = DateTime.utc(to.year, to.month, to.day);
    return to.difference(from).inDays;
  }

  /// Formats [date] as an ISO-8601 string for persistence.
  String getStringDate(DateTime date) {
    return date.toIso8601String();
  }

  /// Returns the total number of exercises across all predefined categories.
  int getNumberOfExcercises() {
    return breathingExercises.length +
        vocalExercises.length +
        articulationExercises.length +
        relaxationExercises.length;
  }

  /// Returns a serializable map snapshot of current progress and reset timestamps.
  Map get progressInformation {
    return {
      'completedExercises': getStringCompletedExcersises(),
      'weekSummary': getStringWeekSummary(),
      'lastResetDate_weekSummary': getStringDate(lastResetDate_weekSummary!),
      'lastResetDate_completedExercises': getStringDate(
        lastResetDate_completedExercises!,
      ),
    };
  }

  /// Immediately clears daily completions and weekly counts, resetting both timestamps to now.
  void forceResetStatistics() {
    DateTime now = DateTime.now();
    lastResetDate_weekSummary = now;
    saveData(
      'lastResetDate_weekSummary',
      getStringDate(lastResetDate_weekSummary!),
    );

    lastResetDate_completedExercises = now;
    saveData(
      'lastResetDate_completedExercises',
      getStringDate(lastResetDate_completedExercises!),
    );

    weekSummary = List.filled(7, 0);
    saveData('weekSummary', getStringWeekSummary());

    completedExercises.clear();
    saveData('completedExcercises', getStringCompletedExcersises());
  }
}
