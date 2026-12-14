import 'package:flutter/foundation.dart';

/// The repetition of a task (spec 5.5), stored in `tasks.recurrence_rule` in
/// the iCalendar **RRULE** format. A task without a rule has no repetition, so
/// `null` means "never".
///
/// Only the parts the specification asks for are modelled: a frequency, an
/// interval, an optional set of weekdays, a month day, and a count of
/// occurrences. `BYSETPOS` ("the third Friday") is the one point of 5.5 that is
/// explicitly deferred.
///
/// The class is the source of truth on the device: the rule is serialised with
/// [toRRule] when a task is written and read back with [parse], so the column
/// stays a plain RRULE string — the format the backend of step 4 exchanges.
@immutable
class RecurrenceRule {
  const RecurrenceRule({
    required this.frequency,
    this.interval = 1,
    this.weekdays = const <int>{},
    this.monthDay,
    this.count,
  }) : assert(interval >= 1, 'An interval is at least one period.'),
       assert(count == null || count >= 1, 'A rule happens at least once.');

  /// Every day, with no end.
  static const RecurrenceRule daily = RecurrenceRule(
    frequency: RecurrenceFrequency.daily,
  );

  /// Every week, with no end.
  static const RecurrenceRule weekly = RecurrenceRule(
    frequency: RecurrenceFrequency.weekly,
  );

  /// Every month, with no end.
  static const RecurrenceRule monthly = RecurrenceRule(
    frequency: RecurrenceFrequency.monthly,
  );

  /// Every year, with no end.
  static const RecurrenceRule yearly = RecurrenceRule(
    frequency: RecurrenceFrequency.yearly,
  );

  final RecurrenceFrequency frequency;

  /// Number of periods between two occurrences: 2 with a weekly frequency
  /// means every other week.
  final int interval;

  /// Days of the week the repetition lands on, Monday being 1 — the same
  /// convention as `DateTime.weekday`. Empty means "the weekday of the task's
  /// due date", which is what RRULE does when `BYDAY` is absent.
  final Set<int> weekdays;

  /// Day of the month, for a monthly repetition that is not on the day of the
  /// due date. `null` means "the day of the due date".
  final int? monthDay;

  /// How many occurrences the rule produces, the first one included — the
  /// `COUNT` of RRULE. `null` means the repetition never ends.
  final int? count;

  /// True when the rule never ends.
  bool get isEndless => count == null;

  RecurrenceRule copyWith({
    RecurrenceFrequency? frequency,
    int? interval,
    Set<int>? weekdays,
    int? monthDay,
    int? count,
  }) {
    return RecurrenceRule(
      frequency: frequency ?? this.frequency,
      interval: interval ?? this.interval,
      weekdays: weekdays ?? this.weekdays,
      monthDay: monthDay ?? this.monthDay,
      count: count ?? this.count,
    );
  }

  /// Same rule, never ending: what "never" means in the end selector.
  RecurrenceRule withoutEnd() {
    return RecurrenceRule(
      frequency: frequency,
      interval: interval,
      weekdays: weekdays,
      monthDay: monthDay,
    );
  }

  /// Same rule, ending after [occurrences] occurrences.
  RecurrenceRule endingAfter(int occurrences) => copyWith(count: occurrences);

  /// RRULE text, e.g. `FREQ=WEEKLY;INTERVAL=2;BYDAY=MO,WE,FR;COUNT=10`.
  String toRRule() {
    final List<String> parts = <String>[
      'FREQ=${frequency.name.toUpperCase()}',
      if (interval > 1) 'INTERVAL=$interval',
      if (weekdays.isNotEmpty)
        'BYDAY=${(weekdays.toList()..sort()).map(_weekdayCode).join(',')}',
      if (monthDay != null) 'BYMONTHDAY=$monthDay',
      if (count != null) 'COUNT=$count',
    ];
    return parts.join(';');
  }

