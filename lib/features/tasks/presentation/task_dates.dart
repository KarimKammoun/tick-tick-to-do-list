import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/localization/localization_providers.dart';
import '../domain/recurrence_rule.dart';
import 'widgets/date_picker_sheet.dart';

/// Date wording of the task views (Annexe A.5): a relative day when the date is
/// close, a short day-month otherwise.
///
/// Formatting lives here, not in the widgets, so that the list, the detail page
/// and the date selector cannot disagree, and so the `intl` locale always
/// follows the language chosen in the settings.
abstract final class TaskDates {
  /// Label shown for [dueAt], e.g. "Today", "Tomorrow", "25 Nov.".
  static String label(BuildContext context, DateTime dueAt) {
    final DateTime local = dueAt.toLocal();
    final DateTime now = DateTime.now();
    final int delta = _dayDelta(now, local);
    final AppLocalizations l10n = context.l10n;
    return switch (delta) {
      0 => l10n.dateToday,
      1 => l10n.dateTomorrow,
      -1 => l10n.dateYesterday,
      _ => _dayMonth(context, local),
    };
  }

  /// Time of day, or nothing when the task is all-day.
  static String? time(BuildContext context, DateTime dueAt, bool isAllDay) {
    if (isAllDay) {
      return null;
    }
    return DateFormat.Hm(_localeName(context)).format(dueAt.toLocal());
  }

  /// Full date used by the detail page, e.g. "Wednesday 25 November 2026".
  static String fullFor(String localeName, DateTime value) {
    return DateFormat.yMMMMEEEEd(localeName).format(value.toLocal());
  }

  /// Same, from a `BuildContext` that is at hand.
  static String full(BuildContext context, DateTime value) {
    return fullFor(_localeName(context), value);
  }

  /// True when the task is late: a due date in the past and not completed.
  static bool isOverdue(DateTime? dueAt) {
    if (dueAt == null) {
      return false;
    }
    final DateTime local = dueAt.toLocal();
    final DateTime now = DateTime.now();
    return local.isBefore(DateTime(now.year, now.month, now.day));
  }

  /// Short label of a repetition, used by the row of a repeated task.
  static String recurrence(BuildContext context, String rule) {
    final RecurrenceRule? parsed = RecurrenceRule.parse(rule);
    if (parsed == null) {
      return '';
    }
    return RecurrenceLabels.of(context, parsed);
  }

  /// Calendar days between two dates, ignoring the time of day.
  static int _dayDelta(DateTime from, DateTime to) {
    final DateTime a = DateTime(from.year, from.month, from.day);
    final DateTime b = DateTime(to.year, to.month, to.day);
    return b.difference(a).inDays;
  }

  static String _dayMonth(BuildContext context, DateTime value) {
    return DateFormat.MMMd(_localeName(context)).format(value);
  }

  /// `intl` works with a locale name, while Flutter only gives us the locale
  /// resolved by the localisations delegate.
  static String _localeName(BuildContext context) {
    return Localizations.localeOf(context).toLanguageTag();
  }
}
