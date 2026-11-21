import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class VoiceAssessmentChart extends StatelessWidget {
  final double subjectiveScore;

  const VoiceAssessmentChart({super.key, required this.subjectiveScore});

  @override
  Widget build(BuildContext context) {
    final score = subjectiveScore.clamp(0, 100).toDouble();
    final color = score < 40
        ? const Color.fromARGB(255, 254, 115, 105)
        : score < 70
        ? const Color.fromARGB(255, 248, 188, 98)
        : const Color.fromARGB(255, 100, 187, 103);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade300),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(30),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText.heading1(textPL: "Ocena głosu", textENG: "Voice assessment"),
          const SizedBox(height: 16),

          Center(
            child: SizedBox(
              width: 260,
              height: 110,
              child: Stack(
                alignment: Alignment.bottomCenter,
                children: [
                  Align(
                    alignment: Alignment.topCenter,
                    heightFactor: 0.5,
                    child: SizedBox(
                      width: 260,
                      height: 200,
                      child: PieChart(
                        PieChartData(
                          startDegreeOffset: 180,
                          centerSpaceRadius: 70,
                          sections: [
                            PieChartSectionData(
                              value: score,
                              color: color,
                              radius: 26,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: 100 - score,
                              color: Colors.grey.shade300,
                              radius: 26,
                              showTitle: false,
                            ),
                            PieChartSectionData(
                              value: 100,
                              color: Colors.transparent,
                              radius: 26,
                              showTitle: false,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  AppText.main(
                    textPL: score.toStringAsFixed(0),
                    textENG: score.toStringAsFixed(0),
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText.heading1(
                textPL: "Chory",
                textENG: "Pathological",
                color: Colors.red,
              ),
              AppText.heading1(
                textPL: "Zdrowy",
                textENG: "Healthy",
                color: Colors.green,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
