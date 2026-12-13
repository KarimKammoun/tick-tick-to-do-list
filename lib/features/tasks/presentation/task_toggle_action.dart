import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/localization/localization_providers.dart';
import '../domain/task.dart';
import '../domain/task_completion.dart';
import 'task_actions.dart';
import 'task_dates.dart';

/// Ticking a task is the most common gesture of the application, and a
/// repeated task does more than change status: it creates the next occurrence.
/// Keeping the feedback here means every view that ticks a task — the list,
/// the board, the calendar, the matrix, the detail page — explains what just
/// happened, instead of the occurrence appearing out of nowhere.
abstract final class TaskToggleAction {
  static void run(BuildContext context, WidgetRef ref, Task task) {
    final Future<TaskCompletion> completion = ref
        .read(taskActionsProvider.notifier)
        .toggle(task);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final AppLocalizations l10n = context.l10n;
    // Read before the await: the widget may be gone by the time the database
    // answers, and only the messenger and the strings are needed afterwards.
    final String locale = Localizations.localeOf(context).toLanguageTag();
    unawaited(
      completion.then((TaskCompletion result) {
        final DateTime? nextDue = result.next?.dueAt;
        if (nextDue == null) {
          return;
        }
        messenger.showSnackBar(
          SnackBar(
            content: Text(
              l10n.taskNextOccurrence(TaskDates.fullFor(locale, nextDue)),
            ),
          ),
        );
      }),
    );
  }
}
