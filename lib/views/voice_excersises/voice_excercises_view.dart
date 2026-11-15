import 'package:flutter/material.dart';
import 'package:phoniatrics_app/constants.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/excercises_tile.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class ExcercisesView extends StatelessWidget {
  final ProgresState? progresState;
  const ExcercisesView({super.key, required this.progresState});

  @override
  Widget build(BuildContext context) {
    progresState?.resetStatistics();

    return AnimatedBuilder(
      animation: Listenable.merge([progresState]),
      builder: (context, child) {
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
          appBar: AppBarPhoniatrics(
            titlePL: "Ćwiczenia głosowe",
            titleENG: "Voice excersises",
          ),
          body: Container(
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
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppText.title(
                        textPL: 'Jakie ćwiczenia cię interesują?',
                        textENG: 'What exercises are you interested in?',
                        color: Theme.of(context).primaryColor,
                      ),
                      const SizedBox(height: 40, width: 80),
                      Column(
                        spacing: 20,
                        children: [
                          ExcercisesTile(
                            titlePL: "Ćwiczenia oddechowe",
                            titleENG: "Breathing Excercises",
                            subtitlePL: 'Popraw kontrolę oddechu',
                            subtitleENG: 'Improve breath control',
                            progressTextPL:
                                '$completedBreathing z ${breathingExercises.length} ćwiczeń ukończonych',
                            progressTextENG:
                                '$completedBreathing of ${breathingExercises.length} exercises completed',
                            percentText: '${(valBreathing * 100).toInt()}%',
                            progressValue: valBreathing,
                            icon: Icons.air,
                            routeName: '/breathingRoute',
                          ),
                          ExcercisesTile(
                            titlePL: 'Ćwiczenia wokalne',
                            titleENG: 'Vocal Exercises',
                            subtitlePL: 'Przygotuj swój głos do pracy',
                            subtitleENG: 'Prepare your voice for work',
                            progressTextPL:
                                '$completedVocal z ${vocalExercises.length} ćwiczeń ukończonych',
                            progressTextENG:
                                '$completedVocal of ${vocalExercises.length} exercises completed',
                            percentText: '${(valVocal * 100).toInt()}%',
                            progressValue: valVocal,
                            icon: Icons.music_note,
                            routeName: '/vocalRoute',
                          ),
                          ExcercisesTile(
                            titlePL: 'Ćwiczenia artykulacyjne',
                            titleENG: 'Articulation Exercises',
                            subtitlePL: 'Ćwicz wyraźną wymowę',
                            subtitleENG: 'Practice clear pronunciation',
                            progressTextPL:
                                '$completedArtic z ${articulationExercises.length} ćwiczeń ukończonych',
                            progressTextENG:
                                '$completedArtic of ${articulationExercises.length} exercises completed',
                            percentText: '${(valArtic * 100).toInt()}%',
                            progressValue: valArtic,
                            icon: Icons.theater_comedy,
                            routeName: '/articulationRoute',
                          ),
                          ExcercisesTile(
                            titlePL: 'Ćwiczenia relaksacyjne',
                            titleENG: 'Relaxation Exercises',
                            subtitlePL: 'Zmniejsz napięcie mięśniowe',
                            subtitleENG: 'Reduce muscle tension',
                            progressTextPL:
                                '$completedRelax z ${relaxationExercises.length} ćwiczeń ukończonych',
                            progressTextENG:
                                '$completedRelax of ${relaxationExercises.length} exercises completed',
                            percentText: '${(valRelax * 100).toInt()}%',
                            progressValue: valRelax,
                            icon: Icons.self_improvement,
                            routeName: '/relaxationRoute',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
