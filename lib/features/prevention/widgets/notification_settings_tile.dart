import 'package:flutter/material.dart';
import 'package:phoniatrics_app/app/settings/settings_scope.dart';
import 'package:phoniatrics_app/shared/widgets/app_text.dart';

class NotificationSettingsTile extends StatefulWidget {
  final bool isPolish;
  const NotificationSettingsTile({super.key, required this.isPolish});

  @override
  State<NotificationSettingsTile> createState() =>
      _NotificationSettingsTileState();
}

class _NotificationSettingsTileState extends State<NotificationSettingsTile> {
  late bool _notificationsEnabled;
  late int _hour, _minute;

  void _toggleNotifications(bool value) async {
    setState(() {
      SettingsScope.of(context).setNotifications(
        value,
        _hour,
        _minute,
        widget.isPolish ? "Ćwiczenia głosowe" : "Voice excersises",
        widget.isPolish ? "Czas na trening!" : "Time for training!",
      );
    });

    if (value) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText.heading1(
              textPL: 'Powiadomienia włączone',
              textENG: 'Notifications turned on',
              color: Colors.white,
            ),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: AppText.heading1(
              textPL: 'Powiadomienia wyłączone',
              textENG: 'Notifications turned off',
              color: Colors.white,
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    _notificationsEnabled = SettingsScope.of(context).notificationsEnabled;
    _hour = SettingsScope.of(context).notificationsHour;
    _minute = SettingsScope.of(context).notificationsMinute;

    return Column(
      children: [
        SwitchListTile(
          title: AppText.heading2(
            textPL: "Otrzymuj codziennie powiadomienie o treningu głosowym o wybranej godzinie",
            textENG: "Receive a daily voice training reminder at a time of your choice",
            textAlign: TextAlign.start,
          ),
          value: _notificationsEnabled,
          onChanged: _toggleNotifications,
          minLeadingWidth: 120,
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _notificationsEnabled ? Colors.grey : Colors.red,
          ),
          onPressed: () async {
            if (!_notificationsEnabled) {
              TimeOfDay? selectedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(hour: _hour, minute: _minute),
              );
              if (selectedTime != null) {
                setState(() {
                  _hour = selectedTime.hour;
                  _minute = selectedTime.minute;
                  SettingsScope.of(context).setNotifications(
                    _notificationsEnabled,
                    _hour,
                    _minute,
                    widget.isPolish ? "Ćwiczenia głosowe" : "Voice excersises",
                    widget.isPolish ? "Czas na trening!" : "Time for training!",
                  );
                });
              }
            }
          },
          child: AppText.heading2(
            textPL: 'Wybierz godzinę',
            textENG: 'Pick time',
          ),
        ),
        AppText.heading2(
          textPL: TimeOfDay(hour: _hour, minute: _minute).format(context),
          textENG: TimeOfDay(hour: _hour, minute: _minute).format(context),
        ),
      ],
    );
  }
}
