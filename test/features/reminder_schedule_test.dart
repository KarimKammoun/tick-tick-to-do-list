import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/reminder_schedule.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/domain/task_status.dart';

/// Reminder rules of spec 5.4: several offsets per task, nothing for a task
/// without a date, nothing once it is done.
void main() {
  final DateTime now = DateTime(2026, 11, 25, 9);
  final DateTime due = DateTime(2026, 11, 25, 18);

  Task task({
    String id = 't1',
    DateTime? dueAt,
    List<Duration> reminders = const <Duration>[],
    TaskStatus status = TaskStatus.todo,
    DateTime? deletedAt,
  }) {
    return Task(
      id: id,
      title: 'Write the report',
      dueAt: dueAt,
      reminders: reminders,
      status: status,
      deletedAt: deletedAt,
    );
  }

  group('ReminderSchedule.upcoming', () {
    test('turns each offset into the moment it fires', () {
      final List<ScheduledReminder> upcoming = ReminderSchedule.upcoming(
        task(
          dueAt: due,
          reminders: const <Duration>[
            Duration.zero,
            const Duration(minutes: 30),
            const Duration(days: 1),
          ],
        ),
        now,
      );

      // Soonest first; the day-before one is already in the past.
      expect(
        upcoming.map((ScheduledReminder value) => value.at),
        <DateTime>[DateTime(2026, 11, 25, 17, 30), due],
      );
    });

    test('drops a reminder that is already behind us', () {
      final List<ScheduledReminder> upcoming = ReminderSchedule.upcoming(
        task(
          dueAt: DateTime(2026, 11, 25, 9, 30),
          reminders: const <Duration>[Duration(hours: 2)],
        ),
        now,
      );

      expect(upcoming, isEmpty);
    });

    test('a task without a due date has nothing to be early against', () {
      expect(
        ReminderSchedule.upcoming(
          task(reminders: const <Duration>[Duration(minutes: 5)]),
          now,
        ),
        isEmpty,
      );
    });

    test('a done or deleted task raises nothing', () {
      final List<Duration> offsets = <Duration>[Duration(minutes: 10)];

      expect(
        ReminderSchedule.upcoming(
          task(dueAt: due, reminders: offsets, status: TaskStatus.done),
          now,
        ),
        isEmpty,
      );
      expect(
        ReminderSchedule.upcoming(
          task(dueAt: due, reminders: offsets, deletedAt: now),
          now,
        ),
        isEmpty,
      );
    });
  });

  group('ReminderSchedule.upcomingOf', () {
    test('merges the tasks and keeps the soonest first', () {
      final List<ScheduledReminder> upcoming = ReminderSchedule.upcomingOf(
        <Task>[
          task(
            id: 'late',
            dueAt: DateTime(2026, 11, 25, 20),
            reminders: const <Duration>[Duration(minutes: 5)],
          ),
          task(
            id: 'early',
            dueAt: DateTime(2026, 11, 25, 10),
            reminders: const <Duration>[Duration(minutes: 5)],
          ),
        ],
        now,
      );

      expect(
        upcoming.map((ScheduledReminder value) => value.task.id),
        <String>['early', 'late'],
      );
    });

    test('honours the limit', () {
      final List<ScheduledReminder> upcoming = ReminderSchedule.upcomingOf(
        <Task>[
          for (int i = 0; i < 5; i++)
            task(
              id: 't$i',
              dueAt: due.add(Duration(hours: i)),
              reminders: const <Duration>[Duration(minutes: 5)],
            ),
        ],
        now,
        limit: 3,
      );

      expect(upcoming, hasLength(3));
    });
  });

  group('offsets', () {
    test('adding keeps the order and drops the duplicate', () {
      final List<Duration> offsets = ReminderSchedule.withOffset(
        const <Duration>[Duration(minutes: 30)],
        Duration.zero,
      );
      final List<Duration> twice = ReminderSchedule.withOffset(
        offsets,
        Duration.zero,
      );

      expect(offsets, <Duration>[Duration.zero, Duration(minutes: 30)]);
      expect(twice, offsets);
    });

    test('removing an offset that is not there changes nothing', () {
      const List<Duration> offsets = <Duration>[Duration(minutes: 5)];

      expect(
        ReminderSchedule.withoutOffset(offsets, Duration(hours: 1)),
        offsets,
      );
      expect(
        ReminderSchedule.withoutOffset(offsets, const Duration(minutes: 5)),
        isEmpty,
      );
    });

    test('offers the five presets of the specification, in order', () {
      expect(ReminderSchedule.presets, <Duration>[
        Duration.zero,
        const Duration(minutes: 5),
        const Duration(minutes: 30),
        const Duration(hours: 1),
        const Duration(days: 1),
      ]);
    });
  });
}
