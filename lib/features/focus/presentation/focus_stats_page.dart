import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/localization_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../shared/presentation/widgets/page_scaffold.dart';
import '../data/focus_providers.dart';
import '../domain/focus_session.dart';
import '../domain/focus_stats.dart';

/// Statistics of Annexe C.10: the four "Overview" cards, a week of focused
/// time, then the focus record grouped by date.
///
/// On a wide window the cards and the chart sit on the left and the record on
/// the right, which is the two-column layout of the mock-up; on a phone the
/// same blocks are stacked.
class FocusStatsPage extends ConsumerWidget {
  const FocusStatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final List<FocusSession> sessions =
        ref.watch(focusSessionsProvider).value ?? const <FocusSession>[];
    // Local calendar day, so "today" is the day of the device, not UTC.
    final DateTime today = FocusStatistics.dayOf(DateTime.now());
    final FocusStats stats = FocusStatistics.overview(sessions, today: today);
    final bool isWide =
        MediaQuery.sizeOf(context).width >= AppBreakpoints.desktop;

    final Widget summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        _Cards(stats: stats),
        const SizedBox(height: AppSpacing.lg),
        _WeekChart(
          seconds: FocusStatistics.dailySeconds(sessions, today: today),
          today: today,
        ),
      ],
    );
    final Widget record = _Record(days: FocusStatistics.byDay(sessions));

    return PageScaffold(
      title: context.l10n.focusStats,
      body: isWide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  flex: 4,
                  child: SingleChildScrollView(
                    padding: AppSpacing.screenPadding,
                    child: summary,
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(
                  flex: 5,
                  child: SingleChildScrollView(
                    padding: AppSpacing.screenPadding,
                    child: record,
                  ),
                ),
              ],
            )
          : ListView(
              padding: AppSpacing.screenPadding,
              children: <Widget>[
                summary,
                const SizedBox(height: AppSpacing.xl),
                record,
              ],
            ),
    );
  }
}

/// The four cards of the mock-up, two by two.
class _Cards extends StatelessWidget {
  const _Cards({required this.stats});

  final FocusStats stats;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double gap = AppSpacing.sm;
        final double width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: <Widget>[
            SizedBox(
              width: width,
              child: _StatCard(
                label: l10n.focusTodayPomos,
                value: l10n.focusPomoCount(stats.todayPomos),
              ),
            ),
            SizedBox(
              width: width,
              child: _StatCard(
                label: l10n.focusTodayDuration,
                value: formatFocusDuration(context, stats.todaySeconds),
              ),
            ),
            SizedBox(
              width: width,
              child: _StatCard(
                label: l10n.focusTotalPomos,
                value: l10n.focusPomoCount(stats.totalPomos),
              ),
            ),
            SizedBox(
              width: width,
              child: _StatCard(
                label: l10n.focusTotalDuration,
                value: formatFocusDuration(context, stats.totalSeconds),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    );
  }
}

/// Focused time of the last seven days, one bar per day, today in the accent
/// colour and the others in the grey of the mock-up.
class _WeekChart extends StatelessWidget {
  const _WeekChart({required this.seconds, required this.today});

  /// Seven values, oldest first, the last one being today.
  final List<int> seconds;
  final DateTime today;

  /// Height of the tallest bar; a floor keeps a single short session from
  /// drawing a bar that fills the whole chart.
  static const double _maxBar = 96;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final String locale = Localizations.localeOf(context).toLanguageTag();
    int highest = 0;
    for (final int value in seconds) {
      if (value > highest) {
        highest = value;
      }
    }

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            context.l10n.focusLast7Days,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.md),
          SizedBox(
            height: _maxBar + AppSpacing.xl,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                for (int index = 0; index < seconds.length; index++)
                  Expanded(
                    child: Builder(
                      builder: (BuildContext context) {
                        final int value = seconds[index];
                        final DateTime day = today.subtract(
                          Duration(days: seconds.length - 1 - index),
                        );
                        final bool isToday = index == seconds.length - 1;
                        final double height = highest == 0
                            ? 0
                            : (value / highest) * _maxBar;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            Container(
                              height: height < 2 && value > 0 ? 2 : height,
                              margin: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.xxs,
                              ),
                              decoration: BoxDecoration(
                                color: isToday
                                    ? colors.accentedColor
                                    : colors.priorityNone,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(AppRadius.xs),
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                            Text(
                              DateFormat.E(locale).format(day),
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    color: isToday
                                        ? colors.accentedColor
                                        : colors.textSecondary,
                                  ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Focus record" of the mock-up: one block per day, one row per session with
/// its time range, its task and its duration.
class _Record extends StatelessWidget {
  const _Record({required this.days});

  final List<FocusDay> days;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    if (days.isEmpty) {
      return EmptyStateView(
        icon: Icons.timelapse,
        message: context.l10n.focusRecordEmpty,
      );
    }
    final String locale = Localizations.localeOf(context).toLanguageTag();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          context.l10n.focusRecord,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        for (final FocusDay day in days) ...<Widget>[
          const SizedBox(height: AppSpacing.md),
          Text(
            DateFormat.MMMd(locale).format(day.day),
            style: Theme.of(
              context,
            ).textTheme.labelLarge?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final FocusSession session in day.sessions)
            _SessionRow(session: session, locale: locale),
        ],
      ],
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session, required this.locale});

  final FocusSession session;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final DateFormat time = DateFormat.Hm(locale);
    final String range =
        '${time.format(session.startedAt.toLocal())} - '
        '${time.format(session.endedAt.toLocal())}';

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs),
            child: Icon(
              session.kind == 'pomodoro'
                  ? Icons.timelapse
                  : Icons.timer_outlined,
              size: AppSizes.iconSmall,
              color: colors.accentedColor,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  range,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                ),
                if (session.taskTitle != null)
                  Text(
                    session.taskTitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            formatFocusDuration(context, session.seconds),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

/// "24 min" under an hour, "7 h 24 min" above, through the ARB strings so the
/// three languages agree on the units.
String formatFocusDuration(BuildContext context, int seconds) {
  final int minutes = (seconds / 60).round();
  final AppLocalizations l10n = context.l10n;
  if (minutes < 60) {
    return l10n.focusDurationShort(minutes);
  }
  // `gen-l10n` orders the positional parameters alphabetically, whatever the
  // order of the placeholders in the ARB: (minutes, hours).
  return l10n.focusDurationHours(minutes % 60, minutes ~/ 60);
}
