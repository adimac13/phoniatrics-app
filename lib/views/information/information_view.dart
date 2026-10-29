import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/views/information/information_tile.dart';

class InformationView extends StatefulWidget {
  const InformationView({super.key});

  @override
  State<InformationView> createState() => _InformationViewState();
}

class _InformationViewState extends State<InformationView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: 'Dowiedz się więcej',
        titleENG: 'Learn more',
      ),
      body: Container(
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
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                const InformationTile(
                  // icon: Icons.info_outline_rounded,
                  titlePL: "Dlaczego temat chorób głosu jest taki ważny?",
                  titleENG: "Why is the topic of voice disorders so important?",
                  subtitlePL: "Kliknij, aby rozwinąć",
                  subtitleENG: "Click to expand",
                  textPL: "Choroby głosu mają istotny wpływ na codzienne życie i komunikację.",
                  textENG: "Voice disorders have a significant impact on daily life and communication.",
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
