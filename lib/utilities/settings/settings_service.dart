import 'package:phoniatrics_app/utilities/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class SettingsService {
  static const _languageKey = 'language';
  static const _notificationsEnabledKey = 'notificationsEnabled';
  static const _notificationsHourKey = 'notificationsHour';
  static const _notificationsMinuteKey = 'notificationsMinute';
  static const _color1Key = 'color1';
  static const _color2Key = 'color2';

  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final language = prefs.getString(_languageKey) ?? 'pl';
    final notificationsEnabled = prefs.getBool(_notificationsEnabledKey) ?? false;
    final notificationsHour = prefs.getInt(_notificationsHourKey) ?? 18;
    final notificationsMinute = prefs.getInt(_notificationsMinuteKey) ?? 0;

    return AppSettings(
      appLanguage: Locale(language),
      notificationsEnabled: notificationsEnabled,
      notificationsHour: notificationsHour,
      notificationsMinute: notificationsMinute,
      color1: Colors.white,
      color2: Colors.red,
    );
  }

  Future<void> updateLanguage(Locale appLanguage) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, appLanguage.languageCode);
  }

  Future<void> updateNotificationsEnabled(bool notificationsEnabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, notificationsEnabled);
  }

  Future<void> updateNotificationsTime(int notificationsHour, int notificationsMinute) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_notificationsHourKey, notificationsHour);
    await prefs.setInt(_notificationsMinuteKey, notificationsMinute);
  }

  Future<void> updateColors(Color color1, Color color2) async {
    final prefs = await SharedPreferences.getInstance();
    // await prefs.setInt('color1', color1.value);
    // await prefs.setInt('color2', color2.value);
  }

}