import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/voice_test/recording/countdown_view.dart';

class VoiceInstructionsView extends StatefulWidget {
  const VoiceInstructionsView({super.key});

  @override
  State<VoiceInstructionsView> createState() => _VoiceInstructionsViewState();
}

class _VoiceInstructionsViewState extends State<VoiceInstructionsView> {
  @override
  Widget build(BuildContext context) {
    String topTextPL =
        'Przed rozpoczęciem testu upewnij się, że spełnione są poniższe warunki.';
    String topTextENG =
        'Before starting the test, make sure the following conditions are met.';

    List<Requirement> requirements = [
      Requirement(
        icon: Icons.volume_off,
        textPL: 'W pomieszczeniu panuje cisza.',
        textENG: 'The room is quiet.',
      ),
      Requirement(
        icon: Icons.speaker,
        textPL: 'Znajdujesz się w odległości ok. 20 cm od głośnika.',
        textENG: 'You are standing approximately 20 cm away from the speaker.',
      ),
      Requirement(
        icon: Icons.bluetooth_disabled_rounded,
        textPL: 'Nie masz połączonych słuchwek bluetooth z telefonem.',
        textENG:
            'You do not have any Bluetooth headphones connected to your phone.',
      ),
    ];

    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: "Badanie głosu",
        titleENG: "Voice test",
      ),

      body: AppBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        AppText.title(textPL: topTextPL, textENG: topTextENG),
                        const SizedBox(height: 20),
                        Column(
                          spacing: 20,
                          children: requirements.map((requirement) {
                            return Row(
                              children: [
                                Icon(
                                  requirement.icon,
                                  color: Theme.of(context).primaryColor
                                      .withAlpha(130),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: AppText.heading1(
                                    textPL: requirement.textPL,
                                    textENG: requirement.textENG,
                                  ),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        gradient: const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 95, 85, 85),
                            Color.fromARGB(255, 45, 38, 38),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: ElevatedButton(
                        onPressed: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => CountdownView()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          padding: const EdgeInsets.symmetric(vertical: 18),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.play_circle_fill_rounded,
                              color: Colors.white,
                              size: 28,
                            ),
                            const SizedBox(width: 12),
                            AppText.heading1(
                              textPL: 'Rozpocznij test',
                              textENG: 'Start test',
                              color: Colors.white,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class Requirement {
  final IconData icon;
  final String textPL;
  final String textENG;

  Requirement({
    required this.icon,
    required this.textPL,
    required this.textENG,
  });
}
