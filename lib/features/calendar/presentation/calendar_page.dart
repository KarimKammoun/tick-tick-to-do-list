import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../app/router.dart';
import '../../../core/localization/localization_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../shared/presentation/widgets/add_task_button.dart';
import '../../../shared/presentation/widgets/page_scaffold.dart';
import '../../../shared/presentation/widgets/task_checkbox.dart';
import '../../lists/data/list_providers.dart';
import '../../lists/domain/task_list.dart';
import '../../tasks/data/task_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_status.dart';
import '../../tasks/presentation/task_actions.dart';
import '../../tasks/presentation/task_dates.dart';
import '../../tasks/presentation/widgets/task_form_sheet.dart';

/// Calendar of Annexe A.6: a Monday-first week strip with a dot under every day
/// that has tasks, and the tasks of the selected day in a card.
///
/// The specification puts the other calendar views (week grid, year) behind the
/// Premium offer; this screen is the free one, and the two view icons of the
/// mock-up are therefore left out rather than shown disabled.
class CalendarPage extends ConsumerStatefulWidget {
  const CalendarPage({super.key});

  @override
  ConsumerState<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends ConsumerState<CalendarPage> {
  /// Monday of the displayed week.
  late DateTime _weekStart;

  /// Selected day, normalised to local midnight.
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    _selected = DateTime(now.year, now.month, now.day);
    _weekStart = _selected.subtract(Duration(days: _selected.weekday - 1));
  }

  void _shiftWeek(int weeks) {
    setState(() {
      _weekStart = _weekStart.add(Duration(days: 7 * weeks));
      _selected = _weekStart;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final List<Task> tasks =
        ref.watch(allTasksProvider).value ?? const <Task>[];
    final List<TaskList> lists =
        ref.watch(listsProvider).value ?? const <TaskList>[];
    final Map<String, Color> listColors = <String, Color>{
      for (final TaskList list in lists) list.id: list.color,
    };

    final List<Task> dayTasks = tasks
        .where((Task task) => _isOn(task, _selected))
        .toList(growable: false);
    // Timed tasks first, in chronological order, then the ones without a time
    // (Annexe A.6).
    dayTasks.sort((Task a, Task b) {
      if (a.dueAt == null && b.dueAt == null) {
        return 0;
      }
      if (a.dueAt == null) {
        return 1;
      }
      if (b.dueAt == null) {
        return -1;
      }
      return a.dueAt!.compareTo(b.dueAt!);
    });

    return PageScaffold(
      title: _monthLabel(context),
      actions: <Widget>[
        IconButton(
          onPressed: () => _shiftWeek(-1),
          icon: const Icon(Icons.chevron_left),
          tooltip: l10n.calendarPreviousWeek,
        ),
        IconButton(
          onPressed: () => _shiftWeek(1),
          icon: const Icon(Icons.chevron_right),
          tooltip: l10n.calendarNextWeek,
        ),
      ],
      floatingActionButton: AddTaskButton(
        onPressed: () => TaskFormSheet.show(context),
      ),
      body: ListView(
        padding: AppSpacing.screenPadding,
        children: <Widget>[
          Semantics(
            label: l10n.calendarThisWeek,
            child: _WeekStrip(
              weekStart: _weekStart,
              selected: _selected,
              hasTasks: <DateTime>{
                for (final Task task in tasks)
                  if (task.dueAt != null) _dayOf(task.dueAt!.toLocal()),
              },
              onSelect: (DateTime day) => setState(() => _selected = day),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          _DayCard(tasks: dayTasks, listColors: listColors, day: _selected),
        ],
      ),
    );
  }

  static bool _isOn(Task task, DateTime day) {
    final DateTime? due = task.dueAt;
    if (due == null) {
      return false;
    }
    final DateTime local = due.toLocal();
    return local.year == day.year &&
        local.month == day.month &&
        local.day == day.day;
  }

  String _monthLabel(BuildContext context) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    return DateFormat.yMMMM(locale).format(_selected);
  }
}

/// Week strip: weekday initial, day number, selected day in a filled disc and a
/// dot under the days that hold tasks.
class _WeekStrip extends StatelessWidget {
  const _WeekStrip({
    required this.weekStart,
    required this.selected,
    required this.hasTasks,
    required this.onSelect,
  });

  final DateTime weekStart;
  final DateTime selected;
  final Set<DateTime> hasTasks;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final AppColors colors = context.colors;

    return Row(
      children: <Widget>[
        for (int offset = 0; offset < 7; offset++)
          Expanded(
            child: Builder(
              builder: (BuildContext context) {
                final DateTime day = weekStart.add(Duration(days: offset));
                final bool isSelected = _sameDay(day, selected);
                final bool hasDot = hasTasks.contains(_dayOf(day));
                return InkResponse(
                  onTap: () => onSelect(day),
                  radius: AppSizes.icon + AppSpacing.md,
                  child: Semantics(
                    selected: isSelected,
                    child: Column(
                      children: <Widget>[
                        Text(
                          DateFormat.E(locale).format(day),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colors.textSecondary),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Container(
                          width: AppSizes.icon + AppSpacing.md,
                          height: AppSizes.icon + AppSpacing.md,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? colors.accentedColor
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${day.day}',
                            style: Theme.of(context).textTheme.bodyMedium
                                ?.copyWith(
                                  color: isSelected
                                      ? colors.onRail
                                      : colors.textPrimary,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w400,
                                ),
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xxs),
                        Container(
                          width: AppSpacing.xs,
                          height: AppSpacing.xs,
                          decoration: BoxDecoration(
                            color: hasDot && !isSelected
                                ? colors.accentedColor
                                : Colors.transparent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

}

/// Local midnight of [value].
DateTime _dayOf(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// True when the two values fall on the same calendar day.
bool _sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// "Today" card of the selected day, title in bold and one row per task with
/// the vertical colour bar of its list on the left edge (Annexe A.6).
class _DayCard extends StatelessWidget {
  const _DayCard({
    required this.tasks,
    required this.listColors,
    required this.day,
  });

  final List<Task> tasks;
  final Map<String, Color> listColors;
  final DateTime day;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final DateTime now = DateTime.now();
    final bool isToday = _sameDay(_dayOf(now), day);

    return Material(
      color: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: Text(
              isToday
                  ? context.l10n.calendarToday
                  : TaskDates.full(context, day),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          if (tasks.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                0,
                AppSpacing.lg,
                AppSpacing.lg,
              ),
              child: Text(
                context.l10n.calendarNoTasks,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            )
          else
            for (final Task task in tasks)
              _CalendarRow(task: task, tint: listColors[task.listId]),
        ],
      ),
    );
  }
}

class _CalendarRow extends ConsumerWidget {
  const _CalendarRow({required this.task, this.tint});

  final Task task;

  /// Colour of the list the task belongs to (grey for the Inbox).
  final Color? tint;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColors colors = context.colors;
    final bool done = task.status == TaskStatus.done;
    final DateTime? due = task.dueAt;
    final String? time = due == null
        ? null
        : TaskDates.time(context, due, task.isAllDay);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Container(width: AppSpacing.xs, color: tint ?? colors.divider),
          Expanded(
            child: InkWell(
              onTap: () => context.go(AppRoutes.task(task.id)),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                child: Row(
                  children: <Widget>[
                    TaskCheckbox(
                      isChecked: done,
                      priority: task.priority,
                      onChanged: (_) => ref
                          .read(taskActionsProvider.notifier)
                          .toggle(task),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(
                        task.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: done
                              ? colors.textSecondary
                              : colors.textPrimary,
                          decoration: done
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      time ?? context.l10n.dateToday,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.accentedColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
