/// Bar chart widget summarizing completed voice exercises over the last seven days.
library;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:phoniatrics_app/features/exercises/progress/exercise_progress.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

/// Displays a weekly bar chart of completed exercises from [exerciseProgress].
class WeeklyExerciseChart extends StatelessWidget {
  final ExerciseProgress exerciseProgress;

  /// Creates a [WeeklyExerciseChart] for the given [exerciseProgress].
  const WeeklyExerciseChart({super.key, required this.exerciseProgress});
  static const daysPL = ['Pn', 'Wt', 'Śr', 'Czw', 'Pt', 'Sob', 'Nd'];
  static const daysEN = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  /// Builds the animated bar chart of daily completed exercises for the past week.
  @override
  Widget build(BuildContext context) {
    final isPolish = SettingsScope.of(context).appLanguage.languageCode == 'pl';
    final days = isPolish ? daysPL : daysEN;
    final currentValues = exerciseProgress.getWeekSummary();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.heading2(
          textPL: 'Ilość zrealizowanych ćwiczeń w ostatnim tygodniu',
          textENG: 'Number of exercises completed last week',
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: SizedBox(
            height: 200,
            child: BarChart(
              duration: const Duration(milliseconds: 1500),
              curve: Curves.easeOutCubic,
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: exerciseProgress.getNumberOfExcercises().toDouble(),
                barTouchData: BarTouchData(enabled: true),
                borderData: FlBorderData(show: false),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 4,
                  getDrawingHorizontalLine: (value) =>
                      FlLine(color: Colors.grey.withValues(alpha: 0.15)),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 4,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() % 4 == 0) {
                          return AppText.heading2(
                            textPL: value.toInt().toString(),
                            textENG: value.toInt().toString(),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        return AppText.heading2(
                          textPL: days[i],
                          textENG: days[i],
                        );
                      },
                    ),
                  ),
                ),
                barGroups: List.generate(
                  currentValues.length,
                  (int index) => BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: currentValues[index].toDouble(),
                        color: const Color(0xFFDF6C7F),
                        width: 14,
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: exerciseProgress
                              .getNumberOfExcercises()
                              .toDouble(),
                          color: Colors.grey.withValues(alpha: 0.08),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
