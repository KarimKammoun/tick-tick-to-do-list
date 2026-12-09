import '../../../core/database/app_database.dart';

/// Domain model of a Kanban column (spec section 4: `sections`).
///
/// A section belongs to one list; every task can point at it through
/// `tasks.section_id`, and a task without a section sits in the default
/// column of the board.
class TaskSection {
  const TaskSection({
    required this.id,
    required this.listId,
    required this.name,
    this.sortOrder = 0,
    this.updatedAt,
    this.deletedAt,
  });

  factory TaskSection.fromRow(SectionRow row) {
    return TaskSection(
      id: row.id,
      listId: row.listId,
      name: row.name,
      sortOrder: row.sortOrder,
      updatedAt: row.updatedAt,
      deletedAt: row.deletedAt,
    );
  }

  final String id;
  final String listId;
  final String name;
  final int sortOrder;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  bool get isDeleted => deletedAt != null;

  TaskSection copyWith({String? name, int? sortOrder, DateTime? updatedAt}) {
    return TaskSection(
      id: id,
      listId: listId,
      name: name ?? this.name,
      sortOrder: sortOrder ?? this.sortOrder,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt,
    );
  }
}
