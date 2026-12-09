import '../../../core/localization/localization_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/domain/task_priority.dart';
import '../../tasks/domain/task_status.dart';

/// The four quadrants of Annexe A.7, in the order of the Roman numerals.
enum EisenhowerQuadrant {
  urgentImportant,
  notUrgentImportant,
  urgentNotImportant,
  notUrgentNotImportant,
}

/// Classification of Annexe A.7: "le classement automatique suit la priorité
/// (importance) et la date d'échéance (urgence)".
abstract final class Eisenhower {
  /// A task is important when it carries a real priority, and urgent when it is
  /// due within [urgentWindow] — late tasks included.
  static const Duration urgentWindow = Duration(days: 2);

  static bool isImportant(Task task) => task.priority != TaskPriority.none;

  static bool isUrgent(Task task, {DateTime? now}) {
    final DateTime? due = task.dueAt;
    if (due == null) {
      return false;
    }
    final DateTime reference = now ?? DateTime.now();
    return due.toLocal().isBefore(reference.add(urgentWindow));
  }

  static EisenhowerQuadrant of(Task task, {DateTime? now}) {
    final bool important = isImportant(task);
    final bool urgent = isUrgent(task, now: now);
    if (important) {
      return urgent
          ? EisenhowerQuadrant.urgentImportant
          : EisenhowerQuadrant.notUrgentImportant;
    }
    return urgent
        ? EisenhowerQuadrant.urgentNotImportant
        : EisenhowerQuadrant.notUrgentNotImportant;
  }

  /// Splits [tasks] per quadrant: the active ones first, the completed ones
  /// after them, which is the order the mock-up uses.
  static Map<EisenhowerQuadrant, List<Task>> bucket(
    List<Task> tasks, {
    DateTime? now,
  }) {
    final Map<EisenhowerQuadrant, List<Task>> result =
        <EisenhowerQuadrant, List<Task>>{
          for (final EisenhowerQuadrant quadrant in EisenhowerQuadrant.values)
            quadrant: <Task>[],
        };
    final List<Task> active = <Task>[];
    final List<Task> done = <Task>[];
    for (final Task task in tasks) {
      (task.status == TaskStatus.done ? done : active).add(task);
    }
    for (final Task task in <Task>[...active, ...done]) {
      result[of(task, now: now)]!.add(task);
    }
    return result;
  }
}

/// Roman numeral and accent colour of each quadrant: I red, II amber,
/// III blue, IV green (Annexe A.7).
extension EisenhowerQuadrantStyle on EisenhowerQuadrant {
  String get numeral => switch (this) {
    EisenhowerQuadrant.urgentImportant => 'I',
    EisenhowerQuadrant.notUrgentImportant => 'II',
    EisenhowerQuadrant.urgentNotImportant => 'III',
    EisenhowerQuadrant.notUrgentNotImportant => 'IV',
  };

  String label(AppLocalizations l10n) => switch (this) {
    EisenhowerQuadrant.urgentImportant => l10n.matrixUrgentImportant,
    EisenhowerQuadrant.notUrgentImportant => l10n.matrixNotUrgentImportant,
    EisenhowerQuadrant.urgentNotImportant => l10n.matrixUrgentNotImportant,
    EisenhowerQuadrant.notUrgentNotImportant =>
      l10n.matrixNotUrgentNotImportant,
  };
}
