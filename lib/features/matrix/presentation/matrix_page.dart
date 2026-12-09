import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/localization/localization_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../shared/presentation/widgets/add_task_button.dart';
import '../../../shared/presentation/widgets/page_scaffold.dart';
import '../../../shared/presentation/widgets/task_checkbox.dart';
import '../../tasks/data/task_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_status.dart';
import '../../tasks/presentation/task_actions.dart';
import '../../tasks/presentation/task_dates.dart';
import '../../tasks/presentation/widgets/task_form_sheet.dart';
import '../domain/eisenhower.dart';

/// Eisenhower matrix of Annexe A.7: four cards, a coloured Roman numeral in
/// each header, the active tasks then the completed ones, greyed.
class MatrixPage extends ConsumerWidget {
  const MatrixPage({super.key});

  /// Number of rows shown before the "Show more" link, as on the mock-up where
  /// the first quadrant stops after five entries.
  static const int _collapsedCount = 5;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<Task>> async = ref.watch(allTasksProvider);
    final List<Task> tasks = async.value ?? const <Task>[];

    return PageScaffold(
      title: context.l10n.pageMatrixTitle,
      floatingActionButton: AddTaskButton(
        onPressed: () => TaskFormSheet.show(context),
      ),
      body: async.hasError
          ? EmptyStateView(message: context.l10n.errorGeneric)
          : GridView.count(
              crossAxisCount: 2,
              padding: AppSpacing.screenPadding,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: _aspectRatio(context),
              children: <Widget>[
                for (final EisenhowerQuadrant quadrant
                    in EisenhowerQuadrant.values)
                  _QuadrantCard(
                    quadrant: quadrant,
                    tasks: Eisenhower.bucket(tasks)[quadrant]!,
                    collapsedCount: _collapsedCount,
                  ),
              ],
            ),
    );
  }

  /// The phone mock-up shows two square-ish cards; a wide window would give
  /// them far too much height, so the ratio loosens with the width.
  double _aspectRatio(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    if (width < AppBreakpoints.mobile) {
      return 0.62;
    }
    if (width < AppBreakpoints.desktop) {
      return 0.85;
    }
    return 1.05;
  }
}

class _QuadrantCard extends StatefulWidget {
  const _QuadrantCard({
    required this.quadrant,
    required this.tasks,
    required this.collapsedCount,
  });

  final EisenhowerQuadrant quadrant;
  final List<Task> tasks;
  final int collapsedCount;

  @override
  State<_QuadrantCard> createState() => _QuadrantCardState();
}

class _QuadrantCardState extends State<_QuadrantCard> {
  bool _expanded = false;

  /// Colour of the quadrant (Annexe A.7). "III" reads blue and not red, which
  /// is what the mock-up shows; it maps onto the existing priority tokens so
  /// no new colour is introduced for the dark theme.
  Color _tint(BuildContext context) {
    final AppColors colors = context.colors;
    return switch (widget.quadrant) {
      EisenhowerQuadrant.urgentImportant => colors.priorityHigh,
      EisenhowerQuadrant.notUrgentImportant => colors.priorityMedium,
      EisenhowerQuadrant.urgentNotImportant => colors.accentedColor,
      EisenhowerQuadrant.notUrgentNotImportant => colors.success,
    };
  }

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final Color tint = _tint(context);
    final List<Task> visible = _expanded
        ? widget.tasks
        : widget.tasks.take(widget.collapsedCount).toList(growable: false);
    final bool hasMore = widget.tasks.length > visible.length;

    return Material(
      color: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.sm,
            ),
            child: Row(
              children: <Widget>[
                _Numeral(quadrant: widget.quadrant, tint: tint),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    widget.quadrant.label(context.l10n),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: tint,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final Task task in visible)
                    _QuadrantTask(task: task, tint: tint),
                  if (hasMore)
                    Center(
                      child: TextButton(
                        onPressed: () => setState(() => _expanded = true),
                        child: Text(
                          context.l10n.matrixShowMore,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.textSecondary),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Roman numeral in a tinted disc.
class _Numeral extends StatelessWidget {
  const _Numeral({required this.quadrant, required this.tint});

  final EisenhowerQuadrant quadrant;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: AppSizes.iconSmall + AppSpacing.xs,
      height: AppSizes.iconSmall + AppSpacing.xs,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
      child: Text(
        quadrant.numeral,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: context.colors.onRail,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _QuadrantTask extends ConsumerWidget {
  const _QuadrantTask({required this.task, required this.tint});

  final Task task;

  /// Checking a task of the matrix tints its box with the quadrant colour.
  final Color tint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColors colors = context.colors;
    final bool done = task.status == TaskStatus.done;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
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
            child: InkWell(
              onTap: () => context.go(AppRoutes.task(task.id)),
              borderRadius: AppRadius.card,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: done ? colors.textSecondary : colors.textPrimary,
                      decoration: done ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  Text(
                    _when(context),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: done ? colors.textSecondary : colors.accentedColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// "Today, 20:00" for an open task; the completion day for a done one, as
  /// the mock-up does ("16 nov." under the completed entries).
  String _when(BuildContext context) {
    if (task.status == TaskStatus.done) {
      final DateTime done =
          task.completedAt ?? task.updatedAt ?? DateTime.now();
      return TaskDates.label(context, done);
    }
    final DateTime? due = task.dueAt;
    if (due == null) {
      return context.l10n.dueDateNone;
    }
    final String day = TaskDates.label(context, due);
    final String? time = TaskDates.time(context, due, task.isAllDay);
    return time == null ? day : '$day, $time';
  }
}
