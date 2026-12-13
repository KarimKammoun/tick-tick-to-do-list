import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/recurrence_rule.dart';

void main() {
  group('RecurrenceRule.toRRule', () {
    test('writes the frequency alone for a simple rule', () {
      expect(RecurrenceRule.daily.toRRule(), 'FREQ=DAILY');
      expect(RecurrenceRule.weekly.toRRule(), 'FREQ=WEEKLY');
      expect(RecurrenceRule.monthly.toRRule(), 'FREQ=MONTHLY');
      expect(RecurrenceRule.yearly.toRRule(), 'FREQ=YEARLY');
    });

    test('writes the interval, the weekdays, the month day and the count', () {
      const RecurrenceRule rule = RecurrenceRule(
        frequency: RecurrenceFrequency.weekly,
        interval: 2,
        weekdays: <int>{DateTime.friday, DateTime.monday, DateTime.wednesday},
        count: 10,
      );

      expect(
        rule.toRRule(),
        'FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE,FR;COUNT=10',
      );
    });

    test('omits an interval of one rather than writing INTERVAL=1', () {
      const RecurrenceRule rule = RecurrenceRule(
        frequency: RecurrenceFrequency.daily,
        interval: 1,
      );

      expect(rule.toRRule(), 'FREQ=DAILY');
    });
  });

  group('RecurrenceRule.parse', () {
    test('reads back what toRRule wrote', () {
      const RecurrenceRule rule = RecurrenceRule(
        frequency: RecurrenceFrequency.monthly,
        interval: 3,
        monthDay: 15,
        count: 4,
      );

      expect(RecurrenceRule.parse(rule.toRRule()), rule);
    });

    test('accepts the RRULE names in any case', () {
      final RecurrenceRule? rule = RecurrenceRule.parse(
        'freq=weekly;byday=mo,fr',
      );

      expect(rule, isNotNull);
      expect(rule!.frequency, RecurrenceFrequency.weekly);
      expect(rule.weekdays, <int>{DateTime.monday, DateTime.friday});
    });

    test('treats a missing or unusable value as no repetition', () {
      expect(RecurrenceRule.parse(null), isNull);
      expect(RecurrenceRule.parse(''), isNull);
      expect(RecurrenceRule.parse('FREQ=NONSENSE'), isNull);
      expect(RecurrenceRule.parse('INTERVAL=3'), isNull);
    });

    test('ignores the parts it does not model without failing', () {
      final RecurrenceRule? rule = RecurrenceRule.parse(
        'FREQ=WEEKLY;WKST=MO;BYDAY=TU;UNKNOWN=x',
      );

      expect(rule, isNotNull);
      expect(rule!.frequency, RecurrenceFrequency.weekly);
      expect(rule.weekdays, <int>{DateTime.tuesday});
      expect(rule.interval, 1);
    });
  });

  group('RecurrenceRule ends', () {
    test('an endless rule becomes bounded and back', () {
      final RecurrenceRule bounded = RecurrenceRule.weekly.endingAfter(5);

      expect(bounded.count, 5);
      expect(bounded.isEndless, isFalse);
      expect(bounded.toRRule(), 'FREQ=WEEKLY;COUNT=5');
      expect(bounded.withoutEnd().isEndless, isTrue);
    });
  });
}
