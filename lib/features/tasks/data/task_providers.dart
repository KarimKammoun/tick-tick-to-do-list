import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../domain/task.dart';
import '../domain/task_status.dart';
import 'task_repository.dart';

final Provider<TaskRepository> taskRepositoryProvider =
    Provider<TaskRepository>((Ref ref) {
      return DriftTaskRepository(ref.watch(appDatabaseProvider));
    });

/// Family argument: the list id, `null` for the Inbox.
final StreamProviderFamily<List<Task>, String?> tasksByListProvider =
    StreamProvider.family<List<Task>, String?>((Ref ref, String? listId) {
      return ref.watch(taskRepositoryProvider).watchByList(listId);
    });

/// Everything sitting in the Inbox, whatever its due date.
final StreamProvider<List<Task>> inboxTasksProvider =
    StreamProvider<List<Task>>(
      (Ref ref) => ref.watch(taskRepositoryProvider).watchInbox(),
    );

final StreamProvider<List<Task>> todayTasksProvider =
    StreamProvider<List<Task>>(
      (Ref ref) =>
          ref.watch(taskRepositoryProvider).watchDueToday(DateTime.now()),
    );

final StreamProvider<List<Task>> next7DaysTasksProvider =
    StreamProvider<List<Task>>(
      (Ref ref) =>
          ref.watch(taskRepositoryProvider).watchNext7Days(DateTime.now()),
    );

final StreamProvider<List<Task>> completedTasksProvider =
    StreamProvider<List<Task>>(
      (Ref ref) => ref.watch(taskRepositoryProvider).watchCompleted(),
    );

/// Every task, open and done: the calendar, the matrix and the focus picker
/// classify globally, not per list.
final StreamProvider<List<Task>> allTasksProvider = StreamProvider<List<Task>>(
  (Ref ref) => ref.watch(taskRepositoryProvider).watchAllWithStatus(),
);

/// Number of open tasks per list (`null` = Inbox), used by the sidebar badges.
final StreamProvider<Map<String?, int>> openTaskCountsProvider =
    StreamProvider<Map<String?, int>>(
      (Ref ref) => ref.watch(taskRepositoryProvider).watchOpenCounts(),
    );

/// A single task, so that the detail page follows an edit made elsewhere.
final StreamProviderFamily<Task?, String> taskByIdProvider =
    StreamProvider.family<Task?, String>((Ref ref, String id) {
      return ref.watch(taskRepositoryProvider).watchById(id);
    });

final StreamProviderFamily<List<Task>, String> subTasksProvider =
    StreamProvider.family<List<Task>, String>((Ref ref, String parentId) {
      return ref.watch(taskRepositoryProvider).watchChildren(parentId);
    });

/// Tasks of the given list, one sub-list per status, so a screen can show the
/// open tasks and the completed ones separately without re-querying.
typedef TasksByStatus = ({List<Task> open, List<Task> done});

final ProviderFamily<TasksByStatus, List<Task>> splitByStatusProvider =
    Provider.family<TasksByStatus, List<Task>>((Ref ref, List<Task> tasks) {
      final List<Task> open = <Task>[];
      final List<Task> done = <Task>[];
      for (final Task task in tasks) {
        (task.status == TaskStatus.done ? done : open).add(task);
      }
      return (open: open, done: done);
    });
