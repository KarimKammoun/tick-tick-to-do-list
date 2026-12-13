import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../shared/presentation/widgets/app_bottom_sheet.dart';
import '../../domain/recurrence_rule.dart';
import '../../domain/reminder_schedule.dart';
import 'recurrence_sheet.dart';
import 'reminder_sheet.dart';

/// What the date selector returns: the date, the reminders and the repetition
/// of Annexe B.3, in one value object.
///
/// A single value object because the three rows of the sheet belong to the
/// same card of the mock-up, and « Effacer » drops all of them. A reminder
/// without a date has nothing to attach to, so they travel together.
@immutable
class TaskDueDate {
  const TaskDueDate({
    this.date,
    this.time,
    this.isAllDay = true,
    this.reminders = const <Duration>[],
    this.rule,
    this.recurrenceMode = RecurrenceMode.due,
  });

  /// Day, normalised to local midnight.
  final DateTime? date;

  /// Time of day; `null` when the task is all-day.
  final TimeOfDay? time;

  final bool isAllDay;

  /// Reminder offsets before the due time, soonest last.
  final List<Duration> reminders;

  /// Repetition of the task, `null` when it does not repeat.
  final RecurrenceRule? rule;

  /// Whether the next occurrence follows the planned date or the completion.
  final RecurrenceMode recurrenceMode;

  bool get isEmpty => date == null;

  /// Serialised rule, ready for `tasks.recurrence_rule`.
  String? get recurrenceRule => rule?.toRRule();

  TaskDueDate copyWith({
    DateTime? date,
    TimeOfDay? time,
    bool clearTime = false,
    List<Duration>? reminders,
    RecurrenceRule? rule,
    bool clearRule = false,
    RecurrenceMode? recurrenceMode,
  }) {
    return TaskDueDate(
      date: date ?? this.date,
      time: clearTime ? null : (time ?? this.time),
      isAllDay: clearTime ? true : (time != null ? false : isAllDay),
      reminders: reminders ?? this.reminders,
      rule: clearRule ? null : (rule ?? this.rule),
      recurrenceMode: recurrenceMode ?? this.recurrenceMode,
    );
  }

  /// Combined value stored in `tasks.due_at`.
  DateTime? get value {
    final DateTime? day = date;
    if (day == null) {
      return null;
    }
    final TimeOfDay? at = time;
    if (at == null) {
      return DateTime(day.year, day.month, day.day);
    }
    return DateTime(day.year, day.month, day.day, at.hour, at.minute);
  }

  /// Reads back what is stored on a task: its due date, its reminders and its
  /// repetition.
  static TaskDueDate of(
    DateTime? dueAt, {
    bool isAllDay = true,
    List<Duration> reminders = const <Duration>[],
    String? recurrenceRule,
    RecurrenceMode recurrenceMode = RecurrenceMode.due,
  }) {
    if (dueAt == null) {
      return TaskDueDate(
        reminders: reminders,
        rule: RecurrenceRule.parse(recurrenceRule),
        recurrenceMode: recurrenceMode,
      );
    }
    final DateTime local = dueAt.toLocal();
    return TaskDueDate(
      date: DateTime(local.year, local.month, local.day),
      time: isAllDay ? null : TimeOfDay(hour: local.hour, minute: local.minute),
      isAllDay: isAllDay,
      reminders: reminders,
      rule: RecurrenceRule.parse(recurrenceRule),
      recurrenceMode: recurrenceMode,
    );
  }
}

/// Modal calendar of Annexe B.3: month grid, a time row, and a "clear" action.
///
/// The "Durée" (duration) tab and the reminder/recurrence rows of the mock-up
/// are not part of this lot: they are step 3 in the specification and would be
/// dead controls here, so they are left out rather than shown disabled.
class DatePickerSheet extends StatefulWidget {
  const DatePickerSheet({required this.initial, super.key});

  final TaskDueDate initial;

