import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router.dart';
import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../shared/presentation/widgets/app_bottom_sheet.dart';
import '../../../../shared/presentation/widgets/page_scaffold.dart';
import '../../../../shared/presentation/widgets/task_checkbox.dart';
import '../../../sections/data/section_providers.dart';
import '../../../sections/domain/task_section.dart';
import '../../../tasks/data/task_providers.dart';
import '../../../tasks/domain/task.dart';
import '../../../tasks/domain/task_priority.dart';
import '../../../tasks/domain/task_status.dart';
import '../../../tasks/presentation/task_actions.dart';
import '../../../tasks/presentation/task_dates.dart';
import '../../../tasks/presentation/widgets/task_form_sheet.dart';
import '../board_columns.dart';
import 'section_form_sheet.dart';

/// Kanban view of a list (spec 5.8 #2): customisable columns, a card per task,
/// drag and drop between columns **and** inside a column.
///
/// The columns are the live sections of the list, plus the two fixed ones the
/// specification names: the default column, which holds the tasks without a
/// section, and "Completed", which lists the done tasks and cannot be moved or
/// renamed.
///
/// The board is shown from the list page through the view switcher, and opens
/// by itself when the list was created with the board as its default view.
class BoardView extends ConsumerWidget {
  const BoardView({
    required this.listId,
    required this.tasks,
    required this.listColor,
    this.allowAdding = true,
    super.key,
  });

  /// `null` means the Inbox, which has no stored section: the board then shows
  /// the three default columns only.
  final String? listId;

  final List<Task> tasks;

  /// Colour of the list, used by the column headers.
  final Color listColor;

  /// False when the same board is embedded in a page that already has a
  /// "create task" button.
  final bool allowAdding;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<TaskSection> sections = listId == null
        ? const <TaskSection>[]
        : ref.watch(sectionsProvider(listId!)).value ?? const <TaskSection>[];
    final List<Task> open = <Task>[
      for (final Task task in tasks)
        if (task.status != TaskStatus.done) task,
    ];
    final List<Task> done = <Task>[
      for (final Task task in tasks)
        if (task.status == TaskStatus.done) task,
    ];
    final List<BoardColumn> columns = buildBoardColumns(
      sections: sections,
      openTasks: open,
      doneTasks: done,
      defaultColumnTitle: context.l10n.boardDefaultColumn,
      completedColumnTitle: context.l10n.boardCompleted,
    );

    if (tasks.isEmpty) {
      return EmptyStateView(
        icon: Icons.view_kanban_outlined,
        message: context.l10n.boardEmpty,
      );
    }

    return ScrollConfiguration(
      // The horizontal scroll view is nested in the page; its scrollbar would
      // float over the cards on desktop.
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: AppSpacing.screenPadding,
        children: <Widget>[
          for (final BoardColumn column in columns)
            _Column(
              column: column,
              listId: listId,
              tint: listColor,
              canEdit: listId != null && !column.isCompleted,
              canAdd: allowAdding,
            ),
          if (allowAdding && listId != null)
            _AddColumnButton(listId: listId!),
        ],
      ),
    );
  }
}

class _Column extends ConsumerWidget {
  const _Column({
    required this.column,
    required this.listId,
    required this.tint,
    required this.canEdit,
    required this.canAdd,
  });

  final BoardColumn column;
  final String? listId;
  final Color tint;
  final bool canEdit;
  final bool canAdd;

  static const double _width = 264;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColors colors = context.colors;

