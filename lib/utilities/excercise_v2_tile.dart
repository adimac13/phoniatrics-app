import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/utilities/exercise.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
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
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';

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
                        Text(
                          exercise.title(isPolish),
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          exercise.subtitle(isPolish),
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          exercise.time,
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  progresState!.isCompleted(exercise.id) ? Icon(Icons.check_circle, size: 29, color: Colors.green.shade700) : Icon(Icons.arrow_forward_ios, size: 29, color: Colors.blue.shade700),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
