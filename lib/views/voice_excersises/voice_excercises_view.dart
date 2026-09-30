import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/constants.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/excercises_tile.dart';
import 'package:phoniatrics_app/utilities/language_state.dart';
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
    progresState?.resetStatistics();
    
    return AnimatedBuilder(
      animation: Listenable.merge([languageState, progresState]),
      builder: (context, child) {
        final isPolish = languageState?.locale.languageCode == 'pl';

        // Getting names of the excersises in current language
        final completedBreathing =
            progresState?.getCompletedCount(breathingExercises) ?? 0;
        final valBreathing = breathingExercises.isEmpty
            ? 0.0
            : completedBreathing / breathingExercises.length;

        final completedVocal =
            progresState?.getCompletedCount(vocalExercises) ?? 0;
        final valVocal = vocalExercises.isEmpty
            ? 0.0
            : completedVocal / vocalExercises.length;

        final completedArtic =
            progresState?.getCompletedCount(articulationExercises) ?? 0;
        final valArtic = articulationExercises.isEmpty
            ? 0.0
            : completedArtic / articulationExercises.length;

        final completedRelax =
            progresState?.getCompletedCount(relaxationExercises) ?? 0;
        final valRelax = relaxationExercises.isEmpty
            ? 0.0
            : completedRelax / relaxationExercises.length;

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
                                ? '$completedBreathing z ${breathingExercises.length} ćwiczeń ukończonych'
                                : '$completedBreathing of ${breathingExercises.length} exercises completed',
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
                                ? '$completedVocal z ${vocalExercises.length} ćwiczeń ukończonych'
                                : '$completedVocal of ${vocalExercises.length} exercises completed',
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
                                ? '$completedArtic z ${articulationExercises.length} ćwiczeń ukończonych'
                                : '$completedArtic of ${articulationExercises.length} exercises completed',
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
                                ? '$completedRelax z ${relaxationExercises.length} ćwiczeń ukończonych'
                                : '$completedRelax of ${relaxationExercises.length} exercises completed',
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
