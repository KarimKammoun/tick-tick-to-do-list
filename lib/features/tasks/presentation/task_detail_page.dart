import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/localization/localization_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../shared/presentation/widgets/page_scaffold.dart';
import '../../../shared/presentation/widgets/task_checkbox.dart';
import '../../lists/data/list_providers.dart';
import '../../lists/domain/task_list.dart';
import '../data/task_providers.dart';
import '../domain/task.dart';
import '../domain/task_status.dart';
import 'task_actions.dart';
import 'task_dates.dart';
import 'widgets/priority_selector.dart';
import 'widgets/task_form_sheet.dart';

/// Task detail (Annexe B.1 for the mobile sheet, Annexe C.8 for the desktop
/// panel): title, notes, priority, due date, sub-tasks and metadata.
///
/// The page watches `taskByIdProvider`, so ticking a sub-task or renaming the
/// task from another view updates it without a manual refresh.
class TaskDetailPage extends ConsumerWidget {
  const TaskDetailPage({required this.taskId, super.key});

  final String? taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final String? id = taskId;
    if (id == null) {
      return PageScaffold(
        title: context.l10n.pageTaskDetailTitle,
        body: EmptyStateView(message: context.l10n.errorGeneric),
      );
    }

    final AsyncValue<Task?> asyncTask = ref.watch(taskByIdProvider(id));
    return PageScaffold(
      title: context.l10n.pageTaskDetailTitle,
      actions: <Widget>[
        IconButton(
          onPressed: () => context.go(AppRoutes.tasks),
          icon: const Icon(Icons.close),
          tooltip: context.l10n.commonClose,
        ),
      ],
      body: asyncTask.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stack) =>
            EmptyStateView(message: context.l10n.errorGeneric),
        data: (Task? task) {
          if (task == null) {
            return EmptyStateView(
              icon: Icons.task_alt,
              message: context.l10n.errorGeneric,
            );
          }
          return _TaskDetail(task: task);
        },
      ),
    );
  }
}

class _TaskDetail extends ConsumerWidget {
  const _TaskDetail({required this.task});

  final Task task;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = context.l10n;
    final AppColors colors = context.colors;
    final List<TaskList> lists =
        ref.watch(listsProvider).value ?? const <TaskList>[];

    return ListView(
      padding: AppSpacing.screenPadding,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xxs),
              child: TaskCheckbox(
                isChecked: task.status == TaskStatus.done,
                priority: task.priority,
                onChanged: (_) =>
                    ref.read(taskActionsProvider.notifier).toggle(task),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(
                task.title,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  decoration: task.status == TaskStatus.done
                      ? TextDecoration.lineThrough
                      : null,
                  color: task.status == TaskStatus.done
                      ? colors.textSecondary
                      : colors.textPrimary,
                ),
              ),
            ),
            IconButton(
              onPressed: () => TaskFormSheet.show(context, task: task),
              icon: const Icon(Icons.edit_outlined),
              tooltip: l10n.actionEditTask,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        // Property rows, each one a label on the left and its value on the
        // right, as in the desktop detail panel.
        _PropertyRow(
          icon: Icons.flag_outlined,
          label: l10n.fieldPriority,
          child: Text(
            priorityLabel(context, task.priority),
            style: TextStyle(color: priorityColor(context, task.priority)),
          ),
        ),
        _PropertyRow(
          icon: Icons.calendar_today_outlined,
          label: l10n.fieldDueDate,
          child: Text(
            task.dueAt == null
                ? l10n.dueDateNone
                : TaskDates.full(context, task.dueAt!),
          ),
        ),
        _PropertyRow(
          icon: Icons.folder_outlined,
          label: l10n.fieldList,
          child: Text(_listName(lists) ?? l10n.navInbox),
        ),
        if (task.description.isNotEmpty) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          Text(l10n.fieldNotes, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: AppSpacing.xs),
          Text(task.description),
        ],
        const SizedBox(height: AppSpacing.lg),
        _SubTasksSection(parent: task),
        const SizedBox(height: AppSpacing.lg),
        Divider(color: colors.divider, height: 1),
        const SizedBox(height: AppSpacing.md),
        _MetadataRow(
          label: l10n.detailCreatedAt,
          value: TaskDates.full(context, task.updatedAt ?? DateTime.now()),
        ),
        _MetadataRow(
          label: l10n.detailUpdatedAt,
          value: TaskDates.full(context, task.updatedAt ?? DateTime.now()),
        ),
        const SizedBox(height: AppSpacing.lg),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: () async {
              await ref.read(taskActionsProvider.notifier).delete(task.id);
              if (context.mounted) {
                context.go(AppRoutes.tasks);
              }
            },
            icon: const Icon(Icons.delete_outline, color: null),
            label: Text(
              l10n.commonDelete,
              style: TextStyle(color: colors.danger),
            ),
          ),
        ),
      ],
    );
  }

  String? _listName(List<TaskList> lists) {
    final String? listId = task.listId;
    if (listId == null) {
      return null;
    }
    for (final TaskList list in lists) {
      if (list.id == listId) {
        return list.name;
      }
    }
    return null;
  }
}

/// Sub-tasks of the current task: a tickable list plus an inline add field
/// (Annexe B.1, "Sous-tâches").
class _SubTasksSection extends ConsumerStatefulWidget {
  const _SubTasksSection({required this.parent});

  final Task parent;

  @override
  ConsumerState<_SubTasksSection> createState() => _SubTasksSectionState();
}

class _SubTasksSectionState extends ConsumerState<_SubTasksSection> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final String title = _controller.text.trim();
    if (title.isEmpty) {
      return;
    }
    await ref
        .read(taskActionsProvider.notifier)
        .create(
          title: title,
          listId: widget.parent.listId,
          parentId: widget.parent.id,
        );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AsyncValue<List<Task>> async = ref.watch(
      subTasksProvider(widget.parent.id),
    );
    final List<Task> subTasks = async.value ?? const <Task>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          l10n.detailSubtasks,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: context.colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final Task subTask in subTasks)
          Row(
            children: <Widget>[
              TaskCheckbox(
                isChecked: subTask.status == TaskStatus.done,
                priority: subTask.priority,
                onChanged: (_) =>
                    ref.read(taskActionsProvider.notifier).toggle(subTask),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  subTask.title,
                  style: TextStyle(
                    decoration: subTask.status == TaskStatus.done
                        ? TextDecoration.lineThrough
                        : null,
                    color: subTask.status == TaskStatus.done
                        ? context.colors.textSecondary
                        : context.colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: l10n.detailAddSubtask,
            border: InputBorder.none,
            isDense: true,
            prefixIcon: const Icon(Icons.add, size: AppSizes.iconSmall),
          ),
          onSubmitted: (_) => _add(),
        ),
      ],
    );
  }
}

class _PropertyRow extends StatelessWidget {
  const _PropertyRow({
    required this.icon,
    required this.label,
    required this.child,
  });

  final IconData icon;
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: <Widget>[
          Icon(icon, size: AppSizes.iconSmall, color: colors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          SizedBox(
            width: 96,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: DefaultTextStyle.merge(
              style: Theme.of(context).textTheme.bodyMedium,
              child: child,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetadataRow extends StatelessWidget {
  const _MetadataRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final TextStyle? style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: colors.textSecondary);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Text('$label : ', style: style),
          Expanded(child: Text(value, style: style)),
        ],
      ),
    );
  }
}
