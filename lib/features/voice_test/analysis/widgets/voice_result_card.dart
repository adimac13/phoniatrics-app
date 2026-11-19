import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class VoiceResultCard extends StatelessWidget {
  final bool isHealthy;
  final double confidence;

  const VoiceResultCard({
    super.key,
    required this.isHealthy,
    required this.confidence,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: isHealthy
            ? const Color.fromARGB(255, 209, 244, 212)
            : const Color.fromARGB(255, 248, 229, 232),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isHealthy
              ? const Color.fromARGB(255, 165, 214, 167)
              : const Color.fromARGB(255, 239, 154, 154),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (isHealthy ? Colors.green : Colors.red).withAlpha(100),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(
            isHealthy
                ? Icons.check_circle_rounded
                : Icons.error_outline_rounded,
            color: isHealthy
                ? const Color.fromARGB(255, 46, 125, 50)
                : const Color.fromARGB(255, 198, 40, 40),
            size: 28,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppText.heading1(
                  textPL: isHealthy
                      ? "Twój głos jest zdrowy"
                      : "Twój głos jest chory",
                  textENG: isHealthy
                      ? "Your voice is healthy"
                      : "Your voice is pathological",
                  color: isHealthy
                      ? const Color.fromARGB(255, 27, 94, 32)
                      : const Color.fromARGB(255, 183, 28, 28),
                ),
                const SizedBox(height: 8),
                AppText.heading2(
                  textPL: "Pewność: ${(confidence * 100).toStringAsFixed(2)}%",
                  textENG:
                      "Confidence: ${(confidence * 100).toStringAsFixed(2)}%",
                  color: isHealthy
                      ? const Color.fromARGB(255, 27, 94, 32)
                      : const Color.fromARGB(255, 183, 28, 28),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
