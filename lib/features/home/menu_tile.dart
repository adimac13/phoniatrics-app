/// Navigation card widget used inside the home menu.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/app/settings/display_mode.dart';

/// Tappable card displaying an [icon] and [title] that pushes [routeName].
class MenuTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final String routeName;

  /// Creates a [MenuTile] with [title], [icon] and destination [routeName].
  const MenuTile({
    super.key,
    required this.title,
    required this.icon,
    required this.routeName,
  });

  /// Builds the rounded card with padding adjusted for the active display mode.
  @override
  Widget build(BuildContext context) {
    bool isStandard =
        SettingsScope.of(context).displayMode == DisplayMode.standard;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(50),
      elevation: 2,
      child: InkWell(
        onTap: () {
          Navigator.pushNamed(context, routeName);
        },
        child: Padding(
          padding: EdgeInsets.all(isStandard ? 10 : 40),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 40, color: Theme.of(context).primaryColor),
              const SizedBox(height: 10),
              AppText.tile(
                textPL: title,
                textENG: title,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
