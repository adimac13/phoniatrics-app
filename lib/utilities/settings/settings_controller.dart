import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/settings/app_settings.dart';
import 'package:phoniatrics_app/utilities/settings/notification_service.dart';
import 'package:phoniatrics_app/utilities/settings/settings_service.dart';
import 'package:phoniatrics_app/views/settings/theme_color.dart';
import 'package:phoniatrics_app/views/settings/display_mode.dart';

class SettingsController extends ChangeNotifier {
  AppSettings _settings = AppSettings(
    appLanguage: Locale('pl'),
    notificationsEnabled: false,
    notificationsHour: 18,
    notificationsMinute: 0,
    color1: ThemeColor.white,
    color2: ThemeColor.red,
    displayMode: DisplayMode.standard,
  );

  final NotificationService _notificationService = NotificationService();
  final SettingsService _settingService = SettingsService();

  Locale get appLanguage => _settings.appLanguage;
  bool get notificationsEnabled => _settings.notificationsEnabled;
  int get notificationsHour => _settings.notificationsHour;
  int get notificationsMinute => _settings.notificationsMinute;
  ThemeColor get color1 => _settings.color1;
  ThemeColor get color2 => _settings.color2;
  DisplayMode get displayMode => _settings.displayMode;
  Map get settingsMap => {
        'appLanguage': _settings.appLanguage.languageCode,
        'notificationsEnabled': _settings.notificationsEnabled,
        'notificationsHour': _settings.notificationsHour,
        'notificationsMinute': _settings.notificationsMinute,
        'color1': _settings.color1.name,
        'color2': _settings.color2.name,
        'displayMode': _settings.displayMode.name,
      };

  Color get mainColor {
    final blended = Color.lerp(color1.color, color2.color, 0.5)!;
    final hsv = HSVColor.fromColor(blended);
    return hsv.withSaturation(0.6).toColor();
  }

  Future<void> init() async {
    await _notificationService.init();
    await load();
  }

  Future<void> load() async {
    _settings = await _settingService.loadSettings();
    notifyListeners();
  }

  Future<void> setLocale(Locale locale, BuildContext context) async {
    if (_settings.appLanguage == locale) return;
    _settings = _settings.copyWith(appLanguage: locale);
    notifyListeners();
    await _settingService.updateLanguage(locale);
  }

  Future<void> setColors(ThemeColor color1, ThemeColor color2) async {
    if (_settings.color1 == color1 && _settings.color2 == color2) return;

    _settings = _settings.copyWith(color1: color1, color2: color2);
    notifyListeners();
    await _settingService.updateColors(color1, color2);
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
      await _settingService.updateNotificationsEnabled(enabled);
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
      await _settingService.updateNotificationsEnabled(enabled);
      await _settingService.updateNotificationsTime(hour, minute);
    }
  }

  Future<void> setDisplayMode(DisplayMode displayMode) async {
    if (_settings.displayMode == displayMode) return;

    _settings = _settings.copyWith(displayMode: displayMode);
    notifyListeners();
    await _settingService.updateDisplayMode(displayMode);
  }

  Future<void> resetSettings() async {
    _settings = AppSettings.initial();
    notifyListeners();
    await _settingService.updateAllSettings(_settings);
  }
}
