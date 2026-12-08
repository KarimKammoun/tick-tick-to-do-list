// TEMPORARY diagnostic file. It re-runs the failing assertions and prints the
// observed values as `::error::` lines, so that the runner turns them into
// GitHub check-run annotations (the raw job log is not reachable from here).
// Delete this file once the failures are understood.
import 'package:drift/drift.dart' show QueryRow;
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/database/app_database.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/domain/task_priority.dart';

import 'data/test_database.dart';

void annotate(String title, Object? payload) {
  final String text = payload.toString().replaceAll(RegExp(r'[\r\n]+'), ' | ');
  final String safe = text
      .replaceAll('%', '%25')
      .replaceAll('\r', '%0D')
      .replaceAll('\n', '%0A');
  // ignore: avoid_print
  print('::error title=$title::$safe');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('diag: priority and due date round trip', () async {
    final AppDatabase database = openTestDatabase();
    addTearDown(database.close);
    final DriftTaskRepository tasks = DriftTaskRepository(database);

    final DateTime due = DateTime.utc(2026, 3, 1, 9);
    final Task created = await tasks.create(
      title: 'Call the bank',
      priority: TaskPriority.high,
      dueAt: due,
      reminders: const <Duration>[Duration.zero, Duration(minutes: 30)],
      recurrenceRule: 'FREQ=WEEKLY;BYDAY=MO',
    );
    final List<QueryRow> raw = await database
        .customSelect(
          'SELECT priority, due_at, reminders FROM tasks',
        )
        .get();
    final Task? row = await tasks.findById(created.id);

    annotate(
      'RAW',
      raw.map((QueryRow r) => r.data.toString()).join(' ;; '),
    );
    annotate(
      'CREATED',
      'priority=${created.priority.name} due=${created.dueAt} '
          'isUtc=${created.dueAt?.isUtc} reminders=${created.reminders} '
          'recurrence=${created.recurrenceRule}',
    );
    annotate(
      'RELOADED',
      'priority=${row?.priority.name} due=${row?.dueAt} '
          'isUtc=${row?.dueAt?.isUtc} reminders=${row?.reminders} '
          'recurrence=${row?.recurrenceRule}',
    );
    annotate('DUE_EQUALS', '${row?.dueAt == due}');
    const List<Duration> expected = <Duration>[
      Duration.zero,
      Duration(minutes: 30),
    ];
    annotate(
      'REMINDERS_EQUALS',
      '${row?.reminders.toString() == expected.toString()}',
    );
  });

  test('diag: update refreshes updated_at', () async {
    final AppDatabase database = openTestDatabase();
    addTearDown(database.close);
    final DriftTaskRepository tasks = DriftTaskRepository(database);

    final Task created = await tasks.create(title: 'Draft');
    await Future<void>.delayed(const Duration(milliseconds: 2));
    await tasks.update(
      created.id,
      title: 'Final',
      priority: TaskPriority.medium,
    );
    final Task? stored = await tasks.findById(created.id);

    annotate(
      'UPDATED',
      'title=${stored?.title} priority=${stored?.priority.name} '
          'created=${created.updatedAt} stored=${stored?.updatedAt}',
    );
    annotate(
      'UPDATED_AT_MONOTONIC',
      '${stored!.updatedAt!.isAfter(created.updatedAt!)}',
    );
  });
}
