import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../shared/presentation/widgets/app_bottom_sheet.dart';
import '../../../lists/data/list_providers.dart';
import '../../../lists/domain/task_list.dart';
import '../../domain/recurrence_rule.dart';
import '../../domain/task.dart';
import '../../domain/task_priority.dart';
import '../task_actions.dart';
import 'date_picker_sheet.dart';
import 'priority_selector.dart';

/// Create / edit form of a task (Annexes A.5, B.1 and B.2).
///
/// One widget for both actions: the fields, the validation and the layout stay
/// identical, and the only difference is the title and whether it starts from
/// an existing task.
class TaskFormSheet extends ConsumerStatefulWidget {
  const TaskFormSheet({this.task, this.initialListId, super.key});

  /// Task being edited; `null` creates a new one.
  final Task? task;

  /// List preselected for a new task (the list currently open).
  final String? initialListId;

  /// Opens the sheet. Returns `true` when something was saved, so the caller
  /// can react without re-reading the database.
  static Future<bool?> show(
    BuildContext context, {
    Task? task,
    String? initialListId,
  }) {
    return AppBottomSheet.show<bool>(
      context,
      builder: (BuildContext sheetContext) =>
          TaskFormSheet(task: task, initialListId: initialListId),
    );
  }

  @override
  ConsumerState<TaskFormSheet> createState() => _TaskFormSheetState();
}

class _TaskFormSheetState extends ConsumerState<TaskFormSheet> {
  late final TextEditingController _title;
  late final TextEditingController _notes;
  late TaskPriority _priority;
  late TaskDueDate _due;
  late String? _listId;
  String? _error;

  bool get _isEditing => widget.task != null;

  @override
  void initState() {
    super.initState();
    final Task? task = widget.task;
    _title = TextEditingController(text: task?.title ?? '');
    _notes = TextEditingController(text: task?.description ?? '');
    _priority = task?.priority ?? TaskPriority.none;
    _due = TaskDueDate.of(
      task?.dueAt,
      isAllDay: task?.isAllDay ?? true,
      reminders: task?.reminders ?? const <Duration>[],
      recurrenceRule: task?.recurrenceRule,
      recurrenceMode: task?.recurrenceMode ?? RecurrenceMode.due,
    );
    _listId = task?.listId ?? widget.initialListId;
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final TaskDueDate? picked = await DatePickerSheet.show(
      context,
      initial: _due,
    );
    if (picked != null && mounted) {
      setState(() => _due = picked);
    }
  }

  Future<void> _save() async {
    final String title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = context.l10n.errorTitleRequired);
      return;
    }

    final TaskActions actions = ref.read(taskActionsProvider.notifier);
    final DateTime? dueAt = _due.value;
    if (_isEditing) {
      await actions.update(
        widget.task!.id,
        title: title,
        description: _notes.text.trim(),
        priority: _priority,
        dueAt: dueAt,
        clearDueAt: dueAt == null,
        isAllDay: _due.isAllDay,
        listId: _listId,
        clearList: _listId == null,
        recurrenceRule: _due.recurrenceRule,
        clearRecurrence: _due.rule == null,
        recurrenceMode: _due.rule == null ? null : _due.recurrenceMode,
        reminders: dueAt == null ? const <Duration>[] : _due.reminders,
      );
    } else {
      await actions.create(
        title: title,
        listId: _listId,
        description: _notes.text.trim(),
        priority: _priority,
        dueAt: dueAt,
        isAllDay: _due.isAllDay,
        recurrenceRule: _due.recurrenceRule,
        recurrenceMode: _due.recurrenceMode,
      );
    }
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppColors colors = context.colors;
    final List<TaskList> lists =
        ref.watch(listsProvider).value ?? const <TaskList>[];

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              _isEditing ? l10n.actionEditTask : l10n.actionAddTask,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _title,
              autofocus: !_isEditing,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                // A visible hint, and a real label for screen readers.
                hintText: l10n.fieldTitlePlaceholder,
                labelText: l10n.fieldTitle,
                errorText: _error,
                border: InputBorder.none,
                isDense: true,
              ),
              style: Theme.of(context).textTheme.titleMedium,
              onChanged: (_) {
                if (_error != null) {
                  setState(() => _error = null);
                }
              },
            ),
            Divider(color: colors.divider, height: AppSpacing.lg),
            TextField(
              controller: _notes,
              minLines: 1,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: l10n.fieldNotes,
                border: InputBorder.none,
                isDense: true,
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            // Chip row: priority, date, list. Wraps on narrow screens so the
            // three of them never overflow at 360 px.
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                PrioritySelector(
                  value: _priority,
                  onChanged: (TaskPriority value) =>
                      setState(() => _priority = value),
                ),
                // The rule is edited in the date sheet, but stays visible
                // here so a repeated task is recognisable at a glance.
                if (_due.rule != null)
                  Tooltip(
                    message: RecurrenceLabels.of(context, _due.rule!),
                    child: Chip(
                      avatar: const Icon(Icons.autorenew, size: AppSizes.icon),
                      label: Text(
                        RecurrenceLabels.of(context, _due.rule!),
                        overflow: TextOverflow.ellipsis,
                      ),
                      onDeleted: () =>
                          setState(() => _due = _due.copyWith(clearRule: true)),
                    ),
                  ),
                _FieldChip(
                  icon: Icons.calendar_today_outlined,
                  label: _dueLabel(context),
                  isSet: !_due.isEmpty,
                  onTap: _pickDate,
                  onClear: _due.isEmpty
                      ? null
                      : () => setState(() => _due = const TaskDueDate()),
                ),
                _ListSelector(
                  lists: lists,
                  value: _listId,
                  onChanged: (String? value) => setState(() => _listId = value),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.commonCancel),
                ),
                const Spacer(),
                FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _dueLabel(BuildContext context) {
    final DateTime? date = _due.date;
    if (date == null) {
      return context.l10n.fieldDueDate;
    }
    return TaskFormLabels.due(context, date, _due.time);
  }
}

