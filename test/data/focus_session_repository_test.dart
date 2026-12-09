import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/database/app_database.dart';
import 'package:taskflow/features/focus/data/focus_session_repository.dart';
import 'package:taskflow/features/focus/domain/focus_session.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

import 'test_database.dart';

void main() {
  late AppDatabase database;
  late DriftFocusSessionRepository sessions;
  late DriftTaskRepository tasks;

  setUp(() {
    database = openTestDatabase();
    sessions = DriftFocusSessionRepository(database);
    tasks = DriftTaskRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> record({
    String kind = 'pomodoro',
    int seconds = 1500,
    String? taskId,
    DateTime? startedAt,
  }) {
    final DateTime start = startedAt ?? DateTime(2026, 11, 25, 9);
    return sessions.add(
      kind: kind,
      startedAt: start,
      endedAt: start.add(Duration(seconds: seconds)),
      seconds: seconds,
      taskId: taskId,
    );
  }

  group('DriftFocusSessionRepository', () {
    test('records a session with its duration and its kind', () async {
      await record();

      final List<FocusSession> stored = await sessions.watchAll().first;
      expect(stored, hasLength(1));
      expect(stored.single.seconds, 1500);
      expect(stored.single.kind, 'pomodoro');
      expect(stored.single.duration, const Duration(minutes: 25));
    });

    test('returns the sessions most recent first', () async {
      await record(startedAt: DateTime(2026, 11, 24, 18));
      await record(startedAt: DateTime(2026, 11, 25, 9));

      final List<FocusSession> stored = await sessions.watchAll().first;
      expect(
        stored.map((FocusSession value) => value.startedAt.day),
        <int>[25, 24],
      );
    });

    test('resolves the title of the task it was attached to', () async {
      final Task task = await tasks.create(title: 'Write the report');
      await record(taskId: task.id);

      final List<FocusSession> stored = await sessions.watchAll().first;
      expect(stored.single.taskTitle, 'Write the report');
      expect(stored.single.taskId, task.id);
    });

    test('keeps a session whose task was deleted', () async {
      final Task task = await tasks.create(title: 'Temporary');
      await record(taskId: task.id);
      await tasks.delete(task.id);

      final List<FocusSession> stored = await sessions.watchAll().first;
      expect(stored, hasLength(1));
      expect(stored.single.seconds, 1500);
    });

    test('deleting a session hides it from the record', () async {
      await record();
      final String id = (await sessions.watchAll().first).single.id;

      await sessions.delete(id);

      expect(await sessions.watchAll().first, isEmpty);
    });
  });
}
