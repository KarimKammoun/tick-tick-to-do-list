import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids/id_generator.dart';
import '../domain/recurrence_rule.dart';
import '../domain/recurrence_schedule.dart';
import '../domain/task.dart';
import '../domain/task_completion.dart';
import '../domain/task_priority.dart';
import '../domain/task_status.dart';

/// Persistence of tasks and sub-tasks.
abstract interface class TaskRepository {
  /// Tasks of a list (Inbox when [listId] is `null`), pinned first.
  Stream<List<Task>> watchByList(String? listId);

  /// Every open task of the Inbox, of any date.
  Stream<List<Task>> watchInbox();

  /// Open tasks due before the end of [day] (local time).
  Stream<List<Task>> watchDueToday(DateTime day);

  /// Open tasks due between the start of [day] and the end of the 7th day that
  /// follows it, which is what the "Next 7 Days" view shows.
  Stream<List<Task>> watchNext7Days(DateTime day);

  /// Tasks of a list in any status, done ones last.
  Stream<List<Task>> watchCompleted();

  /// Every task that is not a sub-task and not deleted, open and done.
  ///
  /// Feeds the screens that classify globally rather than per list: the
  /// calendar dots, the Eisenhower quadrants and the focus picker.
  Stream<List<Task>> watchAllWithStatus();

  /// Watches a single task, so that an open detail page follows an edit.
  Stream<Task?> watchById(String id);

  /// Number of open tasks per list id, `null` key for the Inbox.
  Stream<Map<String?, int>> watchOpenCounts();

  /// Sub-tasks of a task.
  Stream<List<Task>> watchChildren(String parentId);

  Future<Task?> findById(String id);

  Future<Task> create({
    required String title,
    String? listId,
    String? parentId,
    String? sectionId,
    String? description,
    TaskPriority priority = TaskPriority.none,
    DateTime? dueAt,
    bool isAllDay = false,
    String? recurrenceRule,
    RecurrenceMode recurrenceMode = RecurrenceMode.due,
    int recurrenceCount = 1,
    List<Duration> reminders = const <Duration>[],
    int? estimatedMinutes,
    int? estimatedPomodoros,
  });

  Future<void> update(
    String id, {
    String? title,
    String? description,
    TaskPriority? priority,
    DateTime? dueAt,
    bool clearDueAt = false,
    bool? isAllDay,
    String? listId,
    bool clearList = false,
    String? sectionId,
    bool? isPinned,
    List<Duration>? reminders,
    String? recurrenceRule,
    bool clearRecurrence = false,
    RecurrenceMode? recurrenceMode,
    int? recurrenceCount,
    int? sortOrder,
  });

  /// Moves a task between statuses and keeps `completed_at` consistent.
  Future<void> setStatus(String id, TaskStatus status);

  /// Ticks a task and, when it repeats, creates its next occurrence in the
  /// same transaction so a crash cannot lose the series or duplicate it.
  ///
  /// Returns the task that was ticked and the next occurrence, `null` when the
  /// task does not repeat or its rule ran out of occurrences.
  Future<TaskCompletion> complete(Task task, {DateTime? now});

  /// Puts the task in a Kanban column; `null` sends it back to the default
  /// column. `updated_at` follows so the board reflects the move.
  Future<void> moveToSection(String id, String? sectionId);

  /// Writes an explicit display order, used when a card is dropped.
  Future<void> setSortOrder(String id, int sortOrder);

  /// Soft delete of a task and, in cascade, of its sub-tasks.
  Future<void> delete(String id);

  Future<void> attachTag(String taskId, String tagId);

  Future<void> detachTag(String taskId, String tagId);

  Future<List<String>> tagIdsOf(String taskId);
}

