import 'package:flutter/material.dart';
import 'package:phoniatrics_app/views/settings/theme_color.dart';

class AppSettings {
  final Locale appLanguage;
  final bool notificationsEnabled;
  final int notificationsHour;
  final int notificationsMinute;
  final ThemeColor color1, color2;

  const AppSettings({ required this.appLanguage,
    required this.notificationsEnabled,
    required this.notificationsHour,
    required this.notificationsMinute,
    required this.color1,
    required this.color2,
  });

  AppSettings copyWith({
    Locale? appLanguage,
    bool? notificationsEnabled,
    int? notificationsHour,
    int? notificationsMinute,
    ThemeColor? color1,
    ThemeColor? color2,
  }) {
    return AppSettings(
      appLanguage: appLanguage ?? this.appLanguage,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      notificationsHour: notificationsHour ?? this.notificationsHour,
      notificationsMinute: notificationsMinute ?? this.notificationsMinute,
      color1: color1 ?? this.color1,
      color2: color2 ?? this.color2,
    );
  }
}