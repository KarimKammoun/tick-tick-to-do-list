import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../domain/habit.dart';
import '../../domain/habit_streak.dart';

/// Strip of Annexe B.4 and C.11: the seven days **ending** on [end], today
/// sitting on the far right, the weekday initial above the number and a small
/// ring under each day showing whether that day was kept.
///
/// The ring is what the PC mock-up draws (a circle under every day with
/// nothing ticked): a full accent ring when every habit due that day was
/// ticked, a partial one otherwise, and an empty ring when nothing was.
class HabitDayStrip extends StatelessWidget {
  const HabitDayStrip({
    required this.end,
    required this.selected,
    required this.counts,
    required this.habits,
    required this.onSelect,
    super.key,
  });

  /// Right-most day of the strip, `today` for the page the screen opens on.
  final DateTime end;

  final DateTime selected;
  final Map<String, Map<String, int>> counts;
  final List<Habit> habits;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).toLanguageTag();
    final AppColors colors = context.colors;

    return Row(
      children: <Widget>[
        for (int offset = 6; offset >= 0; offset--)
          Expanded(
            child: Builder(
              builder: (BuildContext context) {
                final DateTime day = end.subtract(Duration(days: offset));
                final bool isSelected = _sameDay(day, selected);
                final double filled = _fillFor(day);
                return InkResponse(
                  onTap: () => onSelect(day),
                  radius: AppSizes.icon,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Text(
                        DateFormat.E(locale).format(day),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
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
                      _DayRing(filled: filled, isSelected: isSelected),
                    ],
                  ),
                );
              },
            ),
          ),
      ],
    );
  }

  /// Share of the habits due on [day] that were ticked, in `[0, 1]`.
  double _fillFor(DateTime day) {
    int due = 0;
    int met = 0;
    for (final Habit habit in habits) {
      if (!habit.isDueOn(day)) {
        continue;
      }
      due++;
      // A habit that was never ticked has no entry at all in the map: it must
      // read as an empty day, not crash the strip.
      final Map<String, int> days = counts[habit.id] ?? const <String, int>{};
      if (HabitStreaks.isDoneToday(habit, days, today: day)) {
        met++;
      }
    }
    if (due == 0) {
      return 0;
    }
    return met / due;
  }

  static bool _sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;
}

/// Hatched circle of the PC mock-up, filled with the accent as the day fills.
class _DayRing extends StatelessWidget {
  const _DayRing({required this.filled, required this.isSelected});

  final double filled;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    // A plain 0..1 value: an indeterminate `CircularProgressIndicator` (a
    // `null` value) animates forever and would hang `pumpAndSettle` in the
    // widget tests that mount this strip.
    return SizedBox.square(
      dimension: AppSizes.iconSmall * 0.7,
      child: CircularProgressIndicator(
        value: filled,
        strokeWidth: 1.5,
        backgroundColor: colors.divider,
        valueColor: AlwaysStoppedAnimation<Color>(
          isSelected ? colors.textPrimary : colors.accentedColor,
        ),
      ),
    );
  }
}
