import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../data/habit_providers.dart';
import '../../data/habit_repository.dart';
import '../../domain/habit.dart';
import '../../domain/habit_streak.dart';
import 'habit_form_sheet.dart';

/// One habit of the selected day: its colour, its name, its streak and a box
/// to tick it.
///
/// Ticking writes one row in `habit_logs` per day and per habit, so a habit
/// with a daily goal above one is ticked several times on the same day and the
/// box fills up until the goal is met.
class HabitRow extends ConsumerWidget {
  const HabitRow({
    required this.habit,
    required this.day,
    required this.counts,
    super.key,
  });

  final Habit habit;

  /// Day being shown, at local midnight.
  final DateTime day;

  /// Ticked days of this habit, `day -> count`.
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppColors colors = context.colors;
    final Color tint = Color(habit.color);
    final int count = counts[habitDayKey(day)] ?? 0;
    final bool met = count >= habit.dailyGoal;
    final HabitStreak streak = HabitStreaks.of(habit, counts, today: day);

    return Material(
      color: colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => HabitFormSheet.show(context, habit: habit),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: <Widget>[
              _TickBox(
                met: met,
                tint: tint,
                isPartial: count > 0 && !met,
                onTap: () => _tick(ref),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      habit.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: met ? colors.textSecondary : colors.textPrimary,
                        decoration: met ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      _meta(context, streak),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (habit.dailyGoal > 1)
                Text(
                  '$count/${habit.dailyGoal}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: tint),
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// "16 days in a row · best 24", or just the current streak when it is
  /// also the best one.
  String _meta(BuildContext context, HabitStreak streak) {
    final AppLocalizations l10n = context.l10n;
    final String current = l10n.habitsStreakDays(streak.current);
    if (streak.best <= streak.current) {
      return current;
    }
    return '$current · ${l10n.habitsBestDays(streak.best)}';
  }

  /// A tap ticks the day, or un-ticks it once the goal is met: the box has two
  /// states, so a mistaken tap can always be undone the same way it was made.
  Future<void> _tick(WidgetRef ref) {
    final HabitRepository repository = ref.read(habitRepositoryProvider);
    final int count = counts[habitDayKey(day)] ?? 0;
    final bool isMet = count >= habit.dailyGoal;
    return repository.tick(
      habit.id,
      habitDayKey(day),
      delta: isMet ? -count : 1,
    );
  }
}

/// Square box of the habit list: empty, half filled while the daily goal is not
/// met yet, filled with the habit colour once it is.
class _TickBox extends StatelessWidget {
  const _TickBox({
    required this.met,
    required this.tint,
    required this.isPartial,
    required this.onTap,
  });

  final bool met;
  final Color tint;
  final bool isPartial;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: onTap,
      radius: AppSizes.icon,
      child: Container(
        width: AppSizes.checkboxSize + AppSpacing.xs,
        height: AppSizes.checkboxSize + AppSpacing.xs,
        decoration: BoxDecoration(
          color: met ? tint : Colors.transparent,
          borderRadius: AppRadius.checkbox,
          border: Border.all(
            color: met || isPartial ? tint : context.colors.priorityNone,
            width: isPartial ? 3 : 2,
          ),
        ),
        child: met
            ? Icon(
                Icons.check,
                size: AppSizes.checkboxSize - AppSpacing.xs,
                color: context.colors.onRail,
              )
            : null,
      ),
    );
  }
}
