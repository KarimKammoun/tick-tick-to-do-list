import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/localization_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../shared/presentation/widgets/add_task_button.dart';
import '../../../shared/presentation/widgets/page_scaffold.dart';
import '../data/habit_providers.dart';
import '../domain/habit.dart';
import '../domain/habit_today.dart';
import 'widgets/habit_day_strip.dart';
import 'widgets/habit_form_sheet.dart';
import 'widgets/habit_row.dart';

/// Habit screen of Annexe B.4: a strip of the last seven days ending today, the
/// habits due on the selected day with their streak, and an empty state when
/// nothing is due.
///
/// The strip is a horizontal pager: swiping it left goes back into the past,
/// which is how a forgotten day gets ticked. The monthly colouring of spec 5.10
/// belongs to the statistics screen.
class HabitsPage extends ConsumerStatefulWidget {
  const HabitsPage({super.key});

  @override
  ConsumerState<HabitsPage> createState() => _HabitsPageState();
}

class _HabitsPageState extends ConsumerState<HabitsPage> {
  /// Page of the pager that shows today; pages before it are past weeks.
  static const int _todayPage = 100;

  late DateTime _selected = todayAtMidnight();
  late final PageController _pager = PageController(initialPage: _todayPage);

  @override
  void dispose() {
    _pager.dispose();
    super.dispose();
  }

  DateTime _endOfPage(int page) =>
      todayAtMidnight().add(Duration(days: page - _todayPage));

  @override
  Widget build(BuildContext context) {
    final List<Habit> habits =
        ref.watch(habitsProvider).value ?? const <Habit>[];
    final Map<String, Map<String, int>> counts =
        ref.watch(habitCountsProvider).value ??
        const <String, Map<String, int>>{};

    // Newest habit first, as the mock-up lists the habits of the day.
    final List<Habit> dueOnDay = <Habit>[
      for (final Habit habit in habits.reversed)
        if (habit.isDueOn(_selected)) habit,
    ];

    return PageScaffold(
      title: context.l10n.habitsTitle,
      floatingActionButton: AddTaskButton(
        tooltip: context.l10n.habitsAdd,
        onPressed: () => HabitFormSheet.show(context),
      ),
      body: Column(
        children: <Widget>[
          SizedBox(
            height: AppSizes.icon * 2 + AppSpacing.xl,
            child: PageView.builder(
              controller: _pager,
              onPageChanged: (int page) =>
                  setState(() => _selected = _endOfPage(page)),
              itemBuilder: (BuildContext context, int page) => HabitDayStrip(
                end: _endOfPage(page),
                selected: _selected,
                counts: counts,
                habits: habits,
                onSelect: (DateTime day) => setState(() => _selected = day),
              ),
            ),
          ),
          Expanded(
            child: dueOnDay.isEmpty
                ? const HabitEmptyState()
                : ListView.separated(
                    padding: AppSpacing.screenPadding,
                    itemCount: dueOnDay.length,
                    separatorBuilder: (BuildContext context, int index) =>
                        const SizedBox(height: AppSpacing.sm),
                    itemBuilder: (BuildContext context, int index) {
                      final Habit habit = dueOnDay[index];
                      return HabitRow(
                        habit: habit,
                        day: _selected,
                        counts: counts[habit.id] ?? const <String, int>{},
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

/// Empty state of Annexe B.4: the alarm clock on a soft grey shape, "You have a
/// day off" and the grey sub-title. Drawn from the theme tokens rather than
/// shipping the mock-up illustration.
class HabitEmptyState extends StatelessWidget {
  const HabitEmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            SizedBox.square(
              dimension: AppSizes.emptyStateIcon * 3,
              child: Stack(
                alignment: Alignment.center,
                children: <Widget>[
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.divider.withValues(alpha: 0.6),
                        borderRadius: const BorderRadius.all(
                          Radius.circular(AppRadius.xl * 2),
                        ),
                      ),
                    ),
                  ),
                  Icon(
                    Icons.alarm,
                    size: AppSizes.emptyStateIcon * 2,
                    color: colors.accentedColor,
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              context.l10n.habitsFreeDay,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.habitsFreeDaySubtitle,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
