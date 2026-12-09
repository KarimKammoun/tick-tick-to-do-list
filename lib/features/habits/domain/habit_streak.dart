import 'habit.dart';

/// What the habit screen shows about a streak (spec 5.10: "Série (streak) de
/// jours consécutifs, record").
class HabitStreak {
  const HabitStreak({required this.current, required this.best});

  /// Consecutive due days met, ending today (or yesterday, while today is still
  /// open).
  final int current;

  /// Longest run ever recorded.
  final int best;
}

/// Computes [HabitStreak] from the logged days of one habit.
///
/// Only the days the habit is **due** are counted: a habit due on Mondays,
/// Wednesdays and Fridays keeps its streak over a week that misses Tuesday, and
/// a skipped non-due day never breaks it. A day counts when its ticked count
/// reached the daily goal.
abstract final class HabitStreaks {
  static HabitStreak of(
    Habit habit,
    Map<String, int> countsByDay, {
    DateTime? today,
  }) {
    final DateTime reference = _day(today ?? DateTime.now());
    if (habit.weekdays == 0) {
      return const HabitStreak(current: 0, best: 0);
    }

    bool met(DateTime day) =>
        (countsByDay[habitDayKey(day)] ?? 0) >= habit.dailyGoal;

    // Current run: walk backwards from today, skipping the days the habit is
    // not due. Today counts as "not broken yet" while it is still open, so the
    // streak does not drop to zero every morning.
    int current = 0;
    DateTime cursor = reference;
    if (habit.isDueOn(cursor) && !met(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    while (true) {
      if (!habit.isDueOn(cursor)) {
        cursor = cursor.subtract(const Duration(days: 1));
        // A habit due at least one day a week stops looking after a year.
        if (reference.difference(cursor).inDays > 366) {
          break;
        }
        continue;
      }
      if (!met(cursor)) {
        break;
      }
      current++;
      cursor = cursor.subtract(const Duration(days: 1));
    }

    // Best run: walk forward over the window that holds any recorded day.
    int best = 0;
    final DateTime? first = _firstLoggedDay(countsByDay);
    if (first != null) {
      int run = 0;
      DateTime day = first;
      while (!day.isAfter(reference)) {
        if (habit.isDueOn(day)) {
          if (met(day)) {
            run++;
            if (run > best) {
              best = run;
            }
          } else {
            run = 0;
          }
        }
        day = day.add(const Duration(days: 1));
      }
    }
    if (current > best) {
      best = current;
    }
    return HabitStreak(current: current, best: best);
  }

  /// Share of the due days met over the last [days] days, in `[0, 1]`.
  ///
  /// A habit due twice a week is not judged on seven days: the ratio is taken
  /// over the days it was actually due, which is what a completion ring means.
  static double completionRate(
    Habit habit,
    Map<String, int> countsByDay, {
    int days = 30,
    DateTime? today,
  }) {
    final DateTime reference = _day(today ?? DateTime.now());
    int due = 0;
    int met = 0;
    for (int offset = 0; offset < days; offset++) {
      final DateTime day = reference.subtract(Duration(days: offset));
      if (!habit.isDueOn(day)) {
        continue;
      }
      due++;
      if ((countsByDay[habitDayKey(day)] ?? 0) >= habit.dailyGoal) {
        met++;
      }
    }
    if (due == 0) {
      return 0;
    }
    return met / due;
  }

  /// True when the habit still has ticks to record today.
  static bool isDoneToday(
    Habit habit,
    Map<String, int> countsByDay, {
    DateTime? today,
  }) {
    final DateTime reference = _day(today ?? DateTime.now());
    return (countsByDay[habitDayKey(reference)] ?? 0) >= habit.dailyGoal;
  }

  static DateTime _day(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static DateTime? _firstLoggedDay(Map<String, int> countsByDay) {
    DateTime? earliest;
    for (final String key in countsByDay.keys) {
      final List<String> parts = key.split('-');
      if (parts.length != 3) {
        continue;
      }
      final DateTime day = DateTime(
        int.parse(parts[0]),
        int.parse(parts[1]),
        int.parse(parts[2]),
      );
      if (earliest == null || day.isBefore(earliest)) {
        earliest = day;
      }
    }
    return earliest;
  }
}
