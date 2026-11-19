import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';
import 'package:table_calendar/table_calendar.dart';

class VoiceHistoryCalendar extends StatelessWidget {
  const VoiceHistoryCalendar({super.key});

  DateTime _normalizeDate(DateTime date) =>
      DateTime.utc(date.year, date.month, date.day);

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    Map<DateTime, int> dayValues = {
      _normalizeDate(today.subtract(const Duration(days: 16))): 50,
      _normalizeDate(today.subtract(const Duration(days: 12))): 70,
      _normalizeDate(today.subtract(const Duration(days: 9))): 20,
      _normalizeDate(today.subtract(const Duration(days: 2))): 100,
      _normalizeDate(today): 30,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText.heading2(textPL: 'Jakość głosu', textENG: 'Voice Quality'),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.9),
            borderRadius: BorderRadius.circular(20),
          ),
          child: TableCalendar(
            locale: SettingsScope.of(context).appLanguage.languageCode,
            firstDay: _normalizeDate(today.subtract(const Duration(days: 365))),
            lastDay: _normalizeDate(today),
            focusedDay: _normalizeDate(today),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),

            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, day, events) {
                final value = dayValues[day];
                if (value == null) return null;
                final Color containterColor;

                if (value <= 25) {
                  containterColor = Colors.redAccent;
                } else if (value <= 50) {
                  containterColor = Colors.orangeAccent;
                } else if (value <= 75) {
                  containterColor = Colors.lightGreen;
                } else {
                  containterColor = Colors.green;
                }

                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: containterColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: AppText.heading3(textPL: '$value', textENG: '$value'),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
