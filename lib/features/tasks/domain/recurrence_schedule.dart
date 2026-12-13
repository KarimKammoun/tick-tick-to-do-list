import 'recurrence_rule.dart';

/// Computes when a repeated task comes back (spec section 5.5).
///
/// The rule is applied to the **due date** of the occurrence being completed:
/// "every day" from a task due Monday gives Tuesday, "every week on Monday and
/// Thursday" gives the next of those two weekdays. The result is always
/// strictly later than the date it starts from, so a rule can never produce the
/// same day twice and the chain of completions always moves forward.
///
/// The rule says *which days*, never *what time*: the time of day of the
/// completed occurrence is carried over by [nextAfter]. Keeping the two apart
/// avoids a "00:30" becoming "00:00" on the way through a date-only helper.
abstract final class RecurrenceSchedule {
  /// Next occurrence after [from], the due date of the occurrence being
  /// completed, keeping its time of day.
  ///
  /// [occurrencesSoFar] is how many occurrences the series has created so far,
  /// `1` for the first task: the `COUNT` of a rule bounds the whole series, so
  /// the result is `null` once that count is reached.
  static DateTime? nextAfter(
    DateTime from,
    RecurrenceRule rule, {
    int occurrencesSoFar = 1,
  }) {
    final int? count = rule.count;
    if (count != null && occurrencesSoFar >= count) {
      return null;
    }
    final DateTime day = DateTime(from.year, from.month, from.day);
    final DateTime next = switch (rule.frequency) {
      RecurrenceFrequency.daily => _nextDaily(day, rule),
      RecurrenceFrequency.weekly => _nextWeekly(day, rule),
      RecurrenceFrequency.monthly => _nextMonthly(day, rule),
      RecurrenceFrequency.yearly => _nextYearly(day, rule),
    };
    return DateTime(
      next.year,
      next.month,
      next.day,
      from.hour,
      from.minute,
    );
  }

  /// Next occurrence for the "from the completion date" mode of 5.5: the count
  /// starts at the day the task was ticked, so an occurrence completed three
  /// days late still yields a next one that is not already late.
  static DateTime? nextAfterCompletion(
    DateTime completedAt,
    RecurrenceRule rule, {
    int occurrencesSoFar = 1,
  }) {
    return nextAfter(
      completedAt,
      rule,
      occurrencesSoFar: occurrencesSoFar,
    );
  }

  /// Every [interval] days, or the next of [RecurrenceRule.weekdays] when the
  /// rule names days — "every day on Monday, Wednesday and Friday" is a daily
  /// pattern restricted to those days, so the interval does not apply.
  static DateTime _nextDaily(DateTime day, RecurrenceRule rule) {
    if (rule.weekdays.isEmpty) {
      return day.add(Duration(days: rule.interval));
    }
    DateTime candidate = day.add(const Duration(days: 1));
    for (int step = 0; step < 7; step++) {
      if (rule.weekdays.contains(candidate.weekday)) {
        return candidate;
      }
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  /// Next matching weekday, the weeks of the interval being counted from the
  /// week [day] belongs to: "every other week on Monday" started on a Monday
  /// of an odd week skips the Monday of the even week.
  static DateTime _nextWeekly(DateTime day, RecurrenceRule rule) {
    if (rule.weekdays.isEmpty) {
      return day.add(Duration(days: 7 * rule.interval));
    }
    final DateTime firstWeek = _startOfWeek(day);
    DateTime candidate = day.add(const Duration(days: 1));
    // One extra week so that the day after a matching one is still found.
    for (int step = 0; step < 7 * rule.interval + 7; step++) {
      final int weeks =
          _startOfWeek(candidate).difference(firstWeek).inDays ~/ 7;
      final bool inInterval = weeks % rule.interval == 0;
      if (inInterval && rule.weekdays.contains(candidate.weekday)) {
        return candidate;
      }
      candidate = candidate.add(const Duration(days: 1));
    }
    return candidate;
  }

  /// Same day of the month, [interval] months later, clamped to the last day
  /// of the target month: 31 January gives 28 or 29 February, not 3 March.
  static DateTime _nextMonthly(DateTime day, RecurrenceRule rule) {
    final int targetDay = rule.monthDay ?? day.day;
    final int months = day.month - 1 + rule.interval;
    final int year = day.year + months ~/ 12;
    final int month = months % 12 + 1;
    final int lastDay = DateTime(year, month + 1, 0).day;
    return DateTime(year, month, targetDay > lastDay ? lastDay : targetDay);
  }

  /// Same month and day, [interval] years later. 29 February lands on 28
  /// February the next year, since a non-leap year has no 29th.
  static DateTime _nextYearly(DateTime day, RecurrenceRule rule) {
    final int year = day.year + rule.interval;
    final int lastDay = DateTime(year, day.month + 1, 0).day;
    return DateTime(year, day.month, day.day > lastDay ? lastDay : day.day);
  }

  /// Monday of the week [day] belongs to.
  static DateTime _startOfWeek(DateTime day) {
    final DateTime date = DateTime(day.year, day.month, day.day);
    return date.subtract(Duration(days: date.weekday - DateTime.monday));
  }
}
