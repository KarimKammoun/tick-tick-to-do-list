import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/task_providers.dart';
import '../data/task_repository.dart';
import '../domain/task.dart';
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
  }) {
    return _repository.create(
      title: title,
      listId: listId,
      parentId: parentId,
      description: description,
      priority: priority,
      dueAt: dueAt,
      isAllDay: isAllDay,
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
    );
  }

  /// Ticks a task, or un-ticks it. `setStatus` keeps `completed_at` in sync, so
  /// the view does not have to.
  Future<void> toggle(Task task) {
    return _repository.setStatus(
      task.id,
      task.status == TaskStatus.done ? TaskStatus.todo : TaskStatus.done,
    );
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
