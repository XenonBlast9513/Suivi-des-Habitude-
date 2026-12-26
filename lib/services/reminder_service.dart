import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class ReminderService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _platform = MethodChannel('suivi_habitudes/timezone');
  static bool _ready = false;
  static bool get isReady => _ready;

  static Future<void> initialize() async {
    tz.initializeTimeZones();
    final zone = await _platform.invokeMethod<String>('getLocalTimezone');
    if (zone == null || zone.isEmpty) {
      throw StateError('Fuseau horaire indisponible');
    }
    tz.setLocalLocation(tz.getLocation(zone));
    await _plugin.initialize(const InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
    ));
    _ready = true;
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Stable IDs survive process restarts. Slots 1–7 are weekdays, slot 0 is snooze.
  static int notificationId(String habitId, int slot) {
    var hash = 2166136261;
    for (final unit in habitId.codeUnits) {
      hash = ((hash ^ unit) * 16777619) & 0x0FFFFFFF;
    }
    return hash * 8 + slot;
  }

  static tz.TZDateTime nextOccurrence(
      tz.TZDateTime now, int weekday, int hour, int minute) {
    final delta = (weekday - now.weekday + 7) % 7;
    var next = tz.TZDateTime(
        tz.local, now.year, now.month, now.day + delta, hour, minute);
    if (!next.isAfter(now)) {
      next = tz.TZDateTime(
          tz.local, now.year, now.month, now.day + delta + 7, hour, minute);
    }
    return next;
  }

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'habit_reminders',
      'Rappels d’habitudes',
      channelDescription: 'Rappels des habitudes aux jours choisis',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
      playSound: true,
    ),
  );

  static Future<void> schedule(
      String id, String name, int hour, int minute, Set<int> weekdays) async {
    if (!_ready) throw StateError('Notifications non initialisées');
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (await android?.areNotificationsEnabled() == false) {
      throw StateError('Autorisation de notification refusée');
    }
    await cancel(id);
    try {
      final now = tz.TZDateTime.now(tz.local);
      for (final day in weekdays) {
        await _plugin.zonedSchedule(
          notificationId(id, day),
          'Petit rappel 🌱',
          'C’est le moment : $name',
          nextOccurrence(now, day, hour, minute),
          _details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
        );
      }
    } catch (_) {
      await cancel(id);
      rethrow;
    }
  }

  static Future<void> snooze(String id, String name) async {
    if (!_ready) throw StateError('Notifications non initialisées');
    await _plugin.zonedSchedule(
        notificationId(id, 0),
        'Rappel reporté 🌱',
        name,
        tz.TZDateTime.now(tz.local).add(const Duration(minutes: 15)),
        _details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle);
  }

  static Future<void> cancel(String id) async {
    if (!_ready) throw StateError('Notifications non initialisées');
    for (var slot = 0; slot <= 7; slot++) {
      await _plugin.cancel(notificationId(id, slot));
    }
  }

  static Future<void> migrateLegacy() async {
    if (!_ready) throw StateError('Notifications non initialisées');
    await _plugin.cancelAll();
  }
}
