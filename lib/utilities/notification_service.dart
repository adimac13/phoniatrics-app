import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  bool notificationsEnabled = false;
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async{
    // Initialization of the notification service
    tz.initializeTimeZones();
    final timeZoneInfo = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(timeZoneInfo.identifier));

    const AndroidInitializationSettings androidInitializationSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    final DarwinInitializationSettings darwinInitializationSettings = DarwinInitializationSettings();

    final InitializationSettings initializationSettings = InitializationSettings(
      android: androidInitializationSettings,
      iOS: darwinInitializationSettings
    );

    await flutterLocalNotificationsPlugin.initialize(settings: initializationSettings);

    final bool? resultAndroid1 = await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
      ?.requestNotificationsPermission();
    
    final bool? resultAndroid2 = await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
      ?.requestExactAlarmsPermission();
    
    final bool? resultIOS = await flutterLocalNotificationsPlugin
    .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>()
    ?.requestPermissions(
    alert: true,
    badge: true,
    sound: true,
    );

  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    // Calculates the next occurance of the given time
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    return scheduledDate;
  }

  Future<void> scheduleDailyNotification({required int hour, required int minute, required String title, required String body, required bool isPolish}) async{
    final notificationDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminder_channel',
        isPolish? "Trening głosu" : 'Voice training',
        channelDescription: isPolish? 'Powiadomienia o codziennym treningu głosu' : 'Daily voice practive reminder',
      ),
      iOS: DarwinNotificationDetails(),
    );

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: 0,
      title: title,
      body: body,
      scheduledDate: _nextInstanceOfTime(hour, minute), 
      notificationDetails: notificationDetails, 
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time
    );
  }

  Future<void> cancelNotification() async{
    await flutterLocalNotificationsPlugin.cancel(id: 0);
  }

  // bool getNotificationState(){
  //   return notificationsEnabled;
  // }

  // void setNotificationState(bool value){
  //   notificationsEnabled = value;
  // }
}

class NotificationState extends ChangeNotifier {
  bool notificationsEnabled;

  NotificationState({this.notificationsEnabled = false});

  void toggleNotifications() {
    notificationsEnabled = !notificationsEnabled;
    notifyListeners();
  }
}