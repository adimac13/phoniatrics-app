/// SharedPreferences helpers for exercise progress data.
library;

import 'package:shared_preferences/shared_preferences.dart';

/// Saves [value] under [key] in `SharedPreferences` for supported primitive and string-list types.
Future<void> saveData(String key, dynamic value) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  if (value is String) {
    await prefs.setString(key, value);
  } else if (value is int) {
    await prefs.setInt(key, value);
  } else if (value is double) {
    await prefs.setDouble(key, value);
  } else if (value is bool) {
    await prefs.setBool(key, value);
  } else if (value is List<String>) {
    await prefs.setStringList(key, value);
  } else {
    return;
  }
}

/// Reads weekly counts, completed exercise IDs and reset dates from `SharedPreferences`.
Future<dynamic> readData() async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  dynamic weekSummary = prefs.getStringList('weekSummary');
  if (weekSummary != null) {
    weekSummary = convert2ListInt(weekSummary);
  } else {
    weekSummary = List.filled(7, 0);
  }

  dynamic completedExcercises = prefs.getStringList('completedExcercises');
  if (completedExcercises != null) {
    completedExcercises = convert2ListInt(completedExcercises).toSet();
  } else {
    completedExcercises = <int>{};
  }

  dynamic lastResetDate_weekSummary = prefs.getString(
    'lastResetDate_weekSummary',
  );
  if (lastResetDate_weekSummary != null) {
    lastResetDate_weekSummary = DateTime.parse(lastResetDate_weekSummary);
  }

  dynamic lastResetDate_CompletedExercises = prefs.getString(
    'lastResetDate_completedExercises',
  );
  if (lastResetDate_CompletedExercises != null) {
    lastResetDate_CompletedExercises = DateTime.parse(
      lastResetDate_CompletedExercises,
    );
  }

  return (
    weekSummary,
    completedExcercises,
    lastResetDate_weekSummary,
    lastResetDate_CompletedExercises,
  );
}

/// Parses each string element in [l1] into an integer list.
List<int> convert2ListInt(List<String> l1) {
  return l1.map((e) => int.parse(e)).toList();
}
