import 'package:flutter/material.dart';
import 'package:phoniatrics_app/utilities/data_handle.dart';
import 'package:phoniatrics_app/utilities/notification_service.dart';
import 'package:phoniatrics_app/utilities/text_style.dart';

class NotificationSettingsTile extends StatefulWidget {
  final bool isPolish;
  const NotificationSettingsTile({super.key, required this.isPolish});

  @override
  State<NotificationSettingsTile> createState() => _NotificationSettingsTileState();
}

class _NotificationSettingsTileState extends State<NotificationSettingsTile> {
  bool _notificationsEnabled = NotificationService().notificationsEnabled;
  int hour = 18, minute = 0;

  void _toggleNotifications(bool value) async {
    setState(() {
      saveData("notificationsEnabled", value);
      NotificationService().notificationsEnabled = value;
      _notificationsEnabled = value;
    });

    if (value) {
      await NotificationService().scheduleDailyNotification(
        hour: hour,
        minute: minute,
        title: widget.isPolish ? "Ćwiczenia głosowe" : "Voice excersises",
        body: widget.isPolish ? "Czas na trening!" : "Time for training!",
        isPolish: widget.isPolish
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(widget.isPolish ? 'Powiadomienia włączone' : 'Notifications turned on')),
        );
      }
    } else {
        await NotificationService().cancelNotification();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(widget.isPolish ? 'Powiadomienia wyłączone' : 'Notifications turned off')),
          );
        }
    }
  }

  @override
  Widget build(BuildContext context) {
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
            backgroundColor: NotificationService().notificationsEnabled ? Colors.grey : Colors.red,
          ),
          onPressed: () async {
            if (!NotificationService().notificationsEnabled){
              TimeOfDay? selectedTime = await showTimePicker(
                context: context,
                initialTime: TimeOfDay(hour: hour, minute: minute),
              );
              if (selectedTime != null){
                setState(() {
                  hour = selectedTime.hour;
                  minute = selectedTime.minute;
                });
              }
            }
          },
          child: Heading2Text(textPL: 'Wybierz godzinę', textENG: 'Pick time', isPolish: widget.isPolish),
        ),
        Heading2Text(textPL: TimeOfDay(hour: hour, minute: minute).format(context), textENG: TimeOfDay(hour: hour, minute: minute).format(context), isPolish: true),
      ],
    );
  }
}
