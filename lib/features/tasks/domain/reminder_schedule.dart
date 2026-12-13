import 'task.dart';
import 'task_status.dart';

/// A reminder that is due at some point: the task it belongs to and the moment
/// it should fire.
class ScheduledReminder {
  const ScheduledReminder({
    required this.task,
    required this.at,
    required this.offset,
  });

  final Task task;

  /// Local time the reminder fires.
  final DateTime at;

  /// How long before the due date it fires, which is what the task stores.
  final Duration offset;

  @override
  bool operator ==(Object other) {
    return other is ScheduledReminder &&
        other.task.id == task.id &&
        other.at == at &&
        other.offset == offset;
  }

  @override
  int get hashCode => Object.hash(task.id, at, offset);
}

/// Turns the reminder offsets stored on a task into the moments they fire
/// (spec section 5.4).
///
/// Kept pure and free of any platform call so the rules can be tested: the
/// notification gateway only has to hand these values to the operating system.
abstract final class ReminderSchedule {
  /// Offsets offered by the reminder row of the date sheet, in the order of the
  /// specification: at the due time, then increasingly early.
  static const List<Duration> presets = <Duration>[
    Duration.zero,
    Duration(minutes: 5),
    Duration(minutes: 30),
    Duration(hours: 1),
    Duration(days: 1),
  ];

  /// Reminders of [task] that are still to come after [now], soonest first.
  ///
  /// A reminder attached to a task without a due date is dropped rather than
  /// guessed: there is nothing to be early against. A task that is done, or
  /// deleted, raises no reminder at all.
  static List<ScheduledReminder> upcoming(Task task, DateTime now) {
    final DateTime? due = task.dueAt;
    if (due == null || task.status != TaskStatus.todo || task.isDeleted) {
      return const <ScheduledReminder>[];
    }
    final List<ScheduledReminder> result = <ScheduledReminder>[];
    for (final Duration offset in task.reminders) {
      final DateTime at = due.toLocal().subtract(offset);
      if (at.isAfter(now)) {
        result.add(ScheduledReminder(task: task, at: at, offset: offset));
      }
    }
    result.sort((ScheduledReminder a, ScheduledReminder b) {
      return a.at.compareTo(b.at);
    });
    return result;
  }

  /// Every reminder of [tasks] still to come, soonest first.
  static List<ScheduledReminder> upcomingOf(
    List<Task> tasks,
    DateTime now, {
    int limit = 20,
  }) {
    final List<ScheduledReminder> all =
        <ScheduledReminder>[
          for (final Task task in tasks) ...upcoming(task, now),
        ]..sort((ScheduledReminder a, ScheduledReminder b) {
          return a.at.compareTo(b.at);
        });
    if (all.length <= limit) {
      return all;
    }
    return all.sublist(0, limit);
  }

  /// Adds an offset, keeping the stored order and dropping duplicates: a task
  /// that already says "5 minutes before" must not say it twice.
  static List<Duration> withOffset(List<Duration> current, Duration offset) {
    final Set<Duration> offsets = <Duration>{...current, offset};
    final List<Duration> ordered = offsets.toList()
      ..sort((Duration a, Duration b) => a.compareTo(b));
    return List<Duration>.unmodifiable(ordered);
  }

  static List<Duration> withoutOffset(List<Duration> current, Duration offset) {
    return List<Duration>.unmodifiable(
      current.where((Duration value) => value != offset),
    );
  }
}
