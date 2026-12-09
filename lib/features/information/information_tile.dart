/// Expandable card displaying an informational topic and body text.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

/// Collapsible card showing [titlePL]/[titleENG] and expanding to reveal
/// [textPL]/[textENG].
class InformationTile extends StatefulWidget {
  final String titlePL, titleENG, textPL, textENG;

  /// Creates an [InformationTile] with Polish and English titles and body copy.
  const InformationTile({
    super.key,
    required this.titlePL,
    required this.titleENG,
    required this.textPL,
    required this.textENG,
  });

  /// Creates the mutable state for this [InformationTile].
  @override
  State<InformationTile> createState() => _InformationTileState();
}

/// State for [InformationTile].
class _InformationTileState extends State<InformationTile> {
  bool _isExpanded = false;

  /// Builds the shadowed container wrapping an [ExpansionTile].
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(100),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ExpansionTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        onExpansionChanged: (bool expanded) {
          setState(() {
            _isExpanded = expanded;
          });
        },
        leading: null,
        title: AppText.heading1(
          textPL: widget.titlePL,
          textENG: widget.titleENG,
        ),
        subtitle: AppText.heading3(
          textPL: _isExpanded ? "Kliknij, aby zwinąć" : "Kliknij, aby rozwinąć",
          textENG: _isExpanded ? "Click to collapse" : "Click to expand",
          color: Colors.grey,
        ),
        iconColor: Theme.of(context).primaryColor,
        collapsedIconColor: Theme.of(context).primaryColor,
        children: <Widget>[
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.heading2(textPL: widget.textPL, textENG: widget.textENG, textAlign: TextAlign.justify),
            ],
          ),
        ],
      ),
    );
  }
}
