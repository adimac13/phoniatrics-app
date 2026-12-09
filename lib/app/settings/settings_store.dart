/// Storage for [AppSettings] using SharedPreferences.
library;

import 'package:phoniatrics_app/app/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/theme_color.dart';
import 'package:phoniatrics_app/app/settings/display_mode.dart';
import 'package:phoniatrics_app/features/voice_test/analysis/voice_acoustic_parameters.dart';

/// Reads and writes [AppSettings] values in [SharedPreferences].
class SettingsStore {
  static const _languageKey = 'language';
  static const _notificationsEnabledKey = 'notificationsEnabled';
  static const _notificationsHourKey = 'notificationsHour';
  static const _notificationsMinuteKey = 'notificationsMinute';
  static const _color1Key = 'color1';
  static const _color2Key = 'color2';
  static const _displayModeKey = 'displayMode';
  static const _voiceParametersScoreWeightsKey = 'voiceParametersScoreWeights';

  /// Reads persisted settings from [SharedPreferences], falling back to default values if needed.
  Future<AppSettings> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final language = prefs.getString(_languageKey) ?? 'pl';
    final notificationsEnabled =
        prefs.getBool(_notificationsEnabledKey) ?? false;
    final notificationsHour = prefs.getInt(_notificationsHourKey) ?? 18;
    final notificationsMinute = prefs.getInt(_notificationsMinuteKey) ?? 0;
    final color1Value = prefs.getInt(_color1Key) ?? ThemeColor.white.id;
    final color2Value = prefs.getInt(_color2Key) ?? ThemeColor.red.id;
    final displayModeValue =
        prefs.getInt(_displayModeKey) ?? DisplayMode.standard.index;
    final expectedWeightCount = voiceParametersWithReferenceRanges.length;
    final rawWeights = prefs.getStringList(_voiceParametersScoreWeightsKey);
    final voiceParametersScoreWeights =
        rawWeights != null && rawWeights.length == expectedWeightCount
            ? rawWeights.map((e) => int.tryParse(e) ?? 1).toList()
            : List.filled(expectedWeightCount, 1);

    return AppSettings(
      appLanguage: Locale(language),
      notificationsEnabled: notificationsEnabled,
      notificationsHour: notificationsHour,
      notificationsMinute: notificationsMinute,
      color1: ThemeColor.values.firstWhere((color) => color.id == color1Value),
      color2: ThemeColor.values.firstWhere((color) => color.id == color2Value),
      displayMode: DisplayMode.values.firstWhere(
        (mode) => mode.index == displayModeValue,
      ),
      voiceParametersScoreWeights: voiceParametersScoreWeights,
    );
  }

  /// Updates the language code of [appLanguage].
  Future<void> updateLanguage(Locale appLanguage) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, appLanguage.languageCode);
  }

  /// Updates whether daily notifications are enabled ([notificationsEnabled]).
  Future<void> updateNotificationsEnabled(bool notificationsEnabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_notificationsEnabledKey, notificationsEnabled);
  }

  /// Updates the daily reminder [notificationsHour] and [notificationsMinute].
  Future<void> updateNotificationsTime(
    int notificationsHour,
    int notificationsMinute,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_notificationsHourKey, notificationsHour);
    await prefs.setInt(_notificationsMinuteKey, notificationsMinute);
  }

  /// Updates the selected theme color IDs for [color1] and [color2].
  Future<void> updateColors(ThemeColor color1, ThemeColor color2) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_color1Key, color1.id);
    await prefs.setInt(_color2Key, color2.id);
  }

  /// Updates the index of [displayMode].
  Future<void> updateDisplayMode(DisplayMode displayMode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_displayModeKey, displayMode.index);
  }

  /// Updates [weights] as a list of integer strings.
  Future<void> updateVoiceParametersScoreWeights(List<int> weights) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _voiceParametersScoreWeightsKey,
      weights.map((w) => w.toString()).toList(),
    );
  }

  /// Saves every field of [settings] to [SharedPreferences].
  Future<void> updateAllSettings(AppSettings settings) async {
    await updateLanguage(settings.appLanguage);
    await updateNotificationsEnabled(settings.notificationsEnabled);
    await updateNotificationsTime(settings.notificationsHour, settings.notificationsMinute);
    await updateColors(settings.color1, settings.color2);
    await updateDisplayMode(settings.displayMode);
    await updateVoiceParametersScoreWeights(
      settings.voiceParametersScoreWeights,
    );
  }
}
