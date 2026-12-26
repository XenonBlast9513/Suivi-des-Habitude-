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
  })  : activeWeekdays = Set<int>.from(activeWeekdays ?? {1, 2, 3, 4, 5, 6, 7}),
        restDates = Set<String>.from(restDates ?? {}),
        completedDates = Set<String>.from(completedDates ?? {});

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

  static DateTime _shift(DateTime date, int days) =>
      DateTime(date.year, date.month, date.day + days);

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));
  bool isRestOn(DateTime date) => restDates.contains(dateKey(date));
  bool _isPlanned(DateTime date) =>
      activeWeekdays.contains(date.weekday) && !isRestOn(date);
  bool isScheduledOn(DateTime date) => !paused && _isPlanned(date);

  int get currentStreak => currentStreakAt(DateTime.now());

  int currentStreakAt(DateTime reference) {
    if (activeWeekdays.isEmpty) return 0;
    var day = DateTime(reference.year, reference.month, reference.day);
    // Today remains open until midnight, including when the habit is paused.
    if (!_isPlanned(day) || !isCompletedOn(day)) day = _shift(day, -1);
    var count = 0;
    while (count < completedDates.length) {
      if (_isPlanned(day)) {
        if (!isCompletedOn(day)) break;
        count++;
      }
      day = _shift(day, -1);
    }
    return count;
  }

  int get bestStreak {
    final days = completedDates
        .map(parseDateKey)
        .whereType<DateTime>()
        .where(_isPlanned)
        .toList()
      ..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      var consecutive = false;
      if (previous != null) {
        var next = _shift(previous, 1);
        while (next.isBefore(day) && !_isPlanned(next)) {
          next = _shift(next, 1);
        }
        consecutive = !next.isBefore(day);
      }
      run = consecutive ? run + 1 : 1;
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }

  static DateTime? parseDateKey(String key) {
    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(key)) return null;
    final parts = key.split('-').map(int.parse).toList();
    if (parts[0] < 1900 || parts[0] > 9999) return null;
    final date = DateTime(parts[0], parts[1], parts[2]);
    return dateKey(date) == key ? date : null;
  }

  Iterable<DateTime> _week(DateTime now) {
    final start = _shift(now, 1 - now.weekday);
    return List.generate(7, (i) => _shift(start, i));
  }

  int completionsThisWeek([DateTime? reference]) {
    if (paused) return 0;
    final now = reference ?? DateTime.now();
    final end = _shift(now, 1);
    return _week(now)
        .where(
            (day) => day.isBefore(end) && _isPlanned(day) && isCompletedOn(day))
        .length;
  }

  int scheduledThisWeek([DateTime? reference]) =>
      _week(reference ?? DateTime.now()).where(isScheduledOn).length;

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

  factory Habit.fromJson(Map<String, dynamic> json) {
    Never invalid() => throw const FormatException('Habitude invalide');
    final id = json['id'];
    final name = json['name'];
    final category = json['category'] ?? 'Personnel';
    final color = json['colorValue'] ?? 0xFF176B5B;
    final goal = json['weeklyGoal'] ?? 7;
    final hour = json['reminderHour'];
    final minute = json['reminderMinute'];
    final paused = json['paused'] ?? false;
    final weekdays = json['activeWeekdays'] ?? [1, 2, 3, 4, 5, 6, 7];
    if (id is! String ||
        id.trim().isEmpty ||
        id.length > 128 ||
        name is! String ||
        name.trim().isEmpty ||
        name.length > 200 ||
        category is! String ||
        !{'Santé', 'Études', 'Sport', 'Personnel'}.contains(category) ||
        color is! int ||
        color < 0 ||
        color > 0xFFFFFFFF ||
        goal is! int ||
        goal < 1 ||
        goal > 7 ||
        paused is! bool ||
        (hour == null) != (minute == null) ||
        (hour != null && (hour is! int || hour < 0 || hour > 23)) ||
        (minute != null && (minute is! int || minute < 0 || minute > 59)) ||
        weekdays is! List ||
        weekdays.isEmpty ||
        weekdays.any((d) => d is! int || d < 1 || d > 7) ||
        weekdays.toSet().length != weekdays.length) {
      invalid();
    }
    Set<String> dates(Object? raw) {
      if (raw == null) return {};
      if (raw is! List ||
          raw.length > 100000 ||
          raw.any((d) => d is! String || parseDateKey(d) == null)) invalid();
      return (raw as List).cast<String>().toSet();
    }

    final rest = dates(json['restDates']);
    final completed = dates(json['completedDates']);
    if (rest.intersection(completed).isNotEmpty) invalid();
    return Habit(
        id: id as String,
        name: (name as String).trim(),
        category: category as String,
        colorValue: color as int,
        weeklyGoal: goal as int,
        reminderHour: hour as int?,
        reminderMinute: minute as int?,
        paused: paused as bool,
        activeWeekdays: (weekdays as List).cast<int>().toSet(),
        restDates: rest,
        completedDates: completed);
  }

  static String encodeAll(List<Habit> habits) =>
      jsonEncode(habits.map((habit) => habit.toJson()).toList());

  static List<Habit> decodeAll(String? value) {
    if (value == null || value.isEmpty) return [];
    if (value.length > 10000000)
      throw const FormatException('Sauvegarde trop volumineuse');
    final raw = jsonDecode(value);
    if (raw is! List || raw.length > 10000)
      throw const FormatException('Liste invalide');
    final ids = <String>{};
    return raw.map((item) {
      if (item is! Map<String, dynamic>)
        throw const FormatException('Habitude invalide');
      final habit = Habit.fromJson(item);
      if (!ids.add(habit.id))
        throw const FormatException('Identifiant en double');
      return habit;
    }).toList();
  }
}
