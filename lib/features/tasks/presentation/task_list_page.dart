import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/localization/localization_providers.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../shared/presentation/widgets/add_task_button.dart';
import '../../../shared/presentation/widgets/page_scaffold.dart';
import '../../../shared/presentation/widgets/task_tile.dart';
import '../../board/presentation/widgets/board_view.dart';
import '../../lists/data/list_providers.dart';
import '../../lists/domain/task_list.dart';
import '../data/task_providers.dart';
import '../domain/smart_view.dart';
import '../domain/task.dart';
import '../domain/task_status.dart';
import 'task_dates.dart';
import 'task_toggle_action.dart';
import 'widgets/task_form_sheet.dart';

/// Task list page, both mobile and inside the desktop content column
/// (Annexes A.5 and C.5).
///
/// The list of the current view is resolved first, then split in two groups:
/// open tasks and completed ones, the latter collapsed under a small header.
class TaskListPage extends ConsumerStatefulWidget {
  const TaskListPage({this.listId, this.smartView = SmartView.all, super.key});

  /// Identifier of the displayed list; `null` means the Inbox.
  final String? listId;

  /// Predefined view when the page is not opened on a list.
  final SmartView smartView;

  @override
  ConsumerState<TaskListPage> createState() => _TaskListPageState();
}

class _TaskListPageState extends ConsumerState<TaskListPage> {
  /// `null` until the user picks a view: the list's own default view (spec
  /// 5.8) then decides, so a list created with a board default opens as a
  /// board.
  bool? _showBoard;

  String? get listId => widget.listId;

  SmartView get smartView => widget.smartView;

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Task>> asyncTasks = _watchTasks(ref);
    final List<TaskList> lists =
        ref.watch(listsProvider).value ?? const <TaskList>[];
    final TaskList? currentList = _currentList(lists);
    final bool isBoard = _showBoard ?? _defaultsToBoard(currentList);

    return PageScaffold(
      title: _title(context, lists),
      actions: <Widget>[
        if (currentList != null)
          IconButton(
            onPressed: () => setState(() => _showBoard = !isBoard),
            icon: Icon(
              isBoard ? Icons.view_list_outlined : Icons.view_kanban_outlined,
            ),
            tooltip: isBoard ? context.l10n.viewList : context.l10n.viewBoard,
          ),
        IconButton(
          onPressed: () => context.go(AppRoutes.settings),
          icon: const Icon(Icons.settings_outlined),
          tooltip: context.l10n.navSettings,
        ),
      ],
      floatingActionButton: AddTaskButton(
        onPressed: () =>
            TaskFormSheet.show(context, initialListId: _targetListId),
      ),
      body: asyncTasks.when(
        loading: () => const SizedBox.shrink(),
        error: (Object error, StackTrace stack) =>
            EmptyStateView(message: context.l10n.errorGeneric),
        data: (List<Task> tasks) {
          if (isBoard) {
            return BoardView(
              listId: listId,
              tasks: tasks,
              listColor: currentList?.color ?? context.colors.accentedColor,
            );
          }
          if (tasks.isEmpty) {
            return EmptyStateView(
              icon: Icons.playlist_add_check,
              message: context.l10n.emptyTasksBody,
            );
          }
          return _TaskListBody(tasks: tasks, listNames: _namesById(lists));
        },
      ),
    );
  }

  /// List the new task goes to: the one being displayed, otherwise the Inbox,
  /// which is what `null` means.
  String? get _targetListId => listId;

  AsyncValue<List<Task>> _watchTasks(WidgetRef ref) {
    if (listId != null) {
      return ref.watch(tasksByListProvider(listId));
    }
    return switch (smartView) {
      SmartView.today => ref.watch(todayTasksProvider),
      SmartView.next7Days => ref.watch(next7DaysTasksProvider),
      SmartView.completed => ref.watch(completedTasksProvider),
      SmartView.inbox => ref.watch(inboxTasksProvider),
      SmartView.all => ref.watch(tasksByListProvider(null)),
    };
  }

  /// The list itself when the page shows one; the Inbox has no name of its own
  /// and the smart views have their own titles.
  TaskList? _currentList(List<TaskList> lists) {
    final String? wanted = listId;
    if (wanted == null) {
      return null;
    }
    for (final TaskList list in lists) {
      if (list.id == wanted) {
        return list;
      }
    }
    return null;
  }

  static bool _defaultsToBoard(TaskList? list) {
    return list != null && list.defaultView == ListDefaultView.kanban;
  }

  String _title(BuildContext context, List<TaskList> lists) {
    return switch (smartView) {
      SmartView.today => context.l10n.pageTodayTitle,
      SmartView.next7Days => context.l10n.pageNext7DaysTitle,
      SmartView.completed => context.l10n.pageCompletedTitle,
      SmartView.inbox => context.l10n.pageInboxTitle,
      SmartView.all => _currentList(lists)?.name ?? context.l10n.pageTasksTitle,
    };
  }

  static Map<String, String> _namesById(List<TaskList> lists) {
    return <String, String>{
      for (final TaskList list in lists) list.id: list.name,
    };
  }
}

