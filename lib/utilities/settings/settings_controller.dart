import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/settings/app_settings.dart';
import 'package:phoniatrics_app/utilities/settings/notification_service.dart';
import 'package:phoniatrics_app/utilities/settings/settings_service.dart';

class SettingsController extends ChangeNotifier {
  final NotificationService _notificationService;
  final SettingsService _settingService;


  SettingsController(this._notificationService, this._settingService);

  AppSettings _settings = AppSettings(
    appLanguage: Locale('pl'),
    notificationsEnabled: false,
    notificationsHour: 18,
    notificationsMinute: 0,
  );

  Locale get appLanguage => _settings.appLanguage;
  bool get notificationsEnabled => _settings.notificationsEnabled;
  int get notificationsHour => _settings.notificationsHour;
  int get notificationsMinute => _settings.notificationsMinute;

  Future<void> load() async {
    _settings = await _settingService.loadSettings();
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    if (_settings.appLanguage == locale) return;
    _settings = _settings.copyWith(appLanguage: locale);
    notifyListeners();
    await _settingService.updateLanguage(locale);
  }

  Future<void> setNotifications(bool enabled, int hour, int minute, String title, String body) async {
    if (_settings.notificationsEnabled == enabled && _settings.notificationsHour == hour && _settings.notificationsMinute == minute) return;

    if (!enabled) {
      _notificationService.cancelNotification();
      _settings = _settings.copyWith(notificationsEnabled: enabled, notificationsHour: hour, notificationsMinute: minute);
      notifyListeners();
      await _settingService.updateNotificationsEnabled(enabled);
    } else {
      _settings = _settings.copyWith(
        notificationsEnabled: enabled,
        notificationsHour: hour,
        notificationsMinute: minute,
      );
      notifyListeners();
      _notificationService.scheduleDailyNotification(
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

}