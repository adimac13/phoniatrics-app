import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/data/articulation_exercises.dart';
import 'package:phoniatrics_app/features/exercises/data/breathing_exercises.dart';
import 'package:phoniatrics_app/features/exercises/data/relaxation_exercises.dart';
import 'package:phoniatrics_app/features/exercises/data/vocal_exercises.dart';
import 'package:phoniatrics_app/features/exercises/progress/progress_store.dart';
import 'package:phoniatrics_app/features/exercises/exercise.dart';

class ExerciseProgress extends ChangeNotifier {
  Set<int> completedExercises;
  List<int> weekSummary;
  DateTime? lastResetDate_weekSummary, lastResetDate_completedExercises;

  ExerciseProgress({
    required this.completedExercises,
    required this.weekSummary,
    required this.lastResetDate_weekSummary,
    this.lastResetDate_completedExercises,
  });

  bool isCompleted(int excerciseID) {
    return completedExercises.contains(excerciseID);
  }

  void markAsCompleted(int excerciseID) {
    completedExercises.add(excerciseID);
    weekSummary[getCurrentDay()] += 1;
    saveData('weekSummary', getStringWeekSummary());
    saveData('completedExcercises', getStringCompletedExcersises());
    notifyListeners();
  }

  int getCompletedCount(List<Exercise> categoryTitles) {
    int count = 0;
    for (Exercise exercise in categoryTitles) {
      if (completedExercises.contains(exercise.id)) {
        count++;
      }
    }
    return count;
  }

  Set<int> getCompletedExcersises() {
    return completedExercises;
  }

  int getAllCompletedCount() {
    return completedExercises.length;
  }

  int getCurrentDay() {
    // 0 - Monday, 1 - Tuesday ...
    return DateTime.now().weekday - 1;
  }

  List<int> getWeekSummary() {
    return weekSummary;
  }

  List<String> getStringWeekSummary() {
    // for proper data saving
    return weekSummary.map((e) => e.toString()).toList();
  }

  List<String> getStringCompletedExcersises() {
    return completedExercises.map((e) => e.toString()).toList();
  }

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

  int daysBetween(DateTime from, DateTime to) {
    from = DateTime.utc(from.year, from.month, from.day);
    to = DateTime.utc(to.year, to.month, to.day);
    return to.difference(from).inDays;
  }

  String getStringDate(DateTime date) {
    return date.toIso8601String();
  }

  int getNumberOfExcercises() {
    return breathingExercises.length +
        vocalExercises.length +
        articulationExercises.length +
        relaxationExercises.length;
  }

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

  //TODO there must be better naming for this and resetStatistics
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