/// Date wording shared by the chip of the form and, later, the detail page.
abstract final class TaskFormLabels {
  static String due(BuildContext context, DateTime date, TimeOfDay? time) {
    final String day = _relativeDay(context, date);
    if (time == null) {
      return day;
    }
    return '$day · ${time.format(context)}';
  }

  static String _relativeDay(BuildContext context, DateTime date) {
    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);
    final int delta = date.difference(today).inDays;
    final AppLocalizations l10n = context.l10n;
    return switch (delta) {
      0 => l10n.dateToday,
      1 => l10n.dateTomorrow,
      -1 => l10n.dateYesterday,
      _ => MaterialLocalizations.of(context).formatShortMonthDay(date),
    };
  }
}

/// Small rounded button used by the form for the date and the list.
class _FieldChip extends StatelessWidget {
  const _FieldChip({
    required this.icon,
    required this.label,
    required this.isSet,
    required this.onTap,
    this.onClear,
  });

  final IconData icon;
  final String label;
  final bool isSet;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Material(
      color: isSet ? colors.selected : colors.input,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                icon,
                size: AppSizes.iconSmall,
                color: isSet ? colors.accentedColor : colors.textSecondary,
              ),
              const SizedBox(width: AppSpacing.xs),
              Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: isSet ? colors.accentedColor : colors.textSecondary,
                ),
              ),
              if (onClear != null) ...<Widget>[
                const SizedBox(width: AppSpacing.xs),
                InkResponse(
                  onTap: onClear,
                  radius: AppSpacing.md,
                  child: Icon(
                    Icons.close,
                    size: AppSizes.iconSmall - 4,
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Popup menu listing the Inbox plus every list.
class _ListSelector extends StatelessWidget {
  const _ListSelector({
    required this.lists,
    required this.value,
    required this.onChanged,
  });

  final List<TaskList> lists;
  final String? value;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    String label = l10n.navInbox;
    for (final TaskList list in lists) {
      if (list.id == value) {
        label = list.name;
      }
    }

    return PopupMenuButton<String?>(
      onSelected: onChanged,
      tooltip: l10n.fieldList,
      itemBuilder: (BuildContext context) => <PopupMenuEntry<String?>>[
        PopupMenuItem<String?>(value: null, child: Text(l10n.navInbox)),
        for (final TaskList list in lists)
          PopupMenuItem<String?>(value: list.id, child: Text(list.name)),
      ],
      child: _FieldChip(
        icon: Icons.folder_outlined,
        label: label,
        isSet: value != null,
        onTap: null,
      ),
    );
  }
}
