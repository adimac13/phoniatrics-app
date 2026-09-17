import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/constants.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/excercises_tile.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';

class ExcercisesView extends StatelessWidget {
  final LanguageState? languageState;
  final ProgresState? progresState;
  const ExcercisesView({
    super.key,
    required this.languageState,
    required this.progresState,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([languageState, progresState]),
      builder: (context, child) {
        final isPolish = languageState?.locale.languageCode == 'pl';

        // Getting names of the excersises in current language
        final currentBreathing = isPolish ? breathingPL : breathingEN;
        final completedBreathing =
            progresState?.getCompletedCount(currentBreathing) ?? 0;
        final valBreathing = currentBreathing.isEmpty
            ? 0.0
            : completedBreathing / currentBreathing.length;

        final currentVocal = isPolish ? vocalPL : vocalEN;
        final completedVocal =
            progresState?.getCompletedCount(currentVocal) ?? 0;
        final valVocal = currentVocal.isEmpty
            ? 0.0
            : completedVocal / currentVocal.length;

        final currentArtic = isPolish ? articulationPL : articulationEN;
        final completedArtic =
            progresState?.getCompletedCount(currentArtic) ?? 0;
        final valArtic = currentArtic.isEmpty
            ? 0.0
            : completedArtic / currentArtic.length;

        final currentRelax = isPolish ? relaxationPL : relaxationEN;
        final completedRelax =
            progresState?.getCompletedCount(currentRelax) ?? 0;
        final valRelax = currentRelax.isEmpty
            ? 0.0
            : completedRelax / currentRelax.length;

        return Scaffold(
          appBar: AppBarPhoniatrics(titlePL: "Ćwiczenia głosowe", titleENG: "Voice excersises", languageState: languageState),
          body: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFF7FAFF), Color.fromARGB(255, 223, 108, 127)],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      isPolish
                          ? 'Jakie ćwiczenia cię interesują?'
                          : 'What exercises are you interested in?',
                      style: GoogleFonts.poppins(
                        color: Colors.red,
                        fontSize: 25.0,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 40, width: 80),
                    Expanded(
                      child: Column(
                        spacing: 20,
                        children: [
                          ExcercisesTile(
                            title: isPolish
                                ? 'Ćwiczenia oddechowe'
                                : 'Breathing Excercises',
                            subtitle: isPolish
                                ? 'Popraw kontrolę oddechu'
                                : 'Improve breath control',
                            progressText: isPolish
                                ? '$completedBreathing z ${currentBreathing.length} ćwiczeń ukończonych'
                                : '$completedBreathing of ${currentBreathing.length} exercises completed',
                            percentText: '${(valBreathing * 100).toInt()}%',
                            progressValue: valBreathing,
                            icon: Icons.air,
                            routeName: '/breathingRoute',
                          ),
                          ExcercisesTile(
                            title: isPolish
                                ? 'Rozgrzewka wokalna'
                                : 'Vocal Warm-ups',
                            subtitle: isPolish
                                ? 'Przygotuj swój głos do pracy'
                                : 'Prepare your voice for work',
                            progressText: isPolish
                                ? '$completedVocal z ${currentVocal.length} ćwiczeń ukończonych'
                                : '$completedVocal of ${currentVocal.length} exercises completed',
                            percentText: '${(valVocal * 100).toInt()}%',
                            progressValue: valVocal,
                            icon: Icons.music_note,
                            routeName: '/vocalRoute',
                          ),
                          ExcercisesTile(
                            title: isPolish ? 'Artykulacja' : 'Articulation',
                            subtitle: isPolish
                                ? 'Ćwicz wyraźną wymowę'
                                : 'Practice clear pronunciation',
                            progressText: isPolish
                                ? '$completedArtic z ${currentArtic.length} ćwiczeń ukończonych'
                                : '$completedArtic of ${currentArtic.length} exercises completed',
                            percentText: '${(valArtic * 100).toInt()}%',
                            progressValue: valArtic,
                            icon: Icons.theater_comedy,
                            routeName: '/articulationRoute',
                          ),
                          ExcercisesTile(
                            title: isPolish
                                ? 'Techniki relaksacyjne'
                                : 'Relaxation Techniques',
                            subtitle: isPolish
                                ? 'Zmniejsz napięcie mięśniowe'
                                : 'Reduce muscle tension',
                            progressText: isPolish
                                ? '$completedRelax z ${currentRelax.length} ćwiczeń ukończonych'
                                : '$completedRelax of ${currentRelax.length} exercises completed',
                            percentText: '${(valRelax * 100).toInt()}%',
                            progressValue: valRelax,
                            icon: Icons.self_improvement,
                            routeName: '/realxationRoute',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
