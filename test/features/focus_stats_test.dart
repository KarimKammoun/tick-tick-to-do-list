import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/focus/domain/focus_session.dart';
import 'package:taskflow/features/focus/domain/focus_stats.dart';

/// The four cards and the record of Annexe C.10 are computed by pure functions,
/// so the rules are pinned here without a database or a widget.
void main() {
  final DateTime today = DateTime(2026, 11, 25, 15);
  final DateTime yesterday = DateTime(2026, 11, 24, 10);

  FocusSession session({
    String id = 's1',
    String kind = 'pomodoro',
    DateTime? start,
    int minutes = 25,
    String? taskTitle,
  }) {
    final DateTime startedAt = start ?? today;
    return FocusSession(
      id: id,
      kind: kind,
      startedAt: startedAt,
      endedAt: startedAt.add(Duration(minutes: minutes)),
      seconds: minutes * 60,
      taskTitle: taskTitle,
    );
  }

  group('FocusStatistics.overview', () {
    test('counts today apart from the totals', () {
      final FocusStats stats = FocusStatistics.overview(
        <FocusSession>[
          session(id: 'a', start: today, minutes: 25),
          session(id: 'b', start: yesterday, minutes: 30),
        ],
        today: today,
      );

      expect(stats.todayPomos, 1);
      expect(stats.todaySeconds, 25 * 60);
      expect(stats.totalPomos, 2);
      expect(stats.totalSeconds, 55 * 60);
    });

    test('a stopwatch session adds to the time but not to the Pomos', () {
      final FocusStats stats = FocusStatistics.overview(
        <FocusSession>[
          session(id: 'a', kind: 'stopwatch', start: today, minutes: 40),
        ],
        today: today,
      );

      expect(stats.todayPomos, 0);
      expect(stats.todaySeconds, 40 * 60);
      expect(stats.totalPomos, 0);
    });

    test('is empty when nothing was ever recorded', () {
      final FocusStats stats = FocusStatistics.overview(
        const <FocusSession>[],
        today: today,
      );

      expect(stats.isEmpty, isTrue);
      expect(stats.todayPomos, 0);
      expect(stats.totalSeconds, 0);
    });
  });

  group('FocusStatistics.byDay', () {
    test('groups by day, newest day first and newest session first', () {
      final List<FocusDay> days = FocusStatistics.byDay(<FocusSession>[
        session(id: 'morning', start: DateTime(2026, 11, 25, 8)),
        session(id: 'evening', start: DateTime(2026, 11, 25, 20)),
        session(id: 'older', start: yesterday),
      ]);

      expect(days, hasLength(2));
      expect(days.first.day, DateTime(2026, 11, 25));
      expect(
        days.first.sessions.map((FocusSession value) => value.id),
        <String>['evening', 'morning'],
      );
      expect(days.last.day, DateTime(2026, 11, 24));
      expect(days.first.seconds, 50 * 60);
    });

    test('is empty without sessions', () {
      expect(FocusStatistics.byDay(const <FocusSession>[]), isEmpty);
    });
  });

  group('FocusStatistics.dailySeconds', () {
    test('puts each session on its own day, oldest first', () {
      final List<int> seconds = FocusStatistics.dailySeconds(
        <FocusSession>[
          session(id: 'a', start: today, minutes: 25),
          session(id: 'b', start: yesterday, minutes: 10),
        ],
        today: today,
      );

      expect(seconds, hasLength(7));
      expect(seconds.last, 25 * 60);
      expect(seconds[seconds.length - 2], 10 * 60);
    });

    test('ignores a session older than the window', () {
      final List<int> seconds = FocusStatistics.dailySeconds(
        <FocusSession>[
          session(id: 'old', start: DateTime(2026, 10, 1), minutes: 30),
        ],
        today: today,
      );

      expect(seconds.every((int value) => value == 0), isTrue);
    });
  });
}
