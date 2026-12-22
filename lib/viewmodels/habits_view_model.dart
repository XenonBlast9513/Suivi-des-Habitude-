import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../services/reminder_service.dart';

class HabitsViewModel extends ChangeNotifier {
  HabitsViewModel(this._preferences)
      : _habits = Habit.decodeAll(_preferences.getString(_storageKey));

  static const _storageKey = 'habits';
  final SharedPreferences _preferences;
  final List<Habit> _habits;

  List<Habit> get habits => List.unmodifiable(_habits);

  Future<void> rescheduleReminders() async {
    for (final habit in _habits) {
      if (habit.paused ||
          habit.reminderHour == null ||
          habit.reminderMinute == null) continue;
      try {
        await ReminderService.schedule(habit.id.hashCode, habit.name,
            habit.reminderHour!, habit.reminderMinute!);
      } catch (_) {}
    }
  }

  Future<bool> addHabit(String name) async {
    final cleaned = name.trim();
    if (cleaned.isEmpty) return false;
    _habits.add(Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(), name: cleaned));
    await _save();
    notifyListeners();
    return true;
  }

  Future<bool> addHabitDetails(
      {required String name,
      required String category,
      required int colorValue,
      required int weeklyGoal,
      required int reminderHour,
      required int reminderMinute,
      required Set<int> activeWeekdays}) async {
    if (name.trim().isEmpty ||
        weeklyGoal < 1 ||
        weeklyGoal > 7 ||
        activeWeekdays.isEmpty ||
        reminderHour < 0 ||
        reminderHour > 23 ||
        reminderMinute < 0 ||
        reminderMinute > 59 ||
        activeWeekdays.any((day) => day < 1 || day > 7)) {
      return false;
    }
    _habits.add(Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.trim(),
        category: category,
        colorValue: colorValue,
        weeklyGoal: weeklyGoal,
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
        activeWeekdays: activeWeekdays));
    final created = _habits.last;
    await _save();
    notifyListeners();
    // A notification plugin/platform error must never undo the habit or crash
    // the screen after the save has succeeded.
    try {
      await ReminderService.schedule(
          created.id.hashCode, created.name, reminderHour, reminderMinute);
    } catch (_) {}
    return true;
  }

  Future<void> updateHabit(Habit habit,
      {required String name,
      required String category,
      required int colorValue,
      required int weeklyGoal,
      required int reminderHour,
      required int reminderMinute,
      required Set<int> activeWeekdays,
      bool? paused}) async {
    if (name.trim().isEmpty || activeWeekdays.isEmpty) return;
    habit.name = name.trim();
    habit.category = category;
    habit.colorValue = colorValue;
    habit.weeklyGoal = weeklyGoal;
    habit.reminderHour = reminderHour;
    habit.reminderMinute = reminderMinute;
    habit.activeWeekdays = activeWeekdays;
    habit.paused = paused ?? habit.paused;
    await _save();
    notifyListeners();
    try {
      await ReminderService.cancel(habit.id.hashCode);
      if (!habit.paused) {
        await ReminderService.schedule(
            habit.id.hashCode, habit.name, reminderHour, reminderMinute);
      }
    } catch (_) {}
  }

  Future<void> toggleToday(Habit habit) async {
    final today = Habit.dateKey(DateTime.now());
    if (!habit.completedDates.add(today)) habit.completedDates.remove(today);
    await _save();
    notifyListeners();
  }

  Future<void> setPaused(Habit habit, bool paused) async {
    habit.paused = paused;
    await _save();
    notifyListeners();
    try {
      if (paused) {
        await ReminderService.cancel(habit.id.hashCode);
      } else if (habit.reminderHour != null && habit.reminderMinute != null) {
        await ReminderService.schedule(habit.id.hashCode, habit.name,
            habit.reminderHour!, habit.reminderMinute!);
      }
    } catch (_) {}
  }

  Future<void> markRestToday(Habit habit) async {
    final key = Habit.dateKey(DateTime.now());
    if (!habit.restDates.add(key)) habit.restDates.remove(key);
    await _save();
    notifyListeners();
  }

  Future<String> exportBackup() async => Habit.encodeAll(_habits);

  Future<bool> importBackup(String json) async {
    try {
      final restored = Habit.decodeAll(json);
      _habits
        ..clear()
        ..addAll(restored);
      await _save();
      notifyListeners();
      return true;
    } on FormatException {
      return false;
    } on TypeError {
      return false;
    }
  }

  Future<void> removeHabit(Habit habit) async {
    _habits.removeWhere((item) => item.id == habit.id);
    await _save();
    notifyListeners();
    try {
      await ReminderService.cancel(habit.id.hashCode);
    } catch (_) {}
  }

  Future<void> _save() =>
      _preferences.setString(_storageKey, Habit.encodeAll(_habits));
}
