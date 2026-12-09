/// Main landing screen displaying the app bar, prompt heading and [HomeMenu].
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/home/home_menu.dart';

/// Home screen scaffold for navigating to the app features.
class HomeView extends StatelessWidget {
  /// Creates a [HomeView].
  const HomeView({super.key});

  /// Builds the home scaffold with header text and [HomeMenu].
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: "Zdrowie głosu",
        titleENG: "Voice health",
      ),
      body: AppBackground(
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(left: 20, right: 20, top: 20),
            child: Column(
              children: [
                AppText.main(
                  textPL: 'Na co masz ochotę?',
                  textENG: 'What do you want to do?',
                  color: Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 20),
                HomeMenu(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
