import '../../sections/domain/task_section.dart';
import '../../tasks/domain/task.dart';

/// One column of the Kanban board: the stored section (when it has one) and the
/// tasks it holds, already ordered.
class BoardColumn {
  const BoardColumn({
    required this.id,
    required this.title,
    required this.tasks,
    this.sectionId,
    this.isCompleted = false,
  });

  /// Stable identifier used by the drag and drop: the section id for a stored
  /// column, a fixed key for the default and completed ones.
  final String id;

  final String title;
  final List<Task> tasks;

  /// `null` for the default column, which holds the tasks that belong to no
  /// section; a stored column is the only kind that can be moved or renamed.
  final String? sectionId;

  /// The "Completed" column: done tasks, read-only.
  final bool isCompleted;

  bool get isDefault => sectionId == null && !isCompleted;
}

/// Identifier of the column that holds the tasks without a section.
const String defaultColumnId = 'column:default';

/// Identifier of the read-only column that lists the done tasks.
const String completedColumnId = 'column:completed';

/// Builds the columns of the board from the stored sections and the tasks of
/// the list.
///
/// Order of the tasks inside a column: the explicit `sortOrder` first, then the
/// due date, then the title. A card therefore keeps a stable place even when
/// two cards share the same sort order, which older rows do.
List<BoardColumn> buildBoardColumns({
  required List<TaskSection> sections,
  required List<Task> openTasks,
  required List<Task> doneTasks,
  required String defaultColumnTitle,
  required String completedColumnTitle,
}) {
  final List<Task> byPosition = List<Task>.of(openTasks)..sort(_compareTasks);

  final List<BoardColumn> columns = <BoardColumn>[
    BoardColumn(
      id: defaultColumnId,
      title: defaultColumnTitle,
      sectionId: null,
      tasks: <Task>[
        for (final Task task in byPosition)
          if (task.sectionId == null) task,
      ],
    ),
  ];

  for (final TaskSection section in sections) {
    columns.add(
      BoardColumn(
        id: section.id,
        title: section.name,
        sectionId: section.id,
        tasks: <Task>[
          for (final Task task in byPosition)
            if (task.sectionId == section.id) task,
        ],
      ),
    );
  }

  // A task can point at a section of another list after a move; those tasks
  // would otherwise disappear from the board, so they fall back to the first
  // column.
  final Set<String> known = <String>{
    for (final TaskSection section in sections) section.id,
  };
  final List<Task> orphans = <Task>[
    for (final Task task in byPosition)
      if (task.sectionId != null && !known.contains(task.sectionId)) task,
  ];
  if (orphans.isNotEmpty) {
    columns[0] = BoardColumn(
      id: columns[0].id,
      title: columns[0].title,
      sectionId: null,
      tasks: <Task>[...columns[0].tasks, ...orphans]..sort(_compareTasks),
    );
  }

  columns.add(
    BoardColumn(
      id: completedColumnId,
      title: completedColumnTitle,
      isCompleted: true,
      tasks: List<Task>.of(doneTasks)..sort(_compareTasks),
    ),
  );

  return columns;
}

int _compareTasks(Task a, Task b) {
  final int byOrder = a.sortOrder.compareTo(b.sortOrder);
  if (byOrder != 0) {
    return byOrder;
  }
  final DateTime? dueA = a.dueAt;
  final DateTime? dueB = b.dueAt;
  if (dueA != null && dueB != null) {
    final int byDue = dueA.compareTo(dueB);
    if (byDue != 0) {
      return byDue;
    }
  }
  if (dueA == null && dueB != null) {
    return 1;
  }
  if (dueA != null && dueB == null) {
    return -1;
  }
  return a.title.toLowerCase().compareTo(b.title.toLowerCase());
}

/// Display order to write on [moved] when it is dropped on the slot [slotIndex]
/// of [columnTasks].
///
/// The dragged card is left out of the column first: dropping it on its own
/// position, or just below it, must not compute a gap against itself. The card
/// then lands between its two new neighbours, so only one row is written
/// instead of the whole column being renumbered.
int insertionOrder(
  List<Task> columnTasks,
  Task moved,
  int slotIndex,
) {
  final List<Task> without = <Task>[
    for (final Task task in columnTasks)
      if (task.id != moved.id) task,
  ]..sort(_compareTasks);
  if (without.isEmpty) {
    return 0;
  }
  // Number of remaining cards that sit above the slot in the displayed column.
  int position = 0;
  for (int index = 0; index < columnTasks.length; index++) {
    if (index >= slotIndex) {
      break;
    }
    if (columnTasks[index].id != moved.id) {
      position++;
    }
  }
  if (position <= 0) {
    return without.first.sortOrder - 1;
  }
  if (position >= without.length) {
    return without.last.sortOrder + 2;
  }
  final int before = without[position - 1].sortOrder;
  final int after = without[position].sortOrder;
  final int gap = after - before;
  // Two cards written with the same order (older rows) leave no gap to halve:
  // push the whole tail by one instead of stacking them again.
  return gap > 1 ? before + gap ~/ 2 : before + 1;
}

/// Payload dragged from one column to another.
class BoardDragData {
  const BoardDragData({
    required this.task,
    required this.sourceColumnId,
    required this.index,
  });

  final Task task;
  final String sourceColumnId;

  /// Position of the card in its column when the drag started.
  final int index;
}
