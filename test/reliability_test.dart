import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:suivi_habitudes/models/habit.dart';
import 'package:suivi_habitudes/services/reminder_service.dart';
import 'package:suivi_habitudes/viewmodels/habits_view_model.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

void main() {
  test('les jours non prévus ne cassent pas la série', () {
    final habit = Habit(
        id: 'a',
        name: 'Lire',
        activeWeekdays: {1, 3, 5},
        completedDates: {'2026-12-21', '2026-12-23', '2026-12-25'});
    expect(habit.currentStreakAt(DateTime(2026, 12, 26)), 3);
    expect(habit.bestStreak, 3);
    expect(habit.completionsThisWeek(DateTime(2026, 12, 26)), 3);
    expect(habit.scheduledThisWeek(DateTime(2026, 12, 26)), 3);
  });

  test('un jour prévu manqué coupe la série et un repos la préserve', () {
    final habit = Habit(
        id: 'b',
        name: 'Sport',
        activeWeekdays: {1, 3, 5},
        completedDates: {'2026-12-21', '2026-12-25'});
    expect(habit.bestStreak, 1);
    habit.restDates.add('2026-12-23');
    expect(habit.bestStreak, 2);
    expect(habit.currentStreakAt(DateTime(2026, 12, 26)), 2);
    habit.paused = true;
    expect(habit.scheduledThisWeek(DateTime(2026, 12, 26)), 0);
    expect(habit.completionsThisWeek(DateTime(2026, 12, 26)), 0);
  });

  test('les rappels choisissent la prochaine occurrence et des IDs stables',
      () {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Paris'));
    final now = tz.TZDateTime(tz.local, 2026, 12, 21, 9);
    expect(ReminderService.nextOccurrence(now, 1, 8, 0).day, 28);
    expect(ReminderService.nextOccurrence(now, 3, 8, 0).day, 23);
    expect(ReminderService.notificationId('abc', 1),
        ReminderService.notificationId('abc', 1));
    expect(ReminderService.notificationId('abc', 1),
        isNot(ReminderService.notificationId('abc', 3)));
  });

  test('une restauration invalide conserve les données existantes', () async {
    SharedPreferences.setMockInitialValues({});
    final model = HabitsViewModel(await SharedPreferences.getInstance());
    await model.addHabit('Lire');
    final original = await model.exportBackup();
    for (final invalid in [
      '',
      '{}',
      '[null]',
      '[{"id":"a","name":""}]',
      '[{"id":"a","name":"Lire","activeWeekdays":[8]}]',
      '[{"id":"a","name":"Lire","completedDates":["2026-02-30"]}]',
      '[{"id":"a","name":"Lire"},{"id":"a","name":"Autre"}]',
      '[{"id":"a","name":"Lire","reminderHour":25,"reminderMinute":0}]',
    ]) {
      expect(await model.importBackup(invalid), isFalse);
      expect(await model.exportBackup(), original);
    }
    expect(await model.importBackup(original), isTrue);
    expect(model.habits.single.name, 'Lire');
  });
}
