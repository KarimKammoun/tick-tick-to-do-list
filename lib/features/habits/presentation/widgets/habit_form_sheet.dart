import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../shared/presentation/widgets/app_bottom_sheet.dart';
import '../../data/habit_providers.dart';
import '../../data/habit_repository.dart';
import '../../domain/habit.dart';
import '../../domain/habit_schedule.dart';

/// Create / edit form of a habit (spec 5.10: name, icon, colour, frequency,
/// daily goal).
///
/// The frequency is a row of seven day toggles rather than a free-form rule:
/// the specification only asks which days the habit repeats on, and the three
/// presets cover the common cases in one tap.
class HabitFormSheet extends ConsumerStatefulWidget {
  const HabitFormSheet({this.habit, super.key});

  /// Habit being edited; `null` creates a new one.
  final Habit? habit;

  /// Returns `true` when something was saved.
  static Future<bool?> show(BuildContext context, {Habit? habit}) {
    return AppBottomSheet.show<bool>(
      context,
      builder: (BuildContext sheetContext) => HabitFormSheet(habit: habit),
    );
  }

  @override
  ConsumerState<HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends ConsumerState<HabitFormSheet> {
  late final TextEditingController _name = TextEditingController(
    text: widget.habit?.name ?? '',
  );
  late Color _color = widget.habit == null
      ? AppColors.accentPalette.first
      : Color(widget.habit!.color);
  late int _weekdays = widget.habit?.weekdays ?? HabitSchedule.all;
  late int _goal = widget.habit?.dailyGoal ?? 1;
  bool _showError = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    if (_weekdays == 0) {
      // A habit due no day would never show up: refuse instead of saving one
      // that silently disappears.
      setState(() => _showError = true);
      return;
    }
    final HabitRepository repository = ref.read(habitRepositoryProvider);
    final Habit? existing = widget.habit;
    if (existing == null) {
      await repository.create(
        name: name,
        color: _color.toARGB32(),
        weekdays: _weekdays,
        dailyGoal: _goal,
      );
    } else {
      await repository.update(
        existing.id,
        name: name,
        color: _color.toARGB32(),
        weekdays: _weekdays,
        dailyGoal: _goal,
      );
    }
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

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
              widget.habit == null ? l10n.habitsAdd : l10n.habitsEdit,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            TextField(
              controller: _name,
              autofocus: widget.habit == null,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.habitsNameLabel,
                errorText: _showError ? l10n.habitsNameRequired : null,
              ),
              onChanged: (_) {
                if (_showError) {
                  setState(() => _showError = false);
                }
              },
              onSubmitted: (_) => _save(),
            ),
            const SizedBox(height: AppSpacing.md),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (final Color color in AppColors.accentPalette)
                  InkResponse(
                    onTap: () => setState(() => _color = color),
                    radius: AppSizes.accentSwatch / 2,
                    child: Container(
                      width: AppSizes.accentSwatchSelected,
                      height: AppSizes.accentSwatchSelected,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        border: color == _color
                            ? Border.all(
                                color: context.colors.textPrimary,
                                width: 2,
                              )
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(
              l10n.habitsFrequency,
              style: Theme.of(context).textTheme.labelLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xs,
              children: <Widget>[
                for (int weekday = 1; weekday <= 7; weekday++)
                  _WeekdayToggle(
                    weekday: weekday,
                    isSelected: HabitSchedule.isDue(_weekdays, weekday),
                    onTap: () => setState(() {
                      _weekdays = HabitSchedule.toggle(_weekdays, weekday);
                    }),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: <Widget>[
                ActionChip(
                  label: Text(l10n.habitsPresetEveryDay),
                  onPressed: () =>
                      setState(() => _weekdays = HabitSchedule.all),
                ),
                ActionChip(
                  label: Text(l10n.habitsPresetWeekdays),
                  onPressed: () =>
                      setState(() => _weekdays = HabitSchedule.weekdays),
                ),
                ActionChip(
                  label: Text(l10n.habitsPresetWeekend),
                  onPressed: () =>
                      setState(() => _weekdays = HabitSchedule.weekend),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    l10n.habitsDailyGoal,
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                ),
                IconButton(
                  onPressed: _goal > 1
                      ? () => setState(() => _goal -= 1)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$_goal',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                IconButton(
                  onPressed: _goal < 20
                      ? () => setState(() => _goal += 1)
                      : null,
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: <Widget>[
                if (widget.habit != null)
                  TextButton(
                    onPressed: _delete,
                    style: TextButton.styleFrom(
                      foregroundColor: context.colors.danger,
                    ),
                    child: Text(l10n.commonDelete),
                  ),
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text(l10n.commonCancel),
                ),
                const SizedBox(width: AppSpacing.sm),
                FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _delete() async {
    final Habit? habit = widget.habit;
    if (habit == null) {
      return;
    }
    await ref.read(habitRepositoryProvider).delete(habit.id);
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }
}

/// One day of the frequency row: the initial letter, filled when selected.
class _WeekdayToggle extends StatelessWidget {
  const _WeekdayToggle({
    required this.weekday,
    required this.isSelected,
    required this.onTap,
  });

  final int weekday;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    // `DateFormat.E` of a reference week, so the initials follow the language
    // instead of being hardcoded.
    final String label = DateFormat.E(
      Localizations.localeOf(context).toLanguageTag(),
    ).format(DateTime(2024, 1, weekday));

    return InkResponse(
      onTap: onTap,
      radius: AppSizes.icon,
      child: Container(
        width: AppSizes.icon + AppSpacing.md,
        height: AppSizes.icon + AppSpacing.md,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: isSelected
              ? context.colors.accentedColor
              : context.colors.input,
          shape: BoxShape.circle,
        ),
        child: Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: isSelected
                ? context.colors.onRail
                : context.colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
