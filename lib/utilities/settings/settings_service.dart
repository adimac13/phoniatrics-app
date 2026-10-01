import 'package:phoniatrics_app/utilities/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class SettingsService {
  static const _languageKey = 'language';
  static const _notificationsEnabledKey = 'notificationsEnabled';
  static const _notificationsHourKey = 'notificationsHour';
  static const _notificationsMinuteKey = 'notificationsMinute';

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

}