/// Full-screen gradient background widget driven by user theme color settings.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';

/// Renders a full-size linear gradient using the active `color1` and `color2`
/// from [SettingsScope] behind [child].
class AppBackground extends StatelessWidget {
  final Widget? child;

  /// Creates an [AppBackground] optionally wrapping [child].
  const AppBackground({super.key, this.child});

  /// Builds a full-bleed [Container] with a two-color gradient from [SettingsScope].
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            SettingsScope.of(context).color1.color,
            SettingsScope.of(context).color2.color,
          ],
        ),
      ),
      child: child,
    );
  }
}