    // No bottom padding here: the page already reserves the room of the
    // floating button, and the last column would otherwise sit under it.
    return Container(
      width: _width,
      padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          _Header(column: column, tint: tint, canEdit: canEdit),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: DragTarget<BoardDragData>(
              onWillAcceptWithDetails:
                  (DragTargetDetails<BoardDragData> data) =>
                      data.data.sourceColumnId != column.id,
              onAcceptWithDetails: (DragTargetDetails<BoardDragData> data) {
                ref.read(taskActionsProvider.notifier).moveToSection(
                  data.data.task,
                  column.sectionId,
                );
              },
              builder:
                  (
                    BuildContext context,
                    List<BoardDragData?> candidates,
                    List<dynamic> rejected,
                  ) {
                    final bool hovering = candidates.isNotEmpty;
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      padding: const EdgeInsets.all(AppSpacing.xs),
                      decoration: BoxDecoration(
                        color: hovering
                            ? colors.selected
                            : colors.background.withValues(alpha: 0.4),
                        borderRadius: AppRadius.card,
                        border: Border.all(
                          color: hovering ? tint : Colors.transparent,
                          width: 1,
                        ),
                      ),
                      child: column.tasks.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.all(AppSpacing.lg),
                                child: Text(
                                  context.l10n.boardEmpty,
                                  textAlign: TextAlign.center,
                                  style: Theme.of(context).textTheme.bodySmall
                                      ?.copyWith(color: colors.textSecondary),
                                ),
                              ),
                            )
                          : ListView.builder(
                              padding: EdgeInsets.zero,
                              itemCount: column.tasks.length,
                              itemBuilder: (BuildContext context, int index) {
                                final Task task = column.tasks[index];
                                return _DropSlot(
                                  key: ValueKey<String>('${column.id}:$index'),
                                  column: column,
                                  index: index,
                                  child: _Card(
                                    task: task,
                                    tint: tint,
                                    columnId: column.id,
                                    index: index,
                                  ),
                                );
                              },
                            ),
                    );
                  },
            ),
          ),
          if (canAdd)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: AppSpacing.xs),
              child: TextButton.icon(
                onPressed: () => TaskFormSheet.show(
                  context,
                  initialListId: listId,
                ),
                icon: const Icon(Icons.add, size: AppSizes.iconSmall),
                label: Text(context.l10n.commonAddTask),
                style: TextButton.styleFrom(
                  alignment: AlignmentDirectional.centerStart,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Thin strip above a card: dropping on it inserts the card at that index.
class _DropSlot extends ConsumerWidget {
  const _DropSlot({
    required this.column,
    required this.index,
    required this.child,
    super.key,
  });

  final BoardColumn column;
  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DragTarget<BoardDragData>(
      onWillAcceptWithDetails: (DragTargetDetails<BoardDragData> data) =>
          !(data.data.sourceColumnId == column.id &&
              data.data.index == index),
      onAcceptWithDetails: (DragTargetDetails<BoardDragData> data) {
        final TaskActions actions = ref.read(taskActionsProvider.notifier);
        final BoardDragData moved = data.data;
        actions.moveToSection(moved.task, column.sectionId);
        actions.reorder(
          moved.task,
          insertionOrder(column.tasks, moved.task, index),
        );
      },
      builder:
          (
            BuildContext context,
            List<BoardDragData?> candidates,
            List<dynamic> rejected,
          ) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AnimatedContainer(
                  duration: const Duration(milliseconds: 100),
                  height: candidates.isEmpty ? 0 : AppSpacing.xs,
                  margin: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                  decoration: BoxDecoration(
                    color: context.colors.accentedColor,
                    borderRadius: const BorderRadius.all(
                      Radius.circular(AppSpacing.xxs),
                    ),
                  ),
                ),
                child,
              ],
            );
          },
    );
  }
}

class _Card extends ConsumerWidget {
  const _Card({
    required this.task,
    required this.tint,
    required this.columnId,
    required this.index,
  });

  final Task task;
  final Color tint;
  final String columnId;

  /// Position of the card in its column when the drag starts.
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColors colors = context.colors;
    final bool done = task.status == TaskStatus.done;
    final String? time = task.dueAt == null
        ? null
        : TaskDates.time(context, task.dueAt!, task.isAllDay);

