import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/data/reminder_providers.dart';
import 'package:taskflow/features/tasks/domain/reminder_schedule.dart';
import 'package:taskflow/features/tasks/domain/reminder_scheduler.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/domain/task_status.dart';

/// The seam between the tasks and the notification port: the schedule has to
/// reach the port exactly once per change, and only with what is still to come.
void main() {
  late RecordingScheduler scheduler;
  late ProviderContainer container;

  setUp(() {
    scheduler = RecordingScheduler();
    container = ProviderContainer(
      overrides: <Override>[
        reminderSchedulerProvider.overrideWithValue(scheduler),
      ],
    );
    addTearDown(container.dispose);
  });

  Task task({
    String id = 't1',
    DateTime? dueAt,
    List<Duration> reminders = const <Duration>[],
    TaskStatus status = TaskStatus.todo,
  }) {
    return Task(
      id: id,
      title: 'Call the dentist',
      dueAt: dueAt,
      reminders: reminders,
      status: status,
    );
  }

  final DateTime now = DateTime(2026, 11, 25, 9);

  test('hands the upcoming reminders over to the port', () async {
    final List<ScheduledReminder> scheduled = await container
        .read(reminderScheduleSyncProvider)
        .refresh(<Task>[
          task(
            dueAt: DateTime(2026, 11, 25, 18),
            reminders: const <Duration>[Duration(minutes: 30)],
          ),
          task(id: 'done', status: TaskStatus.done, dueAt: now),
        ], now: now);

    expect(scheduled, hasLength(1));
    expect(scheduler.scheduled, <List<ScheduledReminder>>[scheduled]);
    expect(scheduled.single.at, DateTime(2026, 11, 25, 17, 30));
  });

  test('sends an empty list rather than keeping stale reminders', () async {
    await container.read(reminderScheduleSyncProvider).refresh(<Task>[
      task(
        dueAt: DateTime(2026, 11, 25, 18),
        reminders: const <Duration>[Duration(minutes: 30)],
      ),
    ], now: now);
    await container
        .read(reminderScheduleSyncProvider)
        .refresh(const <Task>[], now: now);

    expect(scheduler.scheduled, hasLength(2));
    expect(scheduler.scheduled.last, isEmpty);
  });

  test('the default adapter accepts reminders and does nothing', () async {
    // A container of its own: the one above replaces the port by a double.
    final ProviderContainer plain = ProviderContainer();
    addTearDown(plain.dispose);
    final ReminderScheduler port = plain.read(reminderSchedulerProvider);

    expect(port, isA<NoopReminderScheduler>());
    await port.schedule(const <ScheduledReminder>[]);
    await port.cancelAll();
  });
}

/// Port double: keeps every batch so the test can tell two refreshes apart.
class RecordingScheduler implements ReminderScheduler {
  final List<List<ScheduledReminder>> scheduled = <List<ScheduledReminder>>[];

  @override
  Future<void> schedule(List<ScheduledReminder> upcoming) async {
    scheduled.add(upcoming);
  }

  @override
  Future<void> cancelAll() async {
    scheduled.add(const <ScheduledReminder>[]);
  }
}
