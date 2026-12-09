/// Reusable header row for settings cards with a tinted icon, title and
/// subtitle.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

/// Displays a leading [icon] badge alongside a title and subtitle.
class SettingTitle extends StatelessWidget {
  final String titlePL, titleENG, subtitlePL, subtitleENG;
  final Icon icon;

  /// Creates a [SettingTitle] with titles, subtitles and leading
  /// [icon].
  const SettingTitle({
    super.key,
    required this.titlePL,
    required this.titleENG,
    required this.subtitlePL,
    required this.subtitleENG,
    required this.icon,
  });

  /// Builds the settings card header row.
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor.withAlpha(30),
            borderRadius: BorderRadius.circular(14),
          ),
          child: icon,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.heading1(textPL: titlePL, textENG: titleENG),
              AppText.heading2(
                textPL: subtitlePL,
                textENG: subtitleENG,
                color: Colors.grey,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
