import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class InformationTile extends StatefulWidget {
  // final IconData icon;
  final String titlePL, titleENG, subtitlePL, subtitleENG, textPL, textENG;
  const InformationTile({
    super.key,
    required this.titlePL,
    required this.titleENG,
    required this.subtitlePL,
    required this.subtitleENG,
    required this.textPL,
    required this.textENG,
  });

  @override
  State<InformationTile> createState() => _InformationTileState();
}

class _InformationTileState extends State<InformationTile> {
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
        leading: null,
        // leading: Container(
        //   padding: const EdgeInsets.all(10),
        //   decoration: BoxDecoration(
        //     color: Theme.of(context).primaryColor.withAlpha(20),
        //     borderRadius: BorderRadius.circular(12),
        //   ),
        //   child: Icon(
        //     widget.icon,
        //     color: Theme.of(context).primaryColor,
        //     size: 30,
        //   ),
        // ),
        title: AppText.heading1(
          textPL: widget.titlePL,
          textENG: widget.titleENG,
        ),
        subtitle: AppText.heading3(
          textPL: widget.subtitlePL,
          textENG: widget.subtitleENG,
          color: Colors.grey,
        ),
        iconColor: Theme.of(context).primaryColor,
        collapsedIconColor: Theme.of(context).primaryColor,
        children: <Widget>[
          Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppText.heading2(textPL: widget.textPL, textENG: widget.textENG),
            ],
          ),
        ],
      ),
    );
  }
}
