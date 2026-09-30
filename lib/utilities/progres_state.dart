import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/data_handle.dart';
import 'package:phoniatrics_app/utilities/exercise.dart';

class ProgresState extends ChangeNotifier {
  Set<int> completedExcercises = {};
  List<int> weekSummary = List.filled(7 , 0);
  DateTime? lastResetDate;


  bool isCompleted(int excerciseID) {
    return completedExcercises.contains(excerciseID);
  }

  void markAsCompleted(int excerciseID) {
    completedExcercises.add(excerciseID);
    weekSummary[getCurrentDay()] += 1;
    saveData('weekSummary', getStringWeekSummary());
    saveData('completedExcercises', getStringCompletedExcersises());
    notifyListeners();
  }

  int getCompletedCount(List<Exercise> categoryTitles) {
    int count = 0;
    for (Exercise exercise in categoryTitles) {
      if (completedExcercises.contains(exercise.id)) {
        count++;
      }
    }
    return count;
  }

  Set<int> getCompletedExcersises (){
    return completedExcercises;
  }

  int getAllCompletedCount() {
    return completedExcercises.length;
  }

  int getCurrentDay(){
    // 0 - Monday, 1 - Tuesday ...
    return DateTime.now().weekday - 1;
  }

  List<int> getWeekSummary(){
    return weekSummary;
  }

  List<String> getStringWeekSummary(){
    // for proper data saving
    return weekSummary.map((e) => e.toString()).toList();
  }

  List<String> getStringCompletedExcersises() {
    return completedExcercises.map((e) => e.toString()).toList();
  }

  void resetStatistics() {
    if (lastResetDate == null) {
      lastResetDate = DateTime.now();
      saveData('lastResetDate', getStringDate(lastResetDate!));
      return;
    }

    DateTime now = DateTime.now();
    int diff = daysBetween(lastResetDate!, now);
    
    if (diff >= 7 || (lastResetDate!.weekday > now.weekday && diff > 0)){
      lastResetDate = now;
      completedExcercises.clear();
      weekSummary = List.filled(7, 0);
      saveData('lastResetDate', getStringDate(lastResetDate!));
      saveData('weekSummary', getStringWeekSummary());
      saveData('completedExcercises', getStringCompletedExcersises());
      notifyListeners();
    }
  }

  int daysBetween(DateTime from, DateTime to) {
    from = DateTime.utc(from.year, from.month, from.day);
    to = DateTime.utc(to.year, to.month, to.day);
    return to.difference(from).inDays;
  }

  String getStringDate(DateTime date) {
    return date.toIso8601String();
  }
}
