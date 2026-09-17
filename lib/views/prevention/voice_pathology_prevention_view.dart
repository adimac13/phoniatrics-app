import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/constants.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/language_setting.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';

class PreventionView extends StatefulWidget {
  final LanguageState? languageState;
  final ProgresState? progresState;
  const PreventionView({super.key, this.languageState, this.progresState});

  @override
  State<PreventionView> createState() => _PreventionViewState();
}

class _PreventionViewState extends State<PreventionView> {
  List<int> _targetValues = List.filled(7, 0);
  List<int> _currentValues = List.filled(7, 0);

  @override
  void initState() {
    super.initState();

    // addPostFrameCallback -> one-time callback to execute immediately after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _targetValues = widget.progresState!.getWeekSummary();
      if (mounted) {
        // to see if the widget is still in the widget  tree
        setState(() {
          _currentValues = _targetValues;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState?.locale.languageCode == 'pl';
    final days = isPolish ? daysPL : daysEN;

    return Scaffold(
      appBar: AppBarPhoniatrics(
        titlePL: "Profilaktyka",
        titleENG: "Prevention",
        languageState: widget.languageState,
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF7FAFF), Color.fromARGB(255, 223, 108, 127)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  isPolish ? 'Podsumowanie tygodnia' : 'Week summary',
                  style: GoogleFonts.poppins(                  
                    fontWeight: FontWeight.w600,
                    fontSize: 20
                  ),
                ),
                const SizedBox(height: 16),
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
                        maxY: 16,
                        barTouchData: BarTouchData(enabled: true),
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 4,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: Colors.grey.withValues(alpha: 0.15),
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 4,
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                final i = value.toInt();
                                return Text(
                                  days[i],
                                  style: GoogleFonts.poppins(fontSize: 12),
                                );
                              },
                            ),
                          ),
                        ),
                        barGroups: List.generate(
                          _currentValues.length,
                          (int index) => BarChartGroupData(
                            x: index,
                            barRods: [
                              BarChartRodData(
                                toY: _currentValues[index].toDouble(),
                                color: const Color(0xFFDF6C7F),
                                width: 14,
                                backDrawRodData: BackgroundBarChartRodData(
                                  show: true,
                                  toY: 16,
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
            ),
          ),
        ),
      ),
    );
  }
}