  /// Opens the sheet and returns the picked value, or `null` when the user
  /// closed it without saving.
  static Future<TaskDueDate?> show(
    BuildContext context, {
    TaskDueDate initial = const TaskDueDate(),
  }) {
    return AppBottomSheet.show<TaskDueDate>(
      context,
      builder: (BuildContext sheetContext) => DatePickerSheet(initial: initial),
    );
  }

  @override
  State<DatePickerSheet> createState() => _DatePickerSheetState();
}

class _DatePickerSheetState extends State<DatePickerSheet> {
  /// Month being browsed, always the 1st so that arithmetic stays simple.
  late DateTime _month;
  late DateTime? _selected;
  late TimeOfDay? _time;
  late List<Duration> _reminders;
  late RecurrenceRule? _rule;
  late RecurrenceMode _mode;

  @override
  void initState() {
    super.initState();
    final DateTime today = DateTime.now();
    final DateTime? initial = widget.initial.date;
    _selected = initial;
    _time = widget.initial.time;
    _reminders = List<Duration>.of(widget.initial.reminders);
    _rule = widget.initial.rule;
    _mode = widget.initial.recurrenceMode;
    final DateTime basis = initial ?? today;
    _month = DateTime(basis.year, basis.month);
  }

  void _shiftMonth(int months) {
    setState(() {
      _month = DateTime(_month.year, _month.month + months);
    });
  }

