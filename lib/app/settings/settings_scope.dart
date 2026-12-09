/// Inherited widget exposing [SettingsController] to the widget subtree.
library;

import 'package:flutter/cupertino.dart';
import 'package:phoniatrics_app/app/settings/settings_controller.dart';

/// Propagates [SettingsController] updates to dependent widgets via [InheritedNotifier].
class SettingsScope extends InheritedNotifier<SettingsController> {
  /// Creates a scope supplying [settingsController] to [child].
  const SettingsScope({
    super.key,
    required SettingsController settingsController,
    required super.child,
  }) : super(notifier: settingsController);

  /// Returns the [SettingsController] from [context] and registers a dependency.
  static SettingsController of(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SettingsScope>()!
        .notifier!;
  }
}
