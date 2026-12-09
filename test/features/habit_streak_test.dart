import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/habits/domain/habit.dart';
import 'package:taskflow/features/habits/domain/habit_schedule.dart';
import 'package:taskflow/features/habits/domain/habit_streak.dart';

/// Streaks are the part of the habit feature the specification spells out (spec
/// 5.10, "série de jours consécutifs, record"), and they are pure functions:
/// they are pinned here without a database or a widget.
void main() {
  // A Wednesday, so the tests do not depend on the day they run.
  final DateTime today = DateTime(2026, 11, 25);

  Habit habit({
    int weekdays = HabitSchedule.all,
    int dailyGoal = 1,
  }) {
    return Habit(
      id: 'h1',
      name: 'Read',
      color: 0xFF4772FA,
      weekdays: weekdays,
      dailyGoal: dailyGoal,
    );
  }

  Map<String, int> log(List<DateTime> days, {int count = 1}) {
    return <String, int>{
      for (final DateTime day in days) habitDayKey(day): count,
    };
  }

  List<DateTime> lastDays(int count, {DateTime? from}) {
    final DateTime end = from ?? today;
    return <DateTime>[
      for (int offset = count - 1; offset >= 0; offset--)
        end.subtract(Duration(days: offset)),
    ];
  }

  group('HabitSchedule', () {
    test('reads the weekdays of a bit set', () {
      expect(HabitSchedule.isDue(HabitSchedule.all, 1), isTrue);
      expect(HabitSchedule.isDue(HabitSchedule.all, 7), isTrue);
      expect(HabitSchedule.isDue(HabitSchedule.weekdays, 6), isFalse);
      expect(HabitSchedule.isDue(HabitSchedule.weekend, 6), isTrue);
      expect(HabitSchedule.isDue(HabitSchedule.weekend, 3), isFalse);
    });

    test('toggles one weekday without touching the others', () {
      final int mask = HabitSchedule.toggle(HabitSchedule.all, 3);
      expect(mask, HabitSchedule.all & ~(1 << 2));
      expect(HabitSchedule.toggle(mask, 3), HabitSchedule.all);
    });
  });

  group('HabitStreaks.of', () {
    test('counts the consecutive days up to today', () {
      final HabitStreak streak = HabitStreaks.of(
        habit(),
        log(lastDays(3)),
        today: today,
      );
      expect(streak.current, 3);
      expect(streak.best, 3);
    });

    test('keeps the streak alive while today is still open', () {
      // Yesterday and the day before were ticked, today not yet.
      final HabitStreak streak = HabitStreaks.of(
        habit(),
        log(lastDays(3).take(2).toList()),
        today: today,
      );
      expect(streak.current, 2);
    });

    test('a missed day breaks the current streak', () {
      final HabitStreak streak = HabitStreaks.of(
        habit(),
        log(<DateTime>[
          today.subtract(const Duration(days: 4)),
          today.subtract(const Duration(days: 3)),
        ]),
        today: today,
      );
      expect(streak.current, 0);
      expect(streak.best, 2);
    });

    test('a habit due twice a week ignores the days it is not due', () {
      // Mondays and Fridays only: the streak counts weeks, not days.
      final int twiceAWeek = HabitSchedule.toggle(
        HabitSchedule.toggle(0, 1),
        5,
      );
      final HabitStreak streak = HabitStreaks.of(
        habit(weekdays: twiceAWeek),
        log(<DateTime>[
          DateTime(2026, 11, 23), // Monday
          DateTime(2026, 11, 20), // Friday
          DateTime(2026, 11, 16), // Monday
        ]),
        today: today,
      );
      expect(streak.current, 3);
    });

    test('a daily goal above one needs that many ticks', () {
      final HabitStreak partial = HabitStreaks.of(
        habit(dailyGoal: 3),
        log(lastDays(2), count: 2),
        today: today,
      );
      expect(partial.current, 0);

      final HabitStreak met = HabitStreaks.of(
        habit(dailyGoal: 3),
        log(lastDays(2), count: 3),
        today: today,
      );
      expect(met.current, 2);
    });

    test('the best streak survives a later break', () {
      final HabitStreak streak = HabitStreaks.of(
        habit(),
        log(<DateTime>[
          DateTime(2026, 11, 1),
          DateTime(2026, 11, 2),
          DateTime(2026, 11, 3),
          DateTime(2026, 11, 4),
          DateTime(2026, 11, 24),
        ]),
        today: today,
      );
      expect(streak.current, 1);
      expect(streak.best, 4);
    });

    test('a habit due no day has no streak', () {
      final HabitStreak streak = HabitStreaks.of(
        habit(weekdays: 0),
        log(lastDays(3)),
        today: today,
      );
      expect(streak.current, 0);
      expect(streak.best, 0);
    });
  });

  group('HabitStreaks.completionRate', () {
    test('is the share of the due days met over the window', () {
      // Three of the last four days, the fourth one being the oldest.
      final double rate = HabitStreaks.completionRate(
        habit(),
        log(lastDays(3)),
        days: 4,
        today: today,
      );
      expect(rate, closeTo(0.75, 0.001));
    });

    test('is zero when the habit was never ticked', () {
      expect(
        HabitStreaks.completionRate(
          habit(),
          const <String, int>{},
          today: today,
        ),
        0,
      );
    });
  });

  group('habitDayKey', () {
    test('pads the month and the day', () {
      expect(habitDayKey(DateTime(2026, 1, 5)), '2026-01-05');
      expect(habitDayKey(DateTime(2026, 12, 31)), '2026-12-31');
    });
  });

  group('Habit.isDueOn', () {
    test('follows the weekday of the day', () {
      final Habit weekends = habit(weekdays: HabitSchedule.weekend);
      // 2026-11-28 is a Saturday, 2026-11-25 a Wednesday.
      expect(weekends.isDueOn(DateTime(2026, 11, 28)), isTrue);
      expect(weekends.isDueOn(DateTime(2026, 11, 25)), isFalse);
    });
  });
}
