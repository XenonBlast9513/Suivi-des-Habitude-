import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../services/reminder_service.dart';

class HabitsViewModel extends ChangeNotifier {
  HabitsViewModel(this._preferences) : _habits = [] {
    try {
      _habits.addAll(Habit.decodeAll(_preferences.getString(_storageKey)));
    } on FormatException {
      storageError =
          'Les données locales sont invalides. Restaure une sauvegarde pour continuer.';
    }
  }

  static const _storageKey = 'habits';
  static const _migrationKey = 'weekly_reminders_v1';
  final SharedPreferences _preferences;
  final List<Habit> _habits;
  String? reminderError;
  String? storageError;

  List<Habit> get habits => List.unmodifiable(_habits);

  Future<void> rescheduleReminders() async {
    reminderError = null;
    try {
      if (!ReminderService.isReady) await ReminderService.initialize();
      if (!(_preferences.getBool(_migrationKey) ?? false)) {
        await ReminderService.migrateLegacy();
        await _preferences.setBool(_migrationKey, true);
      }
    } catch (_) {
      reminderError =
          'Les rappels sont indisponibles. Vérifie les autorisations de notification.';
      notifyListeners();
      return;
    }
    for (final habit in _habits) {
      await _schedule(habit, clearError: false);
    }
    notifyListeners();
  }

  Future<void> _schedule(Habit habit, {bool clearError = true}) async {
    if (clearError) reminderError = null;
    try {
      if (habit.paused ||
          habit.reminderHour == null ||
          habit.reminderMinute == null) {
        await ReminderService.cancel(habit.id);
      } else {
        await ReminderService.schedule(habit.id, habit.name,
            habit.reminderHour!, habit.reminderMinute!, habit.activeWeekdays);
      }
    } catch (_) {
      reminderError =
          'Rappel non programmé pour « ${habit.name} ». Vérifie les notifications dans les réglages.';
    }
    notifyListeners();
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

  Future<bool> addHabitDetails({
    required String name,
    required String category,
    required int colorValue,
    required int weeklyGoal,
    required int reminderHour,
    required int reminderMinute,
    required Set<int> activeWeekdays,
  }) async {
    if (!_valid(name, category, weeklyGoal, reminderHour, reminderMinute,
        activeWeekdays)) return false;
    final habit = Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name.trim(),
        category: category,
        colorValue: colorValue,
        weeklyGoal: weeklyGoal,
        reminderHour: reminderHour,
        reminderMinute: reminderMinute,
        activeWeekdays: activeWeekdays);
    _habits.add(habit);
    await _save();
    notifyListeners();
    await _schedule(habit);
    return true;
  }

  bool _valid(String name, String category, int goal, int hour, int minute,
          Set<int> days) =>
      name.trim().isNotEmpty &&
      name.trim().length <= 200 &&
      {'Santé', 'Études', 'Sport', 'Personnel'}.contains(category) &&
      goal >= 1 &&
      goal <= 7 &&
      hour >= 0 &&
      hour <= 23 &&
      minute >= 0 &&
      minute <= 59 &&
      days.isNotEmpty &&
      days.every((day) => day >= 1 && day <= 7);

  Future<void> updateHabit(
    Habit habit, {
    required String name,
    required String category,
    required int colorValue,
    required int weeklyGoal,
    required int reminderHour,
    required int reminderMinute,
    required Set<int> activeWeekdays,
    bool? paused,
  }) async {
    if (!_valid(name, category, weeklyGoal, reminderHour, reminderMinute,
        activeWeekdays)) return;
    habit.name = name.trim();
    habit.category = category;
    habit.colorValue = colorValue;
    habit.weeklyGoal = weeklyGoal;
    habit.reminderHour = reminderHour;
    habit.reminderMinute = reminderMinute;
    habit.activeWeekdays = Set.of(activeWeekdays);
    habit.paused = paused ?? habit.paused;
    await _save();
    notifyListeners();
    await _schedule(habit);
  }

  Future<void> toggleToday(Habit habit) async {
    final now = DateTime.now();
    final today = Habit.dateKey(now);
    if (!habit.completedDates.remove(today)) {
      if (!habit.isScheduledOn(now)) return;
      habit.completedDates.add(today);
    }
    await _save();
    notifyListeners();
  }

  Future<void> setPaused(Habit habit, bool paused) async {
    habit.paused = paused;
    await _save();
    notifyListeners();
    await _schedule(habit);
  }

  Future<void> markRestToday(Habit habit) async {
    final key = Habit.dateKey(DateTime.now());
    if (!habit.restDates.remove(key)) {
      habit.completedDates.remove(key);
      habit.restDates.add(key);
    }
    await _save();
    notifyListeners();
  }

  Future<String> exportBackup() async => Habit.encodeAll(_habits);

  Future<bool> importBackup(String json) async {
    final List<Habit> restored;
    try {
      if (json.trim().isEmpty) return false;
      restored = Habit.decodeAll(json);
    } on FormatException {
      return false;
    }
    // Validate and persist the complete replacement before changing live data.
    try {
      if (!await _preferences.setString(_storageKey, Habit.encodeAll(restored)))
        return false;
    } catch (_) {
      return false;
    }
    final previous = List<Habit>.of(_habits);
    _habits
      ..clear()
      ..addAll(restored);
    storageError = null;
    reminderError = null;
    notifyListeners();
    for (final habit in previous) {
      try {
        await ReminderService.cancel(habit.id);
      } catch (_) {
        reminderError = 'Impossible de supprimer certains anciens rappels.';
      }
    }
    for (final habit in restored) {
      await _schedule(habit, clearError: false);
    }
    notifyListeners();
    return true;
  }

  Future<void> removeHabit(Habit habit) async {
    _habits.removeWhere((item) => item.id == habit.id);
    await _save();
    notifyListeners();
    try {
      await ReminderService.cancel(habit.id);
    } catch (_) {
      reminderError = 'Impossible de supprimer le rappel de « ${habit.name} ».';
      notifyListeners();
    }
  }

  Future<void> _save() async {
    if (storageError != null) {
      throw StateError('Restaure une sauvegarde avant de modifier les données');
    }
    if (!await _preferences.setString(_storageKey, Habit.encodeAll(_habits))) {
      throw StateError('Enregistrement impossible');
    }
  }
}
