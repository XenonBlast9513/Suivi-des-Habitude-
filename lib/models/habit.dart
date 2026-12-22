import 'dart:convert';

class Habit {
  Habit({
    required this.id,
    required this.name,
    this.category = 'Personnel',
    this.colorValue = 0xFF176B5B,
    this.weeklyGoal = 7,
    this.reminderHour,
    this.reminderMinute,
    this.paused = false,
    Set<int>? activeWeekdays,
    Set<String>? restDates,
    Set<String>? completedDates,
  })  : activeWeekdays =
            Set<int>.from(activeWeekdays ?? <int>{1, 2, 3, 4, 5, 6, 7}),
        restDates = Set<String>.from(restDates ?? <String>{}),
        completedDates = Set<String>.from(completedDates ?? <String>{});

  final String id;
  String name;
  String category;
  int colorValue;
  int weeklyGoal;
  int? reminderHour;
  int? reminderMinute;
  bool paused;
  Set<int> activeWeekdays;
  final Set<String> restDates;
  final Set<String> completedDates;

  static String dateKey(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  bool isRestOn(DateTime date) => restDates.contains(dateKey(date));

  bool isScheduledOn(DateTime date) =>
      !paused && activeWeekdays.contains(date.weekday) && !isRestOn(date);

  int get currentStreak {
    var day = DateTime.now();
    var count = 0;
    var firstDay = true;
    while (count < 366) {
      if (isRestOn(day) || !activeWeekdays.contains(day.weekday)) {
        day = day.subtract(const Duration(days: 1));
        continue;
      }
      if (isCompletedOn(day)) {
        count++;
      } else if (!firstDay) {
        break;
      }
      firstDay = false;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get bestStreak {
    final days = completedDates.toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final key in days) {
      final parts = key.split('-').map(int.parse).toList();
      final date = DateTime(parts[0], parts[1], parts[2]);
      run = previous != null && date.difference(previous).inDays == 1
          ? run + 1
          : 1;
      if (run > best) best = run;
      previous = date;
    }
    return best;
  }

  int completionsThisWeek([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (i) => start.add(Duration(days: i)))
        .where(isCompletedOn)
        .length;
  }

  int scheduledThisWeek([DateTime? reference]) {
    final now = reference ?? DateTime.now();
    final start = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: now.weekday - 1));
    return List.generate(7, (i) => start.add(Duration(days: i)))
        .where(isScheduledOn)
        .length;
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'category': category,
        'colorValue': colorValue,
        'weeklyGoal': weeklyGoal,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'paused': paused,
        'activeWeekdays': activeWeekdays.toList(),
        'restDates': restDates.toList(),
        'completedDates': completedDates.toList(),
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        name: json['name'] as String,
        category: json['category'] as String? ?? 'Personnel',
        colorValue: json['colorValue'] as int? ?? 0xFF176B5B,
        weeklyGoal: json['weeklyGoal'] as int? ?? 7,
        reminderHour: json['reminderHour'] as int?,
        reminderMinute: json['reminderMinute'] as int?,
        paused: json['paused'] as bool? ?? false,
        activeWeekdays:
            (json['activeWeekdays'] as List<dynamic>? ?? [1, 2, 3, 4, 5, 6, 7])
                .cast<int>()
                .toSet(),
        restDates: (json['restDates'] as List<dynamic>? ?? const [])
            .cast<String>()
            .toSet(),
        completedDates: (json['completedDates'] as List<dynamic>? ?? const [])
            .cast<String>()
            .toSet(),
      );

  static String encodeAll(List<Habit> habits) =>
      jsonEncode(habits.map((habit) => habit.toJson()).toList());

  static List<Habit> decodeAll(String? value) {
    if (value == null || value.isEmpty) return [];
    return (jsonDecode(value) as List<dynamic>)
        .map((item) => Habit.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
