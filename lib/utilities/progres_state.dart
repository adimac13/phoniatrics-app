import 'package:flutter/material.dart';

class ProgresState extends ChangeNotifier {
  final Set<String> completedExcercises = {};

  bool isCompleted(String excerciseTitle) {
    return completedExcercises.contains(excerciseTitle);
  }

  void markAsCompleted(String excerciseTitle) {
    completedExcercises.add(excerciseTitle);
    notifyListeners();
  }

  int getCompletedCount(List<String> categoryTitles) {
    int count = 0;
    for (String title in categoryTitles) {
      if (completedExcercises.contains(title)) {
        count++;
      }
    }
    return count;
  }
}
