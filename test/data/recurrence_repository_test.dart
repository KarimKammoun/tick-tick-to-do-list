import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/database/app_database.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/recurrence_rule.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/domain/task_completion.dart';
import 'package:taskflow/features/tasks/domain/task_priority.dart';
import 'package:taskflow/features/tasks/domain/task_status.dart';

import 'test_database.dart';

/// Completing a repeated task is the fragile part of step 3: the next
/// occurrence has to appear exactly once, with the right date, and not at all
/// once the series is over.
void main() {
  late AppDatabase database;
  late DriftTaskRepository tasks;

  setUp(() {
    database = openTestDatabase();
    tasks = DriftTaskRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  /// A task due Monday 16 November 2026 at 18:00.
  Future<Task> repeating({
    String rule = 'FREQ=DAILY',
    RecurrenceMode mode = RecurrenceMode.due,
    DateTime? due,
  }) {
    return tasks.create(
      title: 'Daily review',
      dueAt: due ?? DateTime.utc(2026, 11, 16, 17),
      isAllDay: false,
      recurrenceRule: rule,
      recurrenceMode: mode,
    );
  }

  group('DriftTaskRepository.complete', () {
    test('ticks the task and creates the next occurrence', () async {
      final Task first = await repeating();
      final TaskCompletion result = await tasks.complete(
        first,
        now: DateTime.utc(2026, 11, 16, 18),
      );

      expect(result.task.status, TaskStatus.done);
      expect(result.next, isNotNull);
      expect(result.next!.status, TaskStatus.todo);
      expect(result.next!.id, isNot(first.id));
      expect(result.next!.dueAt, DateTime.utc(2026, 11, 17, 17));
      expect(result.next!.recurrenceRule, 'FREQ=DAILY');
      expect(result.next!.recurrenceCount, 2);

      // Two rows in the database: the finished one and the next one.
      final List<Task> all = await tasks.watchAllWithStatus().first;
      expect(all, hasLength(2));
      expect(
        all.where((Task value) => value.status == TaskStatus.todo).single.id,
        result.next!.id,
      );
    });

    test('keeps the list, the priority and the reminders', () async {
      final Task first = await tasks.create(
        title: 'Standup',
        priority: TaskPriority.high,
        dueAt: DateTime.utc(2026, 11, 16, 8),
        recurrenceRule: 'FREQ=WEEKLY;BYDAY=MO,WE',
        reminders: <Duration>[const Duration(minutes: 10)],
      );

      final TaskCompletion result = await tasks.complete(
        first,
        now: DateTime.utc(2026, 11, 16, 9),
      );

      expect(result.next!.priority, first.priority);
      expect(result.next!.reminders, first.reminders);
      expect(result.next!.dueAt, DateTime.utc(2026, 11, 18, 8));
    });

    test('stops at the count of the rule', () async {
      final Task first = await repeating(rule: 'FREQ=DAILY;COUNT=2');
      final TaskCompletion result = await tasks.complete(
        first,
        now: DateTime.utc(2026, 11, 16, 18),
      );

      expect(result.next, isNotNull);
      // The series is over: the second occurrence is the last one.
      final TaskCompletion last = await tasks.complete(
        result.next!,
        now: DateTime.utc(2026, 11, 17, 18),
      );
      expect(last.next, isNull);
      expect(last.task.status, TaskStatus.done);
    });

    test('a task without a rule is only ticked', () async {
      final Task plain = await tasks.create(title: 'Once');
      final TaskCompletion result = await tasks.complete(plain);

      expect(result.next, isNull);
      expect(await tasks.watchAllWithStatus().first, hasLength(1));
    });

    test('a repeated task without a due date has no next one', () async {
      final Task undated = await tasks.create(
        title: 'Whenever',
        recurrenceRule: 'FREQ=DAILY',
      );
      final TaskCompletion result = await tasks.complete(undated);

      expect(result.task.status, TaskStatus.done);
      expect(result.next, isNull);
    });

    test('counting from the completion keeps a late task ahead', () async {
      // Due Monday, completed on Thursday.
      final Task first = await repeating(mode: RecurrenceMode.completion);
      final TaskCompletion result = await tasks.complete(
        first,
        now: DateTime(2026, 11, 19, 10).toUtc(),
      );

      // One day after the completion, not after the missed due date.
      expect(result.next!.dueAt, DateTime(2026, 11, 20, 10).toUtc());
    });

    test('un-ticking never creates a second series', () async {
      final Task first = await repeating();
      final TaskCompletion result = await tasks.complete(
        first,
        now: DateTime.utc(2026, 11, 16, 18),
      );

      await tasks.setStatus(result.task.id, TaskStatus.todo);

      expect(
        await tasks.watchAllWithStatus().first,
        hasLength(2),
        reason: 'the occurrence created by the completion stays',
      );
    });
  });

  group('recurrence columns', () {
    test('round-trip the rule, the mode and the occurrence count', () async {
      final Task created = await tasks.create(
        title: 'Pay rent',
        dueAt: DateTime.utc(2026, 11, 1, 9),
        recurrenceRule: 'FREQ=MONTHLY;INTERVAL=1;BYMONTHDAY=1',
        recurrenceMode: RecurrenceMode.completion,
      );

      final Task? read = await tasks.findById(created.id);
      expect(read!.recurrenceRule, created.recurrenceRule);
      expect(read.recurrenceMode, RecurrenceMode.completion);
      expect(read.recurrenceCount, 1);
      expect(read.rule, RecurrenceRule.parse(created.recurrenceRule));
    });

    test('updating can change the rule and drop it', () async {
      final Task created = await repeating();

      await tasks.update(created.id, recurrenceRule: 'FREQ=WEEKLY');
      expect(
        (await tasks.findById(created.id))!.recurrenceRule,
        'FREQ=WEEKLY',
      );

      await tasks.update(created.id, clearRecurrence: true);
      final Task cleared = (await tasks.findById(created.id))!;
      expect(cleared.recurrenceRule, isNull);
      expect(cleared.repeats, isFalse);
    });

    test('reminders survive a round trip through the JSON column', () async {
      final Task created = await tasks.create(
        title: 'Dentist',
        dueAt: DateTime.utc(2026, 11, 25, 14),
        reminders: <Duration>[
          Duration.zero,
          const Duration(hours: 2),
          const Duration(days: 1),
        ],
      );

      final Task? read = await tasks.findById(created.id);
      expect(read!.reminders, created.reminders);
    });
  });
}
