/// Pre-test instructions screen listing recording requirements and requesting
/// user consent before starting the voice test.
library;

import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_background.dart';
import 'package:phoniatrics_app/shared/widgets/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:phoniatrics_app/features/voice_test/recording/countdown_view.dart';

/// Displays preparation requirements for the voice test and opens a consent
/// dialog before proceeding to [CountdownView].
class VoiceInstructionsView extends StatefulWidget {
  /// Creates a [VoiceInstructionsView].
  const VoiceInstructionsView({super.key});

  /// Creates the mutable state for this widget.
  @override
  State<VoiceInstructionsView> createState() => _VoiceInstructionsViewState();
}

/// State for [VoiceInstructionsView].
class _VoiceInstructionsViewState extends State<VoiceInstructionsView> {
  /// Shows the medical disclaimer and local-processing consent dialog,
  /// returning `true` if the user agrees.
  Future<bool?> _showConsentDialog(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: AppText.heading1(
            textPL: 'Zgoda i oświadczenie',
            textENG: 'Consent & Disclaimer',
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.heading2(
                  textPL:
                      '1. Aplikacja nie stanowi wyrobu medycznego ani diagnozy lekarskiej. Wszelkie wątpliwości i wyniki należy skonsultować z lekarzem.',
                  textENG:
                      '1. This tool is not a medical device and does not provide medical diagnoses. Any concerns or results should be discussed with a doctor.',
                ),
                const SizedBox(height: 12),
                AppText.heading2(
                  textPL:
                      '2. Kontynuując, wyrażasz również zgodę na przetwarzanie danych (w tym próbki głosu) lokalnie na tym urządzeniu.',
                  textENG:
                      '2. By proceeding, you also agree that your data (such as voice recordings) will be processed on this device.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: AppText.heading2(
                textPL: 'Anuluj',
                textENG: 'Cancel',
                color: const Color.fromARGB(255, 168, 2, 2),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: AppText.heading2(
                textPL: 'Akceptuję',
                textENG: 'Agree',
                color: const Color.fromARGB(255, 2, 167, 16),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Builds the pre-test checklist card, vowel task callout and start button.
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
        textPL: 'Znajdujesz się w odległości ok. 10 cm od mikrofonu.',
        textENG: 'You are standing approximately 10 cm away from the microphone.',
      ),
      Requirement(
        icon: Icons.bluetooth_disabled_rounded,
        textPL: 'Nie masz połączonych słuchawek bluetooth z telefonem.',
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
                        const SizedBox(height: 24),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: Theme.of(
                              context,
                            ).primaryColor.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: Theme.of(
                                context,
                              ).primaryColor.withValues(alpha: 0.7),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.record_voice_over_rounded,
                                color: Theme.of(context).primaryColor,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: AppText.heading1(
                                  textPL:
                                      'Badanie polega na ciągłym wymawianiu samogłoski /\u2060a\u2060/ przez 5 sekund.',
                                  textENG:
                                      'The test involves continuously pronouncing the vowel /\u2060a\u2060/ for 5 seconds.',
                                ),
                              ),
                            ],
                          ),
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
                          final bool? consent = await _showConsentDialog(context);
                          if (consent == true && context.mounted) {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => CountdownView()),
                            );
                          }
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

/// Represents a single pre-recording requirement with an icon and
/// text.
class Requirement {
  final IconData icon;
  final String textPL;
  final String textENG;

  /// Creates a [Requirement] with [icon], [textPL] and [textENG].
  Requirement({
    required this.icon,
    required this.textPL,
    required this.textENG,
  });
}
