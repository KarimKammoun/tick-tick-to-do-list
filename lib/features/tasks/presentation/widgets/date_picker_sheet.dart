import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../shared/presentation/widgets/app_bottom_sheet.dart';

/// What the date selector returns.
///
/// A single value object: the caller cannot forget that clearing the date also
/// has to drop the time, and `dueAt == null` is enough to mean "no date".
@immutable
class TaskDueDate {
  const TaskDueDate({this.date, this.time, this.isAllDay = true});

  /// Day, normalised to local midnight.
  final DateTime? date;

  /// Time of day; `null` when the task is all-day.
  final TimeOfDay? time;

  final bool isAllDay;

  bool get isEmpty => date == null;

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

  /// Reads back the value stored on a task.
  static TaskDueDate of(DateTime? dueAt, {bool isAllDay = true}) {
    if (dueAt == null) {
      return const TaskDueDate();
    }
    final DateTime local = dueAt.toLocal();
    return TaskDueDate(
      date: DateTime(local.year, local.month, local.day),
      time: isAllDay ? null : TimeOfDay(hour: local.hour, minute: local.minute),
      isAllDay: isAllDay,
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
      builder: (BuildContext sheetContext) =>
          DatePickerSheet(initial: initial),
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

  @override
  void initState() {
    super.initState();
    final DateTime today = DateTime.now();
    final DateTime? initial = widget.initial.date;
    _selected = initial;
    _time = widget.initial.time;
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

  void _clear() {
    Navigator.of(context).pop(const TaskDueDate());
  }

  void _confirm() {
    Navigator.of(context).pop(
      TaskDueDate(
        date: _selected,
        time: _time,
        isAllDay: _time == null,
      ),
    );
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
        Material(
          color: colors.surface,
          shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            leading: const Icon(Icons.schedule, size: AppSizes.icon),
            title: Text(l10n.fieldTime),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Text(
                  _time == null
                      ? l10n.priorityNone
                      : _time!.format(context),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const Icon(Icons.chevron_right, size: AppSizes.iconSmall),
              ],
            ),
            onTap: _selected == null ? null : _pickTime,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        TextButton(
          onPressed: _clear,
          child: Text(
            l10n.commonClear,
            style: TextStyle(color: colors.danger),
          ),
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
