import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class VoiceResultCard extends StatelessWidget {
  final bool? isHealthy;
  final double? confidence;

  const VoiceResultCard({
    super.key,
    required this.isHealthy,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    final bgColor = isHealthy == null
        ? Colors.grey.shade200
        : isHealthy!
            ? const Color.fromARGB(255, 209, 244, 212)
            : const Color.fromARGB(255, 248, 229, 232);
    final borderColor = isHealthy == null
        ? Colors.grey.shade400
        : isHealthy!
            ? const Color.fromARGB(255, 165, 214, 167)
            : const Color.fromARGB(255, 239, 154, 154);
    final shadowColor = isHealthy == null
        ? Colors.grey
        : (isHealthy! ? Colors.green : Colors.red);
    final accentColor = isHealthy == null
        ? Colors.grey.shade700
        : isHealthy!
            ? const Color.fromARGB(255, 46, 125, 50)
            : const Color.fromARGB(255, 198, 40, 40);
    final textColor = isHealthy == null
        ? Colors.grey.shade800
        : isHealthy!
            ? const Color.fromARGB(255, 27, 94, 32)
            : const Color.fromARGB(255, 183, 28, 28);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withAlpha(100),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isHealthy == null
                ? Icons.help_outline_rounded
                : isHealthy!
                    ? Icons.check_circle_rounded
                    : Icons.error_outline_rounded,
            color: accentColor,
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.heading1(
                  textPL: isHealthy == null
                      ? "Wynik niejednoznaczny."
                      : isHealthy!
                          ? "Brak wykrytych odchyleń."
                          : "Wykryto możliwe nieprawidłowości.",
                  textENG: isHealthy == null
                      ? "Inconclusive result."
                      : isHealthy!
                          ? "No deviations detected."
                          : "Possible irregularities detected.",
                  color: textColor,
                ),
                if (isHealthy == null) ...[
                  const SizedBox(height: 8),
                  AppText.heading2(
                    textPL: "Zaleca się powtórzenie nagrania.",
                    textENG: "It is recommended to repeat the recording.",
                    color: textColor,
                  ),
                ],
                if (confidence != null) ...[
                  const SizedBox(height: 8),
                  AppText.heading2(
                    textPL:
                        "Pewność: ${(confidence! * 100).toStringAsFixed(2)}%",
                    textENG:
                        "Confidence: ${(confidence! * 100).toStringAsFixed(2)}%",
                    color: textColor,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