    final Widget card = Material(
      color: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(AppRoutes.task(task.id)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: TaskCheckbox(
                      isChecked: done,
                      priority: task.priority,
                      onChanged: (_) =>
                          ref.read(taskActionsProvider.notifier).toggle(task),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      task.title,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: done ? colors.textSecondary : colors.textPrimary,
                        decoration: done ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                ],
              ),
              if (task.dueAt != null || task.priority != TaskPriority.none)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: Row(
                    children: <Widget>[
                      if (task.dueAt != null)
                        Text(
                          <String?>[
                            TaskDates.label(context, task.dueAt!),
                            time,
                          ].whereType<String>().join(', '),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: TaskDates.isOverdue(task.dueAt)
                                    ? colors.danger
                                    : colors.accentedColor,
                              ),
                        ),
                      const Spacer(),
                      if (task.priority != TaskPriority.none)
                        Container(
                          width: AppSpacing.sm,
                          height: AppSpacing.sm,
                          decoration: BoxDecoration(
                            color: tint,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );

    // The completed column is read-only: its cards are not draggable, which
    // keeps a done task from being moved back by accident.
    if (done) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: card,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Draggable<BoardDragData>(
        data: BoardDragData(
          task: task,
          sourceColumnId: columnId,
          index: index,
        ),
        feedback: Material(
          color: Colors.transparent,
          child: SizedBox(
            width: _Column._width - 2 * AppSpacing.xs,
            child: Opacity(opacity: 0.9, child: card),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.35, child: card),
        child: card,
      ),
    );
  }
}

class _Header extends ConsumerWidget {
  const _Header({
    required this.column,
    required this.tint,
    required this.canEdit,
  });

  final BoardColumn column;
  final Color tint;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColors colors = context.colors;
    return Row(
      children: <Widget>[
        Container(
          width: AppSpacing.sm,
          height: AppSpacing.sm,
          decoration: BoxDecoration(
            color: column.isCompleted ? colors.success : tint,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            column.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        Text(
          '${column.tasks.length}',
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
        ),
        if (canEdit)
          IconButton(
            onPressed: () => _openMenu(context),
            icon: Icon(
              Icons.more_horiz,
              size: AppSizes.iconSmall,
              color: colors.textSecondary,
            ),
            visualDensity: VisualDensity.compact,
            tooltip: MaterialLocalizations.of(context).showMenuTooltip,
          ),
      ],
    );
  }

  /// Column menu as a bottom sheet rather than a popup: the sheet is its own
  /// route, so the actions it launches (rename, delete confirmation) still have
  /// a mounted context while the menu is closing.
  Future<void> _openMenu(BuildContext context) async {
    final _SectionAction? action = await AppBottomSheet.show<_SectionAction>(
      context,
      builder: (BuildContext sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            for (final _SectionAction value in _SectionAction.values)
              ListTile(
                title: Text(_label(sheetContext, value)),
                onTap: () => Navigator.of(sheetContext).pop(value),
              ),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) {
      return;
    }
    await _handle(context, ref, action);
  }

  String _label(BuildContext context, _SectionAction action) {
    return switch (action) {
      _SectionAction.rename => context.l10n.boardRenameSection,
      _SectionAction.moveLeft => context.l10n.boardMoveLeft,
      _SectionAction.moveRight => context.l10n.boardMoveRight,
      _SectionAction.delete => context.l10n.boardDeleteSection,
    };
  }

  Future<void> _handle(
    BuildContext context,
    WidgetRef ref,
    _SectionAction action,
  ) async {
    final String? id = column.sectionId;
    if (id == null) {
      return;
    }
    switch (action) {
      case _SectionAction.rename:
        final String? name = await SectionFormSheet.show(
          context,
          initialName: column.title,
        );
        if (name == null) {
          return;
        }
        await ref.read(sectionRepositoryProvider).rename(id, name);
      case _SectionAction.moveLeft:
        await ref.read(sectionRepositoryProvider).move(id, up: true);
      case _SectionAction.moveRight:
        await ref.read(sectionRepositoryProvider).move(id, up: false);
      case _SectionAction.delete:
        final bool? confirmed = await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) => AlertDialog(
            title: Text(context.l10n.boardDeleteSection),
            content: Text(context.l10n.boardDeleteSectionBody),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(context.l10n.commonCancel),
              ),
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(context.l10n.commonDelete),
              ),
            ],
          ),
        );
        if (confirmed ?? false) {
          await ref.read(sectionRepositoryProvider).delete(id);
        }
    }
  }
}

enum _SectionAction { rename, moveLeft, moveRight, delete }

class _AddColumnButton extends ConsumerWidget {
  const _AddColumnButton({required this.listId});

  final String listId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SizedBox(
      width: 200,
      child: Align(
        alignment: AlignmentDirectional.topStart,
        child: TextButton.icon(
          onPressed: () => _create(context, ref),
          icon: const Icon(Icons.add, size: AppSizes.iconSmall),
          label: Text(context.l10n.boardAddSection),
        ),
      ),
    );
  }

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final String? name = await SectionFormSheet.show(context);
    if (name == null) {
      return;
    }
    await ref
        .read(sectionRepositoryProvider)
        .create(listId: listId, name: name);
  }
}
