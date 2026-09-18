import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/data_handle.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';

class ProgresState extends ChangeNotifier {
  final Set<String> completedExcercises = {};
  List<int> weekSummary = List.filled(7 , 0);


  bool isCompleted(String excerciseTitle) {
    return completedExcercises.contains(excerciseTitle);
  }

  void markAsCompleted(String excerciseTitle) {
    completedExcercises.add(excerciseTitle);
    weekSummary[getCurrentDay()] += 1;
    // TODO The stringWeekSummary needs to be reseted every week
    List <String> stringWeekSummary = getStringWeekSummary();
    saveData('weekSummary', stringWeekSummary);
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

  Set<String> getCompletedExcersises (){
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
    List<String> list = [];
    for (int el in weekSummary){
      list.add(el.toString());
    }
    return list;
  }

}
