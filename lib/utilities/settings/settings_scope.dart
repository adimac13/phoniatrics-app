import 'package:flutter/cupertino.dart';
import 'package:phoniatrics_app/utilities/settings/settings_controller.dart';

class SettingsScope extends InheritedNotifier<SettingsController> {
  const SettingsScope({
    super.key,
    required SettingsController settingsController,
    required super.child,
  }) : super(notifier: settingsController);

  static SettingsController of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SettingsScope>()!
        .notifier!;
  }
}
