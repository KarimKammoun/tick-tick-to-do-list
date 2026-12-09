import '../../../core/database/app_database.dart';

/// One recorded focus session (Annexe C.10, "Focus Record").
class FocusSession {
  const FocusSession({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.seconds,
    this.kind = 'pomodoro',
    this.taskId,
    this.taskTitle,
  });

  factory FocusSession.fromRow(FocusSessionRow row, {String? taskTitle}) {
    return FocusSession(
      id: row.id,
      kind: row.kind,
      taskId: row.taskId,
      startedAt: row.startedAt,
      endedAt: row.endedAt,
      seconds: row.seconds,
      taskTitle: taskTitle,
    );
  }

  final String id;

  /// `pomodoro` or `stopwatch`.
  final String kind;

  final String? taskId;

  /// Title of the task the session was attached to, read from `tasks` so the
  /// record keeps showing it even after the task is renamed.
  final String? taskTitle;

  final DateTime startedAt;
  final DateTime endedAt;

  /// Focused seconds, pauses excluded.
  final int seconds;

  Duration get duration => Duration(seconds: seconds);

  /// Local calendar day of the start, used to group the record by date.
  DateTime get day {
    final DateTime local = startedAt.toLocal();
    return DateTime(local.year, local.month, local.day);
  }
}
