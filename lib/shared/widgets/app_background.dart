import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';

class AppBackground extends StatelessWidget {
  final Widget? child;
  const AppBackground({super.key, this.child});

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
