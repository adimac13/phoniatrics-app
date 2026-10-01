import 'package:flutter/material.dart';

class AppSettings {
  final Locale appLanguage;
  final bool notificationsEnabled;
  final int notificationsHour;
  final int notificationsMinute;

  const AppSettings({ required this.appLanguage,
    required this.notificationsEnabled,
    required this.notificationsHour,
    required this.notificationsMinute,
  });

  AppSettings copyWith({
    Locale? appLanguage,
    bool? notificationsEnabled,
    int? notificationsHour,
    int? notificationsMinute,
  }) {
    return AppSettings(
      appLanguage: appLanguage ?? this.appLanguage,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationsHour: notificationsHour ?? this.notificationsHour,
      notificationsMinute: notificationsMinute ?? this.notificationsMinute,
    );
  }
}