import 'package:shared_preferences/shared_preferences.dart';

Future<void> saveData(String key, dynamic value) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  if (value is String) {await prefs.setString(key, value);}
  else if (value is int) {await prefs.setInt(key, value);}
  else if (value is double) {await prefs.setDouble(key, value);}
  else if (value is bool) {await prefs.setBool(key, value);}
  else if (value is List<String>) {await prefs.setStringList(key, value);}
  else {return;}
  
}

Future<dynamic> readData() async{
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

  dynamic notificationsEnabled = prefs.getBool('notificationsEnabled') ?? false;

  dynamic lastResetDate = prefs.getString('lastResetDate');
  if (lastResetDate != null) {
    lastResetDate = DateTime.parse(lastResetDate);
  }

  return (weekSummary, completedExcercises, notificationsEnabled, lastResetDate);
}

List <int> convert2ListInt (List <String> l1){
  return l1.map((e) => int.parse(e)).toList();
}