import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/recurrence_rule.dart';
import 'package:taskflow/features/tasks/domain/recurrence_schedule.dart';

/// The rules of spec 5.5, one test each: what "every day", "every other week
/// on Monday and Friday" and "on the 31st" mean on a real calendar.
void main() {
  // Monday 16 November 2026, 18:00.
  final DateTime monday = DateTime(2026, 11, 16, 18);

  group('daily', () {
    test('comes back the next day and keeps the time', () {
      final DateTime? next = RecurrenceSchedule.nextAfter(
        monday,
        RecurrenceRule.daily,
      );

      expect(next, DateTime(2026, 11, 17, 18));
    });

    test('every three days skips two', () {
      final DateTime? next = RecurrenceSchedule.nextAfter(
        monday,
        const RecurrenceRule(
          frequency: RecurrenceFrequency.daily,
          interval: 3,
        ),
      );

      expect(next, DateTime(2026, 11, 19, 18));
    });

    test('restricted to weekdays takes the next one', () {
      const RecurrenceRule weekdaysOnly = RecurrenceRule(
        frequency: RecurrenceFrequency.daily,
        weekdays: <int>{
          DateTime.monday,
          DateTime.wednesday,
          DateTime.friday,
        },
      );

      // Monday gives Wednesday, not Tuesday.
      expect(
        RecurrenceSchedule.nextAfter(monday, weekdaysOnly),
        DateTime(2026, 11, 18, 18),
      );
      // Friday gives the Monday of the next week.
      expect(
        RecurrenceSchedule.nextAfter(DateTime(2026, 11, 20, 18), weekdaysOnly),
        DateTime(2026, 11, 23, 18),
      );
    });
  });

  group('weekly', () {
    test('comes back the same weekday a week later', () {
      final DateTime? next = RecurrenceSchedule.nextAfter(
        monday,
        RecurrenceRule.weekly,
      );

      expect(next, DateTime(2026, 11, 23, 18));
    });

    test('every other week skips a week', () {
      final DateTime? next = RecurrenceSchedule.nextAfter(
        monday,
        const RecurrenceRule(
          frequency: RecurrenceFrequency.weekly,
          interval: 2,
        ),
      );

      expect(next, DateTime(2026, 11, 30, 18));
    });

    test('on Monday and Friday returns the other day of the same week', () {
      const RecurrenceRule rule = RecurrenceRule(
        frequency: RecurrenceFrequency.weekly,
        weekdays: <int>{DateTime.monday, DateTime.friday},
      );

      expect(
        RecurrenceSchedule.nextAfter(monday, rule),
        DateTime(2026, 11, 20, 18),
      );
      // From Friday, the next one is the Monday of the following week.
      expect(
        RecurrenceSchedule.nextAfter(DateTime(2026, 11, 20, 18), rule),
        DateTime(2026, 11, 23, 18),
      );
    });

    test('every other week on Monday skips the Monday in between', () {
      const RecurrenceRule rule = RecurrenceRule(
        frequency: RecurrenceFrequency.weekly,
        interval: 2,
        weekdays: <int>{DateTime.monday},
      );

      expect(
        RecurrenceSchedule.nextAfter(monday, rule),
        DateTime(2026, 11, 30, 18),
      );
    });
  });

  group('monthly', () {
    test('comes back the same day of the month', () {
      final DateTime? next = RecurrenceSchedule.nextAfter(
        DateTime(2026, 11, 16, 9, 30),
        RecurrenceRule.monthly,
      );

      expect(next, DateTime(2026, 12, 16, 9, 30));
    });

    test('the 31st is clamped to the last day of a shorter month', () {
      final DateTime? end = RecurrenceSchedule.nextAfter(
        DateTime(2027, 1, 31, 8),
        RecurrenceRule.monthly,
      );
      final DateTime? march = RecurrenceSchedule.nextAfter(
        DateTime(2027, 3, 31, 8),
        RecurrenceRule.monthly,
      );

      expect(end, DateTime(2027, 2, 28, 8));
      expect(march, DateTime(2027, 4, 30, 8));
    });

    test('a specific day of the month ignores the due day', () {
      final DateTime? next = RecurrenceSchedule.nextAfter(
        DateTime(2026, 11, 3, 12),
        const RecurrenceRule(
          frequency: RecurrenceFrequency.monthly,
          monthDay: 15,
        ),
      );

      expect(next, DateTime(2026, 12, 15, 12));
    });
  });

  group('yearly', () {
    test('comes back a year later', () {
      final DateTime? next = RecurrenceSchedule.nextAfter(
        DateTime(2026, 3, 4, 7),
        RecurrenceRule.yearly,
      );

      expect(next, DateTime(2027, 3, 4, 7));
    });

    test('29 February lands on the 28th the next year', () {
      final DateTime? next = RecurrenceSchedule.nextAfter(
        DateTime(2028, 2, 29, 7),
        RecurrenceRule.yearly,
      );

      expect(next, DateTime(2029, 2, 28, 7));
    });
  });

  group('end of the series', () {
    test('a count of three gives a second and a third occurrence only', () {
      final RecurrenceRule rule = RecurrenceRule.daily.endingAfter(3);

      final DateTime? first = RecurrenceSchedule.nextAfter(
        monday,
        rule,
        occurrencesSoFar: 1,
      );
      final DateTime? second = RecurrenceSchedule.nextAfter(
        first!,
        rule,
        occurrencesSoFar: 2,
      );
      final DateTime? third = RecurrenceSchedule.nextAfter(
        second!,
        rule,
        occurrencesSoFar: 3,
      );

      expect(first, DateTime(2026, 11, 17, 18));
      expect(second, DateTime(2026, 11, 18, 18));
      expect(third, isNull);
    });

    test('an endless rule never stops', () {
      final DateTime? next = RecurrenceSchedule.nextAfter(
        monday,
        RecurrenceRule.daily,
        occurrencesSoFar: 900,
      );

      expect(next, isNotNull);
    });
  });

  group('from the completion date', () {
    test('an occurrence completed late stays in the future', () {
      // Due Monday, completed three days later on Thursday.
      final DateTime completedAt = DateTime(2026, 11, 19, 10);
      final DateTime? next = RecurrenceSchedule.nextAfterCompletion(
        completedAt,
        RecurrenceRule.daily,
      );

      expect(next, DateTime(2026, 11, 20, 10));
    });
  });
}
