import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../shared/presentation/widgets/app_bottom_sheet.dart';
import '../../domain/recurrence_rule.dart';

/// Recurrence picker of Annexe B.3, the « Récurrence » row of the date card,
/// covering spec 5.5: frequency, custom interval, weekday pattern, end of the
/// series and the mode of the next occurrence.
///
/// One sheet rather than a menu of sub-sheets: the whole rule fits on a phone
/// screen, and seeing the end and the mode next to the frequency is what makes
/// "every other Monday, ten times" understandable.
class RecurrenceSheet extends StatefulWidget {
  const RecurrenceSheet({
    required this.initial,
    required this.mode,
    this.weekday,
    super.key,
  });

  /// Rule being edited, `null` when the task does not repeat yet.
  final RecurrenceRule? initial;

  final RecurrenceMode mode;

  /// Weekday of the task's due date, used to explain what "every week" means
  /// before the rule is created.
  final int? weekday;

  static Future<RecurrenceChoice?> show(
    BuildContext context, {
    RecurrenceRule? initial,
    RecurrenceMode mode = RecurrenceMode.due,
    int? weekday,
  }) {
    return AppBottomSheet.show<RecurrenceChoice>(
      context,
      builder: (BuildContext sheetContext) =>
          RecurrenceSheet(initial: initial, mode: mode, weekday: weekday),
    );
  }

  @override
  State<RecurrenceSheet> createState() => _RecurrenceSheetState();
}

/// What the recurrence sheet returns: the rule (`null` = never) and the mode.
@immutable
class RecurrenceChoice {
  const RecurrenceChoice({required this.rule, required this.mode});

  final RecurrenceRule? rule;
  final RecurrenceMode mode;
}

class _RecurrenceSheetState extends State<RecurrenceSheet> {
  late RecurrenceFrequency? _frequency = widget.initial?.frequency;
  late int _interval = widget.initial?.interval ?? 1;
  late Set<int> _weekdays = <int>{...?widget.initial?.weekdays};
  late int? _count = widget.initial?.count;
  late RecurrenceMode _mode = widget.mode;

  RecurrenceRule? get _rule {
    final RecurrenceFrequency? frequency = _frequency;
    if (frequency == null) {
      return null;
    }
    return RecurrenceRule(
      frequency: frequency,
      interval: _interval,
      weekdays: _weekdays,
      count: _count,
    );
  }

  void _selectFrequency(RecurrenceFrequency? frequency) {
    setState(() {
      _frequency = frequency;
      // A weekly pattern keeps the due weekday when the user has not chosen
      // any, which is what "every week" means for that task.
      if (frequency == RecurrenceFrequency.weekly &&
          _weekdays.isEmpty &&
          widget.weekday != null) {
        _weekdays = <int>{widget.weekday!};
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppColors colors = context.colors;
    final RecurrenceFrequency? frequency = _frequency;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              l10n.fieldRecurrence,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final (RecurrenceFrequency? value, String label)
                in <(RecurrenceFrequency?, String)>[
                  (null, l10n.recurrenceNever),
                  (RecurrenceFrequency.daily, l10n.recurrenceDaily),
                  (RecurrenceFrequency.weekly, l10n.recurrenceWeekly),
                  (RecurrenceFrequency.monthly, l10n.recurrenceMonthly),
                  (RecurrenceFrequency.yearly, l10n.recurrenceYearly),
                ])
              // A list row rather than a `RadioListTile`: the radio API changed
              // in Flutter 3.32 and the old group/value pair would raise a
              // deprecation hint, which the analysis treats as an error.
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  value == frequency
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: value == frequency
                      ? context.colors.accentedColor
                      : context.colors.textSecondary,
                ),
                title: Text(label),
                onTap: () => _selectFrequency(value),
              ),
            if (frequency != null) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              _IntervalRow(
                interval: _interval,
                unit: _unitLabel(context, frequency),
                onChanged: (int value) => setState(() => _interval = value),
              ),
              if (frequency == RecurrenceFrequency.weekly) ...<Widget>[
                const SizedBox(height: AppSpacing.md),
                Text(
                  l10n.recurrenceOnWeekdays,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                _WeekdayPicker(
                  selected: _weekdays,
                  onToggle: (int weekday) => setState(() {
                    if (_weekdays.contains(weekday)) {
                      _weekdays = <int>{..._weekdays}..remove(weekday);
                    } else {
                      _weekdays = <int>{..._weekdays, weekday};
                    }
                  }),
                ),
              ],
              const SizedBox(height: AppSpacing.md),
              _EndRow(
                count: _count,
                onChanged: (int? value) => setState(() => _count = value),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.recurrenceMode,
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: AppSpacing.xs),
              // Two chips rather than a `SegmentedButton`: the labels are
              // sentences, and a segmented button refuses to wrap them, which
              // overflows a phone in French.
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final RecurrenceMode mode in RecurrenceMode.values)
                    ChoiceChip(
                      label: Text(
                        mode == RecurrenceMode.due
                            ? l10n.recurrenceFromDue
                            : l10n.recurrenceFromCompletion,
                      ),
                      selected: _mode == mode,
                      onSelected: (_) => setState(() => _mode = mode),
                    ),
                ],
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            Container(height: 1, color: colors.divider),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: <Widget>[
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(l10n.commonCancel),
                ),
                const Spacer(),
                FilledButton(
                  onPressed: () => Navigator.of(
                    context,
                  ).pop(RecurrenceChoice(rule: _rule, mode: _mode)),
                  child: Text(l10n.commonSave),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  /// « days » / « weeks » in the language of the interface, agreeing with
  /// the interval shown next to it.
  String _unitLabel(BuildContext context, RecurrenceFrequency frequency) {
    final AppLocalizations l10n = context.l10n;
    return switch (frequency) {
      RecurrenceFrequency.daily => l10n.recurrenceUnitDays(_interval),
      RecurrenceFrequency.weekly => l10n.recurrenceUnitWeeks(_interval),
      RecurrenceFrequency.monthly => l10n.recurrenceUnitMonths(_interval),
      RecurrenceFrequency.yearly => l10n.recurrenceUnitYears(_interval),
    };
  }
}

/// « Every [- 2 +] weeks », the unit agreeing with the number.
class _IntervalRow extends StatelessWidget {
  const _IntervalRow({
    required this.interval,
    required this.unit,
    required this.onChanged,
  });

