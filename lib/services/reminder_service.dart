import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class ReminderService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _platform = MethodChannel('suivi_habitudes/timezone');

  static Future<void> initialize() async {
    tz.initializeTimeZones();
    final deviceTimeZone =
        await _platform.invokeMethod<String>('getLocalTimezone');
    if (deviceTimeZone != null && deviceTimeZone.isNotEmpty) {
      tz.setLocalLocation(tz.getLocation(deviceTimeZone));
    }
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  static Future<void> schedule(
      int id, String name, int hour, int minute) async {
    final now = tz.TZDateTime.now(tz.local);
    var next =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    await _plugin.zonedSchedule(
      id,
      'Petit rappel 🌱',
      'C’est le moment : $name',
      next,
      const NotificationDetails(
          android: AndroidNotificationDetails(
              'habit_reminders', 'Rappels d’habitudes',
              channelDescription: 'Rappels quotidiens pour vos habitudes',
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
              playSound: true)),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> snooze(int id, String name) async {
    final next = tz.TZDateTime.now(tz.local).add(const Duration(minutes: 15));
    await _plugin.zonedSchedule(
        id + 1000000000,
        'Rappel reporté 🌱',
        name,
        next,
        const NotificationDetails(
            android: AndroidNotificationDetails(
                'habit_reminders', 'Rappels d’habitudes',
                channelDescription: 'Rappels quotidiens pour vos habitudes')),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
  }

  static Future<void> cancel(int id) => _plugin.cancel(id);
}
