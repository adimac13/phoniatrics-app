import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/exercise.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/voice_excersises/universal_excercises_view.dart';

class Excercisesv2Tile extends StatelessWidget {
  final Exercise exercise;
  final ProgresState? progresState;

  const Excercisesv2Tile({
    super.key,
    required this.exercise,
    required this.progresState,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([progresState]),
      builder: (context, child) {
        return Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          elevation: 2,
          child: InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => UniversalExcercisesView(
                    exercise: exercise,
                    progresState: progresState,
                  ),
                ),
              );
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText.heading1(
                          textPL: exercise.titlePL,
                          textENG: exercise.titleENG,
                          color: Colors.black87,
                        ),
                        const SizedBox(height: 4),
                        AppText.heading3(
                          textPL: exercise.subtitlePL,
                          textENG: exercise.subtitleENG,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 10),
                        AppText.heading3(
                          textPL: exercise.time,
                          textENG: exercise.time,
                          color: Colors.grey.shade600,
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  progresState!.isCompleted(exercise.id)
                      ? Icon(
                          Icons.check_circle,
                          size: 29,
                          color: Colors.green.shade700,
                        )
                      : Icon(
                          Icons.arrow_forward_ios,
                          size: 29,
                          color: Colors.blue.shade700,
                        ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