  Future<void> _pickTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _time ?? TimeOfDay.now(),
    );
    if (picked != null && mounted) {
      setState(() => _time = picked);
    }
  }

  /// « Effacer » of the mock-up: drops the date, the time, the reminders and
  /// the repetition at once.
  void _clear() {
    Navigator.of(context).pop(const TaskDueDate());
  }

  void _confirm() {
    Navigator.of(context).pop(
      TaskDueDate(
        date: _selected,
        time: _time,
        isAllDay: _time == null,
        reminders: _reminders,
        rule: _rule,
        recurrenceMode: _mode,
      ),
    );
  }

  Future<void> _pickReminders() async {
    final List<Duration>? picked = await ReminderSheet.show(
      context,
      initial: _reminders,
    );
    if (picked != null && mounted) {
      setState(() => _reminders = picked);
    }
  }

  Future<void> _pickRecurrence() async {
    final RecurrenceChoice? picked = await RecurrenceSheet.show(
      context,
      initial: _rule,
      mode: _mode,
      weekday: (_selected ?? DateTime.now()).weekday,
    );
    if (picked != null && mounted) {
      setState(() {
        _rule = picked.rule;
        _mode = picked.mode;
      });
    }
  }

  /// Row value of the reminder: the offset itself, or how many are set.
  String _reminderLabel(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    if (_reminders.isEmpty) {
      return l10n.noneValue;
    }
    if (_reminders.length == 1) {
      return ReminderSheet.description(context, _reminders.single);
    }
    return l10n.reminderCount(_reminders.length);
  }

  String _recurrenceLabel(BuildContext context) {
    final RecurrenceRule? rule = _rule;
    if (rule == null) {
      return context.l10n.noneValue;
    }
    return RecurrenceLabels.of(context, rule);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppColors colors = context.colors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        // Header: close on the left, the month name in the middle, confirm on
        // the right, as on the mock-up.
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: <Widget>[
              IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close),
                tooltip: l10n.commonClose,
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM(
                    Localizations.localeOf(context).toLanguageTag(),
                  ).format(_month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: _selected == null ? null : _confirm,
                icon: const Icon(Icons.check),
                tooltip: l10n.commonSave,
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
          child: Row(
            children: <Widget>[
              IconButton(
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_left),
              ),
              const Spacer(),
              IconButton(
                onPressed: () => _shiftMonth(1),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
        ),
        _MonthGrid(
          month: _month,
          selected: _selected,
          onSelect: (DateTime day) => setState(() => _selected = day),
        ),
        const SizedBox(height: AppSpacing.sm),
        // « Options de la date » of the mock-up: one card, three rows.
        Material(
          color: colors.surface,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: <Widget>[
              _OptionRow(
                icon: Icons.schedule,
                label: l10n.fieldTime,
                value: _time?.format(context) ?? l10n.noneValue,
                onTap: _selected == null ? null : _pickTime,
              ),
              _OptionRow(
                icon: Icons.alarm,
                label: l10n.fieldReminder,
                value: _reminderLabel(context),
                onTap: _selected == null ? null : _pickReminders,
              ),
              _OptionRow(
                icon: Icons.autorenew,
                label: l10n.fieldRecurrence,
                value: _recurrenceLabel(context),
                onTap: _selected == null ? null : _pickRecurrence,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: _clear,
          child: Text(l10n.commonClear, style: TextStyle(color: colors.danger)),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
    );
  }
}

/// Month grid, Monday first (the French and Arabic convention of the mock-up).
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.month,
    required this.selected,
    required this.onSelect,
  });

  final DateTime month;
  final DateTime? selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final DateTime firstOfMonth = DateTime(month.year, month.month);
    final int daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // `weekday` is 1 for Monday: that is how many blanks precede the 1st.
    final int leading = firstOfMonth.weekday - 1;
    final DateTime today = DateTime.now();

    final List<String> weekdays = <String>[
      for (int day = 1; day <= 7; day++)
        DateFormat.E(locale).format(DateTime(2026, 6, day)),
    ];

    final List<Widget> cells = <Widget>[];
    for (int blank = 0; blank < leading; blank++) {
      cells.add(const SizedBox.shrink());
    }
    for (int day = 1; day <= daysInMonth; day++) {
      final DateTime date = DateTime(month.year, month.month, day);
      cells.add(
        _DayCell(
          date: date,
          isSelected: selected != null && _isSameDay(selected!, date),
          isToday: _isSameDay(today, date),
          onTap: () => onSelect(date),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              for (final String name in weekdays)
                Expanded(
                  child: Center(
                    child: Text(
                      name,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.colors.textSecondary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cells.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: AppSpacing.xs,
              crossAxisSpacing: AppSpacing.xs,
            ),
            itemBuilder: (BuildContext context, int index) => cells[index],
          ),
        ],
      ),
    );
  }

  static bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.date,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final Color foreground = isSelected ? colors.onRail : colors.textPrimary;

    return InkResponse(
      onTap: onTap,
      radius: AppSizes.icon + AppSpacing.md,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected ? colors.accentedColor : Colors.transparent,
          shape: BoxShape.circle,
          border: isToday && !isSelected
              ? Border.all(color: colors.accentedColor)
              : null,
        ),
        child: Text(
          '${date.day}',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: foreground,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

/// One row of the « Options de la date » card: icon, label, current value and
/// a chevron, greyed out until a date is picked.
class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final bool enabled = onTap != null;
    return ListTile(
      enabled: enabled,
      leading: Icon(icon, size: AppSizes.icon),
      title: Text(label),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            value,
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const Icon(Icons.chevron_right, size: AppSizes.iconSmall),
        ],
      ),
      onTap: onTap,
    );
  }
}

/// Value of the « Récurrence » row: « Every day », « Every 2 weeks »…
abstract final class RecurrenceLabels {
  static String of(BuildContext context, RecurrenceRule rule) {
    final AppLocalizations l10n = context.l10n;
    final String base = switch (rule.frequency) {
      RecurrenceFrequency.daily => l10n.recurrenceDaily,
      RecurrenceFrequency.weekly => l10n.recurrenceWeekly,
      RecurrenceFrequency.monthly => l10n.recurrenceMonthly,
      RecurrenceFrequency.yearly => l10n.recurrenceYearly,
    };
    if (rule.interval == 1) {
      return base;
    }
    return '${l10n.recurrenceEveryNumber} ${rule.interval} $base';
  }
}
