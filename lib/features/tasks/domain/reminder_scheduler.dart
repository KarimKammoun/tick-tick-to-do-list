import 'reminder_schedule.dart';

/// Port through which the application hands reminders to the operating system.
///
/// Step 3 of the specification asks for local notifications, but a notification
/// plugin would be a new dependency, and the project forbids one. The port is
/// therefore defined and wired, and today's only adapter does nothing: the
/// moment a plugin is allowed, one class implementing this interface is enough
/// to make the reminders audible. See `docs/PROGRESS.md`.
abstract interface class ReminderScheduler {
  /// Replaces every pending reminder by [upcoming], which is already sorted and
  /// limited; a task that is done, deleted or without a date raises nothing.
  Future<void> schedule(List<ScheduledReminder> upcoming);

  /// Drops every pending reminder, for instance when the user turns them off.
  Future<void> cancelAll();
}

/// Adapter used while no notification plugin may be added: it accepts the
/// reminders and forgets them, so the wiring can be tested end to end.
class NoopReminderScheduler implements ReminderScheduler {
  const NoopReminderScheduler();

  @override
  Future<void> schedule(List<ScheduledReminder> upcoming) async {}

  @override
  Future<void> cancelAll() async {}
}
