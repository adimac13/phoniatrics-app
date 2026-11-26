import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/app_settings.dart';
import 'package:phoniatrics_app/app/settings/notification_service.dart';
import 'package:phoniatrics_app/app/settings/settings_store.dart';
import 'package:phoniatrics_app/app/settings/theme_color.dart';
import 'package:phoniatrics_app/app/settings/display_mode.dart';

class SettingsController extends ChangeNotifier {
  AppSettings _settings = AppSettings.initial();

  final NotificationService _notificationService = NotificationService();
  final SettingsStore _settingsStore = SettingsStore();

  Locale get appLanguage => _settings.appLanguage;
  bool get notificationsEnabled => _settings.notificationsEnabled;
  int get notificationsHour => _settings.notificationsHour;
  int get notificationsMinute => _settings.notificationsMinute;
  ThemeColor get color1 => _settings.color1;
  ThemeColor get color2 => _settings.color2;
  DisplayMode get displayMode => _settings.displayMode;
  List<int> get subjectiveScoreWeights => _settings.subjectiveScoreWeights;
  Map get settingsMap => {
    'appLanguage': _settings.appLanguage.languageCode,
    'notificationsEnabled': _settings.notificationsEnabled,
    'notificationsHour': _settings.notificationsHour,
    'notificationsMinute': _settings.notificationsMinute,
    'color1': _settings.color1.name,
    'color2': _settings.color2.name,
    'displayMode': _settings.displayMode.name,
    'subjectiveScoreWeights': _settings.subjectiveScoreWeights,
  };

  Color get mainColor {
    final blended = Color.lerp(color1.color, color2.color, 0.5)!;
    final hsv = HSVColor.fromColor(blended);
    if (_settings.displayMode == DisplayMode.standard){
      return hsv.withSaturation(0.6).toColor();
    } else{
      return hsv.withSaturation(1.0).toColor();
    }
    
  }

  Future<void> init() async {
    await _notificationService.init();
    await load();
  }

  Future<void> load() async {
    _settings = await _settingsStore.loadSettings();
    notifyListeners();
  }

  Future<void> setLocale(Locale locale, BuildContext context) async {
    if (_settings.appLanguage == locale) return;
    _settings = _settings.copyWith(appLanguage: locale);
    notifyListeners();
    await _settingsStore.updateLanguage(locale);
  }

  Future<void> setColors(ThemeColor color1, ThemeColor color2) async {
    if (_settings.color1 == color1 && _settings.color2 == color2) return;

    _settings = _settings.copyWith(color1: color1, color2: color2);
    notifyListeners();
    await _settingsStore.updateColors(color1, color2);
  }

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

  Future<void> setDisplayMode(DisplayMode displayMode) async {
    if (_settings.displayMode == displayMode) return;

    _settings = _settings.copyWith(displayMode: displayMode);
    notifyListeners();
    await _settingsStore.updateDisplayMode(displayMode);
  }

  Future<void> setSubjectiveScoreWeights(List<int> weights) async {
    _settings = _settings.copyWith(
      subjectiveScoreWeights: List<int>.from(weights),
    );
    notifyListeners();
    await _settingsStore.updateSubjectiveScoreWeights(
      _settings.subjectiveScoreWeights,
    );
  }

  Future<void> resetSettings() async {
    _settings = AppSettings.initial();
    notifyListeners();
    await _settingsStore.updateAllSettings(_settings);
  }
}
