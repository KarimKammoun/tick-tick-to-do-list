import 'focus_session.dart';

/// The four cards of the "Overview" column of Annexe C.10.
class FocusStats {
  const FocusStats({
    required this.todayPomos,
    required this.todaySeconds,
    required this.totalPomos,
    required this.totalSeconds,
  });

  /// Number of Pomodoro sessions finished today.
  final int todayPomos;

  /// Focused seconds today, Pomodoro and stopwatch alike.
  final int todaySeconds;

  final int totalPomos;
  final int totalSeconds;

  bool get isEmpty => totalPomos == 0 && totalSeconds == 0;
}

/// One day of the record: its sessions, most recent first.
class FocusDay {
  const FocusDay({required this.day, required this.sessions});

  /// Local calendar day, at midnight.
  final DateTime day;

  final List<FocusSession> sessions;

  int get seconds {
    int total = 0;
    for (final FocusSession session in sessions) {
      total += session.seconds;
    }
    return total;
  }
}

/// Pure computations behind the statistics screen, so the rules can be tested
/// without a database or a widget.
abstract final class FocusStatistics {
  /// Aggregates [sessions] into the four cards, [today] being the local day to
  /// count as "today".
  static FocusStats overview(
    List<FocusSession> sessions, {
    required DateTime today,
  }) {
    int todayPomos = 0;
    int todaySeconds = 0;
    int totalPomos = 0;
    int totalSeconds = 0;

    for (final FocusSession session in sessions) {
      final bool isPomodoro = session.kind == 'pomodoro';
      totalSeconds += session.seconds;
      if (isPomodoro) {
        totalPomos++;
      }
      if (_sameDay(session.day, today)) {
        todaySeconds += session.seconds;
        if (isPomodoro) {
          todayPomos++;
        }
      }
    }

    return FocusStats(
      todayPomos: todayPomos,
      todaySeconds: todaySeconds,
      totalPomos: totalPomos,
      totalSeconds: totalSeconds,
    );
  }

  /// Groups the record by day, the most recent day first and, inside a day, the
  /// most recent session first.
  static List<FocusDay> byDay(List<FocusSession> sessions) {
    final Map<DateTime, List<FocusSession>> grouped =
        <DateTime, List<FocusSession>>{};
    for (final FocusSession session in sessions) {
      (grouped[session.day] ??= <FocusSession>[]).add(session);
    }
    final List<DateTime> days = grouped.keys.toList()
      ..sort((DateTime a, DateTime b) => b.compareTo(a));
    return <FocusDay>[
      for (final DateTime day in days)
        FocusDay(
          day: day,
          sessions: grouped[day]!
            ..sort(
              (FocusSession a, FocusSession b) =>
                  b.startedAt.compareTo(a.startedAt),
            ),
        ),
    ];
  }

  /// Focused seconds per day over the last [days] days, oldest first, used by
  /// the bar chart of the statistics screen.
  static List<int> dailySeconds(
    List<FocusSession> sessions, {
    required DateTime today,
    int days = 7,
  }) {
    final List<int> result = List<int>.filled(days, 0);
    final DateTime start = dayOf(today).subtract(Duration(days: days - 1));
    for (final FocusSession session in sessions) {
      final int index = session.day.difference(start).inDays;
      if (index >= 0 && index < days) {
        result[index] += session.seconds;
      }
    }
    return result;
  }

  /// Local calendar day of [value], at midnight: the unit the record groups by.
  static DateTime dayOf(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}
