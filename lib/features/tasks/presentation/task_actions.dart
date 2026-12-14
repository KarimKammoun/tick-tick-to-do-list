import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/task_providers.dart';
import '../data/task_repository.dart';
import '../domain/recurrence_rule.dart';
import '../domain/task.dart';
import '../domain/task_completion.dart';
import '../domain/task_priority.dart';
import '../domain/task_status.dart';

/// Write operations on tasks, so that the widgets never touch the repository
/// directly and every mutation goes through the same path.
///
/// Kept as a Riverpod `Notifier` rather than a free function: the detail page
/// and the list can both call it, and it can be overridden in tests.
class TaskActions extends Notifier<void> {
  @override
  void build() {}

  TaskRepository get _repository => ref.read(taskRepositoryProvider);

  Future<Task> create({
    required String title,
    String? listId,
    String? description,
    TaskPriority priority = TaskPriority.none,
    DateTime? dueAt,
    bool isAllDay = false,
    String? parentId,
    String? recurrenceRule,
    RecurrenceMode recurrenceMode = RecurrenceMode.due,
  }) {
    return _repository.create(
      title: title,
      listId: listId,
      parentId: parentId,
      description: description,
      priority: priority,
      dueAt: dueAt,
      isAllDay: isAllDay,
      recurrenceRule: recurrenceRule,
      recurrenceMode: recurrenceMode,
    );
  }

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
    String? recurrenceRule,
    bool clearRecurrence = false,
    RecurrenceMode? recurrenceMode,
    List<Duration>? reminders,
  }) {
    return _repository.update(
      id,
      title: title,
      description: description,
      priority: priority,
      dueAt: dueAt,
      clearDueAt: clearDueAt,
      isAllDay: isAllDay,
      listId: listId,
      clearList: clearList,
      recurrenceRule: recurrenceRule,
      clearRecurrence: clearRecurrence,
      recurrenceMode: recurrenceMode,
      reminders: reminders,
    );
  }

  /// Ticks a task, or un-ticks it.
  ///
  /// Ticking a repeated task also creates its next occurrence, in the same
  /// transaction: the views get both rows so they can say so, and un-ticking
  /// never spawns a second series.
  Future<TaskCompletion> toggle(Task task) async {
    if (task.status == TaskStatus.done || !task.repeats) {
      await _repository.setStatus(
        task.id,
        task.status == TaskStatus.done ? TaskStatus.todo : TaskStatus.done,
      );
      return TaskCompletion(task: task);
    }
    return _repository.complete(task);
  }

  Future<void> delete(String id) => _repository.delete(id);

  /// Drops a card into another Kanban column.
  Future<void> moveToSection(Task task, String? sectionId) {
    if (task.sectionId == sectionId) {
      return Future<void>.value();
    }
    return _repository.moveToSection(task.id, sectionId);
  }

  /// Persists the order chosen when a card is dropped between two others.
  Future<void> reorder(Task task, int sortOrder) {
    if (task.sortOrder == sortOrder) {
      return Future<void>.value();
    }
    return _repository.setSortOrder(task.id, sortOrder);
  }

  Future<void> setPinned(String id, bool isPinned) {
    return _repository.update(id, isPinned: isPinned);
  }
}

final NotifierProvider<TaskActions, void> taskActionsProvider =
    NotifierProvider<TaskActions, void>(TaskActions.new);