  final int interval;
  final String unit;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final TextTheme text = Theme.of(context).textTheme;
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xs,
      children: <Widget>[
        Text(context.l10n.recurrenceEveryNumber, style: text.bodyMedium),
        IconButton(
          onPressed: interval > 1 ? () => onChanged(interval - 1) : null,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        Text('$interval', style: text.titleMedium),
        IconButton(
          onPressed: interval < 99 ? () => onChanged(interval + 1) : null,
          icon: const Icon(Icons.add_circle_outline),
        ),
        Text(unit, style: text.bodyMedium),
      ],
    );
  }
}

/// « Ends: never / after N times ».
///
/// A column and not a row: three controls plus two sentences overflow a phone
/// as soon as the language is not English.
class _EndRow extends StatelessWidget {
  const _EndRow({required this.count, required this.onChanged});

  final int? count;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final int value = count ?? 2;
    final TextTheme text = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(l10n.recurrenceEnds, style: text.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: <Widget>[
            ChoiceChip(
              label: Text(l10n.recurrenceEndsNever),
              selected: count == null,
              onSelected: (_) => onChanged(null),
            ),
            IconButton(
              onPressed: () => onChanged(value > 2 ? value - 1 : 2),
              icon: const Icon(Icons.remove_circle_outline),
            ),
            ChoiceChip(
              label: Text(l10n.recurrenceEndsAfter(value)),
              selected: count != null,
              onSelected: (_) => onChanged(value),
            ),
            IconButton(
              onPressed: () => onChanged(value < 99 ? value + 1 : 99),
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ],
    );
  }
}

/// Seven initials, filled when the weekday belongs to the pattern.
class _WeekdayPicker extends StatelessWidget {
  const _WeekdayPicker({required this.selected, required this.onToggle});

  final Set<int> selected;
  final ValueChanged<int> onToggle;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final AppColors colors = context.colors;

    return Row(
      children: <Widget>[
        for (
          int weekday = DateTime.monday;
          weekday <= DateTime.sunday;
          weekday++
        )
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSpacing.xs),
              child: InkResponse(
                onTap: () => onToggle(weekday),
                radius: AppSizes.icon,
                child: Container(
                  height: AppSizes.icon + AppSpacing.lg,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected.contains(weekday)
                        ? colors.accentedColor
                        : colors.input,
                    shape: BoxShape.circle,
                  ),
                  // A reference week: `DateFormat` of 2024-01-01 is a Monday,
                  // so the initial follows the language of the interface.
                  child: Text(
                    DateFormat.E(locale).format(DateTime(2024, 1, weekday)),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: selected.contains(weekday)
                          ? colors.onRail
                          : colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