class _TaskListBody extends ConsumerWidget {
  const _TaskListBody({required this.tasks, required this.listNames});

  final List<Task> tasks;

  /// Used by the meta line to show which list a task belongs to, as on the
  /// "Today" mock-up where the list name sits next to the date.
  final Map<String, String> listNames;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<Task> open = <Task>[];
    final List<Task> done = <Task>[];
    for (final Task task in tasks) {
      (task.status == TaskStatus.done ? done : open).add(task);
    }

    return ListView(
      padding: AppSpacing.screenPadding,
      children: <Widget>[
        if (open.isEmpty && done.isEmpty)
          EmptyStateView(message: context.l10n.emptyTasksBody)
        else if (open.isNotEmpty)
          // One card per group of rows, as on the Android mock-up where the
          // tasks of a list share a single white card.
          _TaskGroup(tasks: open, listNames: listNames),
        if (done.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          Padding(
            padding: const EdgeInsets.only(
              left: AppSpacing.sm,
              bottom: AppSpacing.sm,
            ),
            child: Text(
              context.l10n.completedSection,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: context.colors.textSecondary,
              ),
            ),
          ),
          _TaskGroup(tasks: done, listNames: listNames),
        ],
      ],
    );
  }
}

/// Rounded card holding a run of task rows separated by thin dividers.
class _TaskGroup extends ConsumerWidget {
  const _TaskGroup({required this.tasks, required this.listNames});

  final List<Task> tasks;
  final Map<String, String> listNames;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Material(
      color: context.colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: <Widget>[
          for (int index = 0; index < tasks.length; index++) ...<Widget>[
            if (index > 0)
              Divider(
                height: 1,
                indent: AppSpacing.xl + AppSpacing.md,
                color: context.colors.divider,
              ),
            _TaskRow(task: tasks[index], listNames: listNames),
          ],
        ],
      ),
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({required this.task, required this.listNames});

  final Task task;
  final Map<String, String> listNames;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? listName = task.listId == null
        ? null
        : listNames[task.listId];

    return TaskTile(
      task: task,
      isOverdue: TaskDates.isOverdue(task.dueAt),
      onToggle: () => TaskToggleAction.run(context, ref, task),
      onTap: () => context.go(AppRoutes.task(task.id)),
      subtitle: _Meta(task: task, listName: listName),
    );
  }
}

/// Meta line under the title: "25 Nov. · daily · 18:00", built from the theme
/// colours only, in the order the mock-ups use (repetition, date, list, time).
class _Meta extends StatelessWidget {
  const _Meta({required this.task, this.listName});

  final Task task;
  final String? listName;

  @override
  Widget build(BuildContext context) {
    final List<String> parts = <String>[
      if (task.recurrenceRule != null)
        TaskDates.recurrence(context, task.recurrenceRule!),
      if (task.dueAt != null) TaskDates.label(context, task.dueAt!),
      if (listName != null) listName!,
      if (task.dueAt != null && !task.isAllDay)
        TaskDates.time(context, task.dueAt!, task.isAllDay) ?? '',
    ];
    if (parts.isEmpty) {
      return const SizedBox.shrink();
    }
    return Text(parts.join(' · '));
  }
}
