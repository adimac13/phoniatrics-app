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

  dynamic notificationsEnabled = prefs.getBool('notificationsEnabled') ?? false;

  return (weekSummary, notificationsEnabled);
}

List <int> convert2ListInt (List <String> l1){
  List <int> l2 = [];

  for (String el in l1){
    l2.add(int.parse(el));
  }

  return l2;
}