/// ChangeNotifier class that coordinates settings state and daily reminder scheduling.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/app_settings.dart';
import 'package:phoniatrics_app/app/settings/notification_service.dart';
import 'package:phoniatrics_app/app/settings/settings_store.dart';
import 'package:phoniatrics_app/app/settings/theme_color.dart';
import 'package:phoniatrics_app/app/settings/display_mode.dart';

/// Manages [AppSettings] in memory, persists updates via [SettingsStore] and
/// syncs daily reminders through [NotificationService].
class SettingsController extends ChangeNotifier {
  AppSettings _settings = AppSettings.initial();

  final NotificationService _notificationService = NotificationService();
  final SettingsStore _settingsStore = SettingsStore();

  /// Currently selected application locale.
  Locale get appLanguage => _settings.appLanguage;

  /// Whether daily voice-training notifications are enabled.
  bool get notificationsEnabled => _settings.notificationsEnabled;

  /// Scheduled hour for the daily reminder.
  int get notificationsHour => _settings.notificationsHour;

  /// Scheduled minute for the daily reminder.
  int get notificationsMinute => _settings.notificationsMinute;

  /// First gradient theme color.
  ThemeColor get color1 => _settings.color1;

  /// Secondary gradient theme color.
  ThemeColor get color2 => _settings.color2;

  /// Active UI display mode.
  DisplayMode get displayMode => _settings.displayMode;

  /// Per-parameter integer weights used for voice parameters scoring.
  List<int> get voiceParametersScoreWeights =>
      _settings.voiceParametersScoreWeights;

  /// Map representation of the current settings values.
  Map get settingsMap => {
    'appLanguage': _settings.appLanguage.languageCode,
    'notificationsEnabled': _settings.notificationsEnabled,
    'notificationsHour': _settings.notificationsHour,
    'notificationsMinute': _settings.notificationsMinute,
    'color1': _settings.color1.name,
    'color2': _settings.color2.name,
    'displayMode': _settings.displayMode.name,
    'voiceParametersScoreWeights': _settings.voiceParametersScoreWeights,
  };

  /// Computes the theme primary color by blending [color1] and [color2] and
  /// adjusting HSV saturation based on [displayMode].
  Color get mainColor {
    final blended = Color.lerp(color1.color, color2.color, 0.5)!;
    final hsv = HSVColor.fromColor(blended);
    if (_settings.displayMode == DisplayMode.standard){
      return hsv.withSaturation(0.6).toColor();
    } else{
      return hsv.withSaturation(1.0).toColor();
    }
    
  }

  /// Initializes notifications and loads settings from storage.
  Future<void> init() async {
    await _notificationService.init();
    await load();
  }

  /// Loads settings from [SettingsStore] and notifies listeners.
  Future<void> load() async {
    _settings = await _settingsStore.loadSettings();
    notifyListeners();
  }

  /// Updates the application locale to [locale] and persists the change.
  Future<void> setLocale(Locale locale, BuildContext context) async {
    if (_settings.appLanguage == locale) return;
    _settings = _settings.copyWith(appLanguage: locale);
    notifyListeners();
    await _settingsStore.updateLanguage(locale);
  }

  /// Updates [color1] and [color2], notifies listeners and persists them.
  Future<void> setColors(ThemeColor color1, ThemeColor color2) async {
    if (_settings.color1 == color1 && _settings.color2 == color2) return;

    _settings = _settings.copyWith(color1: color1, color2: color2);
    notifyListeners();
    await _settingsStore.updateColors(color1, color2);
  }

  /// Enables or disables daily notifications at [hour]:[minute] with [title]
  /// and [body], updating both [NotificationService] and [SettingsStore].
  Future<void> setNotifications(
    bool enabled,
    int hour,
    int minute,
    String title,
    String body,
  ) async {
    if (_settings.notificationsEnabled == enabled &&
        _settings.notificationsHour == hour &&
        _settings.notificationsMinute == minute)
      return;

    if (!enabled) {
      await _notificationService.cancelNotification();
      _settings = _settings.copyWith(
        notificationsEnabled: enabled,
        notificationsHour: hour,
        notificationsMinute: minute,
      );
      notifyListeners();
      await _settingsStore.updateNotificationsEnabled(enabled);
    } else {
      _settings = _settings.copyWith(
        notificationsEnabled: enabled,
        notificationsHour: hour,
        notificationsMinute: minute,
      );
      notifyListeners();
      await _notificationService.scheduleDailyNotification(
        hour: hour,
        minute: minute,
        title: title,
        body: body,
        isPolish: _settings.appLanguage.languageCode == 'pl',
      );
      await _settingsStore.updateNotificationsEnabled(enabled);
      await _settingsStore.updateNotificationsTime(hour, minute);
    }
  }

  /// Updates [displayMode], notifies listeners and persists the change.
  Future<void> setDisplayMode(DisplayMode displayMode) async {
    if (_settings.displayMode == displayMode) return;

    _settings = _settings.copyWith(displayMode: displayMode);
    notifyListeners();
    await _settingsStore.updateDisplayMode(displayMode);
  }

  /// Replaces voice parameters score weights with a copy of [weights] and persists them.
  Future<void> setVoiceParametersScoreWeights(List<int> weights) async {
    _settings = _settings.copyWith(
      voiceParametersScoreWeights: List<int>.from(weights),
    );
    notifyListeners();
    await _settingsStore.updateVoiceParametersScoreWeights(
      _settings.voiceParametersScoreWeights,
    );
  }

  /// Resets all settings to [AppSettings.initial] and persists them.
  Future<void> resetSettings() async {
    _settings = AppSettings.initial();
    notifyListeners();
    await _settingsStore.updateAllSettings(_settings);
  }
}
