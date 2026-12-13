import 'task.dart';

/// What ticking a task produced.
///
/// A repeating task is not only ticked: its next occurrence is created in the
/// same transaction, so the views have to know both rows at once. [next] is
/// `null` for a task that does not repeat, and for the last occurrence of a
/// series that ends after a given count.
class TaskCompletion {
  const TaskCompletion({required this.task, this.next});

  /// The occurrence that was ticked.
  final Task task;

  /// The occurrence that was created, if any.
  final Task? next;

  bool get hasNext => next != null;
}
