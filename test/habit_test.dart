import 'package:flutter_test/flutter_test.dart';
import 'package:suivi_habitudes/models/habit.dart';

void main() {
  group('Série de jours consécutifs', () {
    test('retourne zéro si aucun jour n’est coché', () {
      final habit = Habit(id: '1', name: 'Lire');
      expect(habit.currentStreak, 0);
    });

    test('compte aujourd’hui et les jours consécutifs précédents', () {
      final today = DateTime.now();
      final habit = Habit(id: '1', name: 'Lire', completedDates: {
        for (var i = 0; i < 3; i++)
          Habit.dateKey(today.subtract(Duration(days: i))),
      });
      expect(habit.currentStreak, 3);
    });

    test('garde la série d’hier quand aujourd’hui n’est pas encore coché', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      final habit = Habit(id: '1', name: 'Lire', completedDates: {
        Habit.dateKey(yesterday),
        Habit.dateKey(yesterday.subtract(const Duration(days: 1))),
      });
      expect(habit.currentStreak, 2);
    });

    test('respecte les jours choisis et exclut un jour de repos', () {
      final monday = DateTime(2026, 12, 21);
      final habit = Habit(id: '2', name: 'Sport', activeWeekdays: {
        1,
        3,
        5
      }, completedDates: {
        Habit.dateKey(monday),
        Habit.dateKey(monday.add(const Duration(days: 2)))
      }, restDates: {
        Habit.dateKey(monday.add(const Duration(days: 1)))
      });
      expect(habit.isScheduledOn(monday), isTrue);
      expect(habit.isScheduledOn(monday.add(const Duration(days: 1))), isFalse);
      expect(habit.scheduledThisWeek(monday), 3);
    });

    test('sérialise les jours actifs, les pauses et les repos', () {
      final habit = Habit(
          id: '3',
          name: 'Lecture',
          activeWeekdays: {1, 4},
          paused: true,
          restDates: {Habit.dateKey(DateTime(2026, 12, 22))});
      final restored = Habit.decodeAll(Habit.encodeAll([habit])).single;
      expect(restored.activeWeekdays, {1, 4});
      expect(restored.paused, isTrue);
      expect(restored.restDates, habit.restDates);
    });
  });
}
