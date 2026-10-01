import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/settings/settings_scope.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class NotificationSettingsTile extends StatefulWidget {
  final bool isPolish;
  const NotificationSettingsTile({super.key, required this.isPolish});

  @override
  State<NotificationSettingsTile> createState() => _NotificationSettingsTileState();
}

class _NotificationSettingsTileState extends State<NotificationSettingsTile> {
  late bool _notificationsEnabled;
  late int _hour, _minute;

  void _toggleNotifications(bool value) async {
    setState(() {
      // saveData("notificationsEnabled", value);
      SettingsScope.of(context).setNotifications(value, _hour, _minute, widget.isPolish ? "Ćwiczenia głosowe" : "Voice excersises", widget.isPolish ? "Czas na trening!" : "Time for training!");
      _notificationsEnabled = value;
    });

    if (value) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.isPolish ? 'Powiadomienia włączone' : 'Notifications turned on')),
        );
      }
    } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(widget.isPolish ? 'Powiadomienia wyłączone' : 'Notifications turned off')),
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
          subtitle: Heading2Text(
            textPL: "Otrzymuj codziennie powiadomienie o treningu głosowym o wybranej godzinie",
            textENG: "Receive a daily voice training reminder at a time of your choice",
            isPolish: widget.isPolish,
          ),
          value: _notificationsEnabled,
          onChanged: _toggleNotifications,
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: _notificationsEnabled ? Colors.grey : Colors.red,
          ),
          onPressed: () async {
            if (!_notificationsEnabled){
              TimeOfDay? selectedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(hour: _hour, minute: _minute),
              );
              if (selectedTime != null){
                setState(() {
                  _hour = selectedTime.hour;
                  _minute = selectedTime.minute;
                  SettingsScope.of(context).setNotifications(_notificationsEnabled, _hour, _minute, widget.isPolish ? "Ćwiczenia głosowe" : "Voice excersises", widget.isPolish ? "Czas na trening!" : "Time for training!");
                });
              }
            }
          },
          child: Heading2Text(textPL: 'Wybierz godzinę', textENG: 'Pick time', isPolish: widget.isPolish),
        ),
        Heading2Text(textPL: TimeOfDay(hour: _hour, minute: _minute).format(context), textENG: TimeOfDay(hour: _hour, minute: _minute).format(context), isPolish: widget.isPolish),
      ],
    );
  }
}