/// Drift implementation of [TaskRepository].
class DriftTaskRepository implements TaskRepository {
  DriftTaskRepository(this._db, {IdGenerator? idGenerator})
    : _ids = idGenerator ?? UuidGenerator();

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Stream<List<Task>> watchByList(String? listId) {
    final Selectable<TaskRow> query = _db.select(_db.tasks)
      ..where(($TasksTable row) {
        final Expression<bool> alive = row.deletedAt.isNull();
        final Expression<bool> inList = listId == null
            ? row.listId.isNull()
            : row.listId.equals(listId);
        return alive & inList & row.parentId.isNull();
      })
      ..orderBy(<OrderClauseGenerator<$TasksTable>>[
        ($TasksTable row) => OrderingTerm.desc(row.isPinned),
        ($TasksTable row) => OrderingTerm.asc(row.sortOrder),
        ($TasksTable row) => OrderingTerm.desc(row.updatedAt),
      ]);
    return query.watch().map(
      (List<TaskRow> rows) => rows.map(Task.fromRow).toList(growable: false),
    );
  }

  /// Shared body of the smart views: alive, not a sub-task, and filtered by
  /// [predicate]. Ordering matches [watchByList] so a task does not jump
  /// around when it moves from one view to another.
  Stream<List<Task>> _watch(
    Expression<bool> Function($TasksTable row) predicate, {
    bool includeDone = false,
  }) {
    final SimpleSelectStatement<$TasksTable, TaskRow> query =
        _db.select(_db.tasks)..where(($TasksTable row) {
          final Expression<bool> scope = includeDone
              ? const Constant<bool>(true)
              : row.status.equals(TaskStatus.todo.name);
          return row.deletedAt.isNull() &
              row.parentId.isNull() &
              scope &
              predicate(row);
        });
    query.orderBy(<OrderClauseGenerator<$TasksTable>>[
      ($TasksTable row) => OrderingTerm.desc(row.isPinned),
      ($TasksTable row) => OrderingTerm.asc(row.sortOrder),
      ($TasksTable row) => OrderingTerm.asc(row.dueAt),
      ($TasksTable row) => OrderingTerm.desc(row.updatedAt),
    ]);
    return query.watch().map(
      (List<TaskRow> rows) => rows.map(Task.fromRow).toList(growable: false),
    );
  }

  /// Bounds of a local day, converted to UTC because that is how the dates are
  /// stored.
  static (DateTime, DateTime) _dayBounds(DateTime day) {
    final DateTime start = DateTime(day.year, day.month, day.day);
    final DateTime end = start.add(const Duration(days: 1));
    return (start.toUtc(), end.toUtc());
  }

  @override
  Stream<List<Task>> watchInbox() {
    return _watch(($TasksTable row) => row.listId.isNull());
  }

  @override
  Stream<List<Task>> watchDueToday(DateTime day) {
    final (DateTime start, DateTime end) = _dayBounds(day);
    return _watch(
      ($TasksTable row) =>
          row.dueAt.isBiggerOrEqualValue(start) &
          row.dueAt.isSmallerThanValue(end),
    );
  }

  @override
  Stream<List<Task>> watchNext7Days(DateTime day) {
    final (DateTime start, DateTime _) = _dayBounds(day);
    final DateTime end = start.add(const Duration(days: 7));
    return _watch(
      ($TasksTable row) =>
          row.dueAt.isBiggerOrEqualValue(start) &
          row.dueAt.isSmallerThanValue(end),
    );
  }

  @override
  Stream<List<Task>> watchCompleted() {
    return _watch(
      ($TasksTable row) => row.status.equals(TaskStatus.done.name),
      includeDone: true,
    );
  }

  @override
  Stream<List<Task>> watchAllWithStatus() {
    return _watch(
      ($TasksTable row) => const Constant<bool>(true),
      includeDone: true,
    );
  }

  @override
  Stream<Task?> watchById(String id) {
    return (_db.select(_db.tasks)
          ..where(($TasksTable row) => row.id.equals(id)))
        .watchSingleOrNull()
        .map((TaskRow? row) => row == null ? null : Task.fromRow(row));
  }

