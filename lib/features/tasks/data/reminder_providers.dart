import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/reminder_schedule.dart';
import '../domain/reminder_scheduler.dart';
import '../domain/task.dart';
import 'task_providers.dart';

/// The reminder port, overridden by tests and by a real notification adapter
/// once one is allowed.
final Provider<ReminderScheduler> reminderSchedulerProvider =
    Provider<ReminderScheduler>((Ref ref) {
      return const NoopReminderScheduler();
    });

/// Keeps the pending reminders in line with the stored tasks.
///
/// Rewritten from scratch on every change of the task list: the port replaces
/// what it holds, so a task that is ticked, rescheduled or deleted loses its
/// reminder without any bookkeeping here. Nothing is scheduled before the first
/// emission, which is why loading the page is also the moment the reminders are
/// restored (spec 5.5).
final Provider<ReminderScheduleSync> reminderScheduleSyncProvider =
    Provider<ReminderScheduleSync>((Ref ref) {
      return ReminderScheduleSync(ref);
    });

/// Bridge between the task stream and the reminder port.
///
/// A plain class rather than a provider that emits, so the seam stays testable:
/// [refresh] takes the tasks and the moment, schedules, and returns what it
/// scheduled.
class ReminderScheduleSync {
  ReminderScheduleSync(this._ref);

  final Ref _ref;

  /// Schedules the reminders of [tasks] that are still to come after [now].
  Future<List<ScheduledReminder>> refresh(
    List<Task> tasks, {
    DateTime? now,
  }) async {
    final List<ScheduledReminder> upcoming = ReminderSchedule.upcomingOf(
      tasks,
      now ?? DateTime.now().toLocal(),
    );
    await _ref.read(reminderSchedulerProvider).schedule(upcoming);
    return upcoming;
  }
}
