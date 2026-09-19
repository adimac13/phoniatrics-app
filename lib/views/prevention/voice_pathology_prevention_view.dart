import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phoniatrics_app/constants.dart';
import 'package:phoniatrics_app/utilities/app_bar_phoniatrics.dart';
import 'package:phoniatrics_app/utilities/language_state.dart';
import 'package:phoniatrics_app/utilities/notification_service.dart';
import 'package:phoniatrics_app/utilities/progres_state.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';
import 'package:phoniatrics_app/views/prevention/prevention_widgets.dart';
import 'package:table_calendar/table_calendar.dart';

class PreventionView extends StatefulWidget {
  final LanguageState languageState;
  final ProgresState progresState;
  const PreventionView({super.key, required this.languageState, required this.progresState});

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
      _targetValues = widget.progresState.getWeekSummary();
      if (mounted) {
        // to see if the widget is still in the widget  tree
        setState(() {
          _currentValues = _targetValues;
        });
      }
    });
  }

  DateTime _normalizeDate(DateTime date) => DateTime.utc(date.year, date.month, date.day);
      

  @override
  Widget build(BuildContext context) {
    final isPolish = widget.languageState.locale.languageCode == 'pl';
    final days = isPolish ? daysPL : daysEN;

    // TODO For now it is hardcoded here. Later it will be loaded from Voice Test module
    late final Map<DateTime, int> dayValues;
    final today = DateTime.now();
      dayValues = {
      _normalizeDate(today.subtract(const Duration(days: 16))): 50,
      _normalizeDate(today.subtract(const Duration(days: 12))): 70,
      _normalizeDate(today.subtract(const Duration(days: 9))): 20,
      _normalizeDate(today.subtract(const Duration(days: 2))): 100,
      _normalizeDate(today): 30,  
    };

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
                TitleText(textPL: "Powiadomienia", textENG: "Notifications", isPolish: isPolish),
                NotificationSettingsTile(isPolish: isPolish),
                const SizedBox(height: 16),
                Text(
                  isPolish ? 'Podsumowanie' : 'Summary',
                  style: GoogleFonts.poppins(                  
                    fontWeight: FontWeight.w600,
                    fontSize: 20
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  isPolish ? 'Ilość zrealizowanych ćwiczeń w ostatnim tygodniu' : 'Number of exercises completed last week',
                  style: GoogleFonts.poppins(                  
                    fontWeight: FontWeight.w300,
                    fontSize: 14
                  ),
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
                const SizedBox(height: 16),
                Text(               
                  isPolish ? 'Jakość głosu' : 'Voice Quality',
                  style: GoogleFonts.poppins(                  
                    fontWeight: FontWeight.w300,
                    fontSize: 14)
                  ),
                const SizedBox(height: 10),
                Container(padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: TableCalendar(
                    locale: widget.languageState.locale.languageCode,
                    firstDay: _normalizeDate(today.subtract(const Duration(days: 365))),
                    lastDay: _normalizeDate(today),
                    focusedDay: _normalizeDate(today),
                    headerStyle: const HeaderStyle(
                      formatButtonVisible: false,
                      titleCentered: true
                    ),
                    
                    calendarBuilders: CalendarBuilders(
                    markerBuilder: (context, day, events) {
                      final value = dayValues[day];
                      if (value == null) return null;
                      final Color containterColor;
                      
                      if (value <= 25) containterColor = Colors.redAccent;
                      else if (value <= 50) containterColor = Colors.orangeAccent;
                      else if (value <= 75) containterColor = Colors.lightGreen;
                      else containterColor = Colors.green;

                      return Container(
                          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                          decoration: BoxDecoration(
                            color: containterColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '$value',
                            style: GoogleFonts.poppins(     
                              color: Colors.white,             
                              fontWeight: FontWeight.w500,
                              fontSize: 11)
                          ),
                        );
                      },
                    ),  
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