  @override
  Stream<Map<String?, int>> watchOpenCounts() {
    final Selectable<TaskRow> query = _db.select(_db.tasks)
      ..where(
        ($TasksTable row) =>
            row.deletedAt.isNull() &
            row.parentId.isNull() &
            row.status.equals(TaskStatus.todo.name),
      );
    return query.watch().map((List<TaskRow> rows) {
      final Map<String?, int> counts = <String?, int>{};
      for (final TaskRow row in rows) {
        counts[row.listId] = (counts[row.listId] ?? 0) + 1;
      }
      return counts;
    });
  }

  @override
  Stream<List<Task>> watchChildren(String parentId) {
    final Selectable<TaskRow> query = _db.select(_db.tasks)
      ..where(
        ($TasksTable row) =>
            row.deletedAt.isNull() & row.parentId.equals(parentId),
      )
      ..orderBy(<OrderClauseGenerator<$TasksTable>>[
        ($TasksTable row) => OrderingTerm.asc(row.sortOrder),
      ]);
    return query.watch().map(
      (List<TaskRow> rows) => rows.map(Task.fromRow).toList(growable: false),
    );
  }

  @override
  Future<Task?> findById(String id) async {
    final TaskRow? row = await (_db.select(
      _db.tasks,
    )..where(($TasksTable row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : Task.fromRow(row);
  }

  @override
  Future<Task> create({
    required String title,
    String? listId,
    String? parentId,
    String? sectionId,
    String? description,
    TaskPriority priority = TaskPriority.none,
    DateTime? dueAt,
    bool isAllDay = false,
    String? recurrenceRule,
    RecurrenceMode recurrenceMode = RecurrenceMode.due,
    int recurrenceCount = 1,
    List<Duration> reminders = const <Duration>[],
    int? estimatedMinutes,
    int? estimatedPomodoros,
  }) async {
    final String id = _ids.next();
    final DateTime now = DateTime.now().toUtc();
    final int nextOrder = await _nextSortOrder(listId);
    await _db
        .into(_db.tasks)
        .insert(
          TasksCompanion.insert(
            id: id,
            title: title,
            listId: Value<String?>(listId),
            parentId: Value<String?>(parentId),
            sectionId: sectionId == null
                ? const Value<String?>.absent()
                : Value<String?>(sectionId),
            description: Value<String>(description ?? ''),
            priority: Value<int>(priority.value),
            dueAt: Value<DateTime?>(dueAt?.toUtc()),
            isAllDay: Value<bool>(isAllDay),
            recurrenceRule: Value<String?>(recurrenceRule),
            recurrenceMode: Value<String>(recurrenceMode.name),
            recurrenceCount: Value<int>(recurrenceCount),
            reminders: Value<String>(TaskReminders.encode(reminders)),
            sortOrder: Value<int>(nextOrder),
            estimatedMinutes: Value<int>(estimatedMinutes ?? 0),
            estimatedPomodoros: Value<int>(estimatedPomodoros ?? 0),
            updatedAt: Value<DateTime>(now),
            createdAt: Value<DateTime>(now),
          ),
        );
    return Task(
      id: id,
      title: title,
      listId: listId,
      parentId: parentId,
      sectionId: sectionId,
      description: description ?? '',
      priority: priority,
      dueAt: dueAt?.toUtc(),
      isAllDay: isAllDay,
      recurrenceRule: recurrenceRule,
      recurrenceMode: recurrenceMode,
      recurrenceCount: recurrenceCount,
      reminders: reminders,
      sortOrder: nextOrder,
      estimatedMinutes: estimatedMinutes ?? 0,
      estimatedPomodoros: estimatedPomodoros ?? 0,
      updatedAt: now,
    );
  }

  @override
  Future<void> update(
    String id, {
    String? title,
    String? description,
    TaskPriority? priority,
    DateTime? dueAt,
    bool clearDueAt = false,
    bool? isAllDay,
    String? listId,
    bool clearList = false,
    String? sectionId,
    bool? isPinned,
    List<Duration>? reminders,
    String? recurrenceRule,
    bool clearRecurrence = false,
    RecurrenceMode? recurrenceMode,
    int? recurrenceCount,
    int? sortOrder,
  }) async {
    await (_db.update(
      _db.tasks,
    )..where(($TasksTable row) => row.id.equals(id))).write(
      TasksCompanion(
        title: title == null
            ? const Value<String>.absent()
            : Value<String>(title),
        description: description == null
            ? const Value<String>.absent()
            : Value<String>(description),
        priority: priority == null
            ? const Value<int>.absent()
            : Value<int>(priority.value),
        dueAt: clearDueAt
            ? const Value<DateTime?>(null)
            : (dueAt == null
                  ? const Value<DateTime?>.absent()
                  : Value<DateTime?>(dueAt.toUtc())),
        isAllDay: isAllDay == null
            ? const Value<bool>.absent()
            : Value<bool>(isAllDay),
        listId: clearList
            ? const Value<String?>(null)
            : (listId == null
                  ? const Value<String?>.absent()
                  : Value<String?>(listId)),
        sectionId: sectionId == null
            ? const Value<String?>.absent()
            : Value<String?>(sectionId),
        isPinned: isPinned == null
            ? const Value<bool>.absent()
            : Value<bool>(isPinned),
        reminders: reminders == null
            ? const Value<String>.absent()
            : Value<String>(TaskReminders.encode(reminders)),
        recurrenceRule: clearRecurrence
            ? const Value<String?>(null)
            : (recurrenceRule == null
                  ? const Value<String?>.absent()
                  : Value<String?>(recurrenceRule)),
        recurrenceMode: recurrenceMode == null
            ? const Value<String>.absent()
            : Value<String>(recurrenceMode.name),
        recurrenceCount: recurrenceCount == null
            ? const Value<int>.absent()
            : Value<int>(recurrenceCount),
        sortOrder: sortOrder == null
            ? const Value<int>.absent()
            : Value<int>(sortOrder),
        updatedAt: Value<DateTime>(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Future<void> setStatus(String id, TaskStatus status) async {
    await _writeStatus(id, status, DateTime.now().toUtc());
  }

  @override
  Future<TaskCompletion> complete(Task task, {DateTime? now}) async {
    final DateTime completedAt = (now ?? DateTime.now()).toUtc();
    return _db.transaction(() async {
      await _writeStatus(task.id, TaskStatus.done, completedAt);
      final Task done = task.copyWith(
        status: TaskStatus.done,
        completedAt: completedAt,
      );

      final RecurrenceRule? rule = task.rule;
      final DateTime? due = task.dueAt;
      if (rule == null || due == null) {
        return TaskCompletion(task: done);
      }

      final DateTime basis = task.recurrenceMode == RecurrenceMode.completion
          ? completedAt.toLocal()
          : due.toLocal();
      // A row written before the column existed counts as the first
      // occurrence, so a series always has at least one.
      final int occurrences = task.recurrenceCount < 1
          ? 1
          : task.recurrenceCount;
      final DateTime? nextDue = RecurrenceSchedule.nextAfter(
        basis,
        rule,
        occurrencesSoFar: occurrences,
      );
      if (nextDue == null) {
        return TaskCompletion(task: done);
      }

      final String nextId = _ids.next();
      final int nextOrder = await _nextSortOrder(task.listId);
      await _db
          .into(_db.tasks)
          .insert(
            TasksCompanion.insert(
              id: nextId,
              title: task.title,
              listId: Value<String?>(task.listId),
              parentId: Value<String?>(task.parentId),
              description: Value<String>(task.description),
              priority: Value<int>(task.priority.value),
              dueAt: Value<DateTime?>(nextDue.toUtc()),
              isAllDay: Value<bool>(task.isAllDay),
              timeZone: Value<String?>(task.timeZone),
              recurrenceRule: Value<String?>(task.recurrenceRule),
              recurrenceMode: Value<String>(task.recurrenceMode.name),
              recurrenceCount: Value<int>(occurrences + 1),
              reminders: Value<String>(TaskReminders.encode(task.reminders)),
              sortOrder: Value<int>(nextOrder),
              estimatedMinutes: Value<int>(task.estimatedMinutes),
              estimatedPomodoros: Value<int>(task.estimatedPomodoros),
              updatedAt: Value<DateTime>(completedAt),
            ),
          );

      return TaskCompletion(
        task: done,
        next: Task(
          id: nextId,
          listId: task.listId,
          parentId: task.parentId,
          sectionId: task.sectionId,
          title: task.title,
          description: task.description,
          priority: task.priority,
          dueAt: nextDue.toUtc(),
          isAllDay: task.isAllDay,
          timeZone: task.timeZone,
          recurrenceRule: task.recurrenceRule,
          recurrenceMode: task.recurrenceMode,
          recurrenceCount: occurrences + 1,
          reminders: task.reminders,
          sortOrder: nextOrder,
          estimatedMinutes: task.estimatedMinutes,
          estimatedPomodoros: task.estimatedPomodoros,
          updatedAt: completedAt,
        ),
      );
    });
  }

  /// Single write of the status columns, shared by [setStatus] and [complete]
  /// so that `completed_at` is stamped the same way in both paths.
  Future<void> _writeStatus(
    String id,
    TaskStatus status,
    DateTime now,
  ) async {
    await (_db.update(
      _db.tasks,
    )..where(($TasksTable row) => row.id.equals(id))).write(
      TasksCompanion(
        status: Value<String>(status.name),
        completedAt: status == TaskStatus.done
            ? Value<DateTime?>(now)
            : const Value<DateTime?>(null),
        updatedAt: Value<DateTime>(now),
      ),
    );
  }

  @override
  Future<void> moveToSection(String id, String? sectionId) async {
    final DateTime now = DateTime.now().toUtc();
    await (_db.update(
      _db.tasks,
    )..where(($TasksTable row) => row.id.equals(id))).write(
      TasksCompanion(
        sectionId: Value<String?>(sectionId),
        updatedAt: Value<DateTime>(now),
      ),
    );
  }

  @override
  Future<void> setSortOrder(String id, int sortOrder) async {
    await (_db.update(
      _db.tasks,
    )..where(($TasksTable row) => row.id.equals(id))).write(
      TasksCompanion(
        sortOrder: Value<int>(sortOrder),
        updatedAt: Value<DateTime>(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Future<void> delete(String id) async {
    final DateTime now = DateTime.now().toUtc();
    final TasksCompanion tombstone = TasksCompanion(
      deletedAt: Value<DateTime>(now),
      updatedAt: Value<DateTime>(now),
    );
    await (_db.update(
      _db.tasks,
    )..where(($TasksTable row) => row.parentId.equals(id))).write(tombstone);
    await (_db.update(
      _db.tasks,
    )..where(($TasksTable row) => row.id.equals(id))).write(tombstone);
  }

  @override
  Future<void> attachTag(String taskId, String tagId) async {
    await _db
        .into(_db.taskTags)
        .insertOnConflictUpdate(
          TaskTagsCompanion.insert(taskId: taskId, tagId: tagId),
        );
  }

  @override
  Future<void> detachTag(String taskId, String tagId) async {
    await (_db.delete(_db.taskTags)..where(
          ($TaskTagsTable row) =>
              row.taskId.equals(taskId) & row.tagId.equals(tagId),
        ))
        .go();
  }

  @override
  Future<List<String>> tagIdsOf(String taskId) async {
    final List<TaskTag> links = await (_db.select(
      _db.taskTags,
    )..where(($TaskTagsTable row) => row.taskId.equals(taskId))).get();
    return links.map((TaskTag link) => link.tagId).toList(growable: false);
  }

  Future<int> _nextSortOrder(String? listId) async {
    final List<TaskRow> rows = await _db.select(_db.tasks).get();
    int highest = 0;
    for (final TaskRow row in rows) {
      if (row.listId == listId && row.sortOrder > highest) {
        highest = row.sortOrder;
      }
    }
    return highest + 1;
  }
}