  /// Reads a stored rule. A missing or unreadable value means "no repetition"
  /// rather than an exception: a corrupt column must never make a task
  /// unreadable.
  static RecurrenceRule? parse(String? raw) {
    if (raw == null) {
      return null;
    }
    final String value = raw.trim();
    if (value.isEmpty) {
      return null;
    }

    RecurrenceFrequency? frequency;
    int interval = 1;
    Set<int> weekdays = const <int>{};
    int? monthDay;
    int? count;

    for (final String chunk in value.split(';')) {
      final int equals = chunk.indexOf('=');
      if (equals <= 0) {
        continue;
      }
      final String key = chunk.substring(0, equals).trim().toUpperCase();
      final String body = chunk.substring(equals + 1).trim();
      if (key == 'FREQ') {
        frequency = RecurrenceFrequency.fromName(body);
      } else if (key == 'INTERVAL') {
        final int? parsed = int.tryParse(body);
        if (parsed != null && parsed > 1) {
          interval = parsed;
        }
      } else if (key == 'BYDAY') {
        weekdays = _weekdaysOf(body);
      } else if (key == 'BYMONTHDAY') {
        monthDay = _dayOfMonth(int.tryParse(body));
      } else if (key == 'COUNT') {
        final int? parsed = int.tryParse(body);
        if (parsed != null && parsed > 0) {
          count = parsed;
        }
      }
    }

    final RecurrenceFrequency? parsedFrequency = frequency;
    if (parsedFrequency == null) {
      return null;
    }
    return RecurrenceRule(
      frequency: parsedFrequency,
      interval: interval,
      weekdays: weekdays,
      monthDay: monthDay,
      count: count,
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecurrenceRule &&
        other.frequency == frequency &&
        other.interval == interval &&
        other.monthDay == monthDay &&
        other.count == count &&
        setEquals(other.weekdays, weekdays);
  }

  @override
  int get hashCode => Object.hash(
    frequency,
    interval,
    monthDay,
    count,
    Object.hashAllUnordered(weekdays),
  );

  @override
  String toString() => 'RecurrenceRule(${toRRule()})';

  static Set<int> _weekdaysOf(String body) {
    final Set<int> days = <int>{};
    for (final String code in body.split(',')) {
      final int? day = _weekdayOf(code);
      if (day != null) {
        days.add(day);
      }
    }
    return days;
  }

  static String _weekdayCode(int weekday) {
    return switch (weekday) {
      DateTime.monday => 'MO',
      DateTime.tuesday => 'TU',
      DateTime.wednesday => 'WE',
      DateTime.thursday => 'TH',
      DateTime.friday => 'FR',
      DateTime.saturday => 'SA',
      _ => 'SU',
    };
  }

  static int? _weekdayOf(String code) {
    return switch (code.trim().toUpperCase()) {
      'MO' => DateTime.monday,
      'TU' => DateTime.tuesday,
      'WE' => DateTime.wednesday,
      'TH' => DateTime.thursday,
      'FR' => DateTime.friday,
      'SA' => DateTime.saturday,
      'SU' => DateTime.sunday,
      _ => null,
    };
  }

  static int? _dayOfMonth(int? day) {
    if (day == null || day < 1 || day > 31) {
      return null;
    }
    return day;
  }
}

/// Frequencies of the specification: daily, weekly, monthly, yearly.
enum RecurrenceFrequency {
  daily,
  weekly,
  monthly,
  yearly;

  /// Parses a stored or RRULE name, accepting both cases.
  static RecurrenceFrequency? fromName(String name) {
    final String value = name.trim().toLowerCase();
    for (final RecurrenceFrequency frequency in RecurrenceFrequency.values) {
      if (frequency.name == value) {
        return frequency;
      }
    }
    return null;
  }
}

/// The two modes of spec 5.5: the next occurrence is counted from the date the
/// task was planned for, or from the day it was actually ticked.
enum RecurrenceMode {
  due,
  completion;

  static RecurrenceMode fromName(String name) {
    for (final RecurrenceMode mode in RecurrenceMode.values) {
      if (mode.name == name) {
        return mode;
      }
    }
    return RecurrenceMode.due;
  }
}
