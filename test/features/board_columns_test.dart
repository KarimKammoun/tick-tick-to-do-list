import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/board/presentation/board_columns.dart';
import 'package:taskflow/features/sections/domain/task_section.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/domain/task_status.dart';

/// The column layout is what the Kanban screen shows, and it is pure: these
/// tests pin the order of the columns and of the cards without pumping a
/// widget.
void main() {
  Task task(
    String id, {
    String title = 'Task',
    String? sectionId,
    int sortOrder = 0,
    TaskStatus status = TaskStatus.todo,
  }) {
    return Task(
      id: id,
      title: title,
      sectionId: sectionId,
      sortOrder: sortOrder,
      status: status,
    );
  }

  TaskSection section(String id, String name, int order) {
    return TaskSection(id: id, listId: 'list-1', name: name, sortOrder: order);
  }

  List<BoardColumn> build({
    List<TaskSection> sections = const <TaskSection>[],
    List<Task> open = const <Task>[],
    List<Task> done = const <Task>[],
  }) {
    return buildBoardColumns(
      sections: sections,
      openTasks: open,
      doneTasks: done,
      defaultColumnTitle: 'To do',
      completedColumnTitle: 'Completed',
    );
  }

  group('insertionOrder', () {
    test('puts a dropped card between its two new neighbours', () {
      final List<Task> column = <Task>[
        task('a', sortOrder: 10),
        task('c', sortOrder: 30),
      ];
      // Dropped above 'c' but below 'a' when its source column is elsewhere.
      expect(insertionOrder(column, task('x', sortOrder: 99), 1), 20);
    });

    test('ignores the dragged card when it is already in the column', () {
      final List<Task> column = <Task>[
        task('a', sortOrder: 10),
        task('b', sortOrder: 20),
        task('c', sortOrder: 30),
      ];
      // 'a' dropped on the last slot: it must land after 'c', not compute a gap
      // against its own position.
      expect(insertionOrder(column, column.first, 3), 32);
      // 'c' dropped on the first slot: before 'a'.
      expect(insertionOrder(column, column.last, 0), 9);
    });

    test('a move downwards within the column still lands below', () {
      final List<Task> column = <Task>[
        task('a', sortOrder: 10),
        task('b', sortOrder: 20),
        task('c', sortOrder: 30),
      ];
      // 'a' dropped between 'b' and 'c'.
      expect(insertionOrder(column, column.first, 2), 25);
    });

    test('starts an empty column at zero', () {
      expect(insertionOrder(const <Task>[], task('x'), 0), 0);
    });

    test('separates cards written with the same order', () {
      final List<Task> column = <Task>[
        task('a', sortOrder: 10),
        task('b', sortOrder: 10),
      ];
      expect(insertionOrder(column, task('x'), 1), 11);
    });
  });

  group('buildBoardColumns', () {
    test('lays out the default column, the sections, then Completed', () {
      final List<BoardColumn> columns = build(
        sections: <TaskSection>[
          section('s1', 'Doing', 0),
          section('s2', 'Review', 1),
        ],
      );

      expect(columns.map((BoardColumn column) => column.title), <String>[
        'To do',
        'Doing',
        'Review',
        'Completed',
      ]);
      expect(columns.first.isDefault, isTrue);
      expect(columns.last.isCompleted, isTrue);
      // Only a stored section can be renamed or moved.
      expect(columns.last.sectionId, isNull);
      expect(columns[1].sectionId, 's1');
    });

    test('puts a task in the column of its section', () {
      final List<BoardColumn> columns = build(
        sections: <TaskSection>[section('s1', 'Doing', 0)],
        open: <Task>[
          task('a', title: 'Inbox work'),
          task('b', title: 'Started', sectionId: 's1'),
        ],
      );

      expect(columns[0].tasks.map((Task value) => value.id), <String>['a']);
      expect(columns[1].tasks.map((Task value) => value.id), <String>['b']);
    });

    test('orders the cards of a column by sort order', () {
      final List<BoardColumn> columns = build(
        open: <Task>[
          task('third', sortOrder: 30),
          task('first', sortOrder: 10),
          task('second', sortOrder: 20),
        ],
      );

      expect(columns.first.tasks.map((Task value) => value.id), <String>[
        'first',
        'second',
        'third',
      ]);
    });

    test('sends the done tasks to the completed column', () {
      final List<BoardColumn> columns = build(
        open: <Task>[task('open')],
        done: <Task>[task('done', status: TaskStatus.done, sortOrder: 1)],
      );

      expect(columns.first.tasks.single.id, 'open');
      expect(columns.last.tasks.single.id, 'done');
    });

    test('falls back to the default column when the section is gone', () {
      // A task can keep a section id after the section was deleted, or point at
      // a section of another list: it must not vanish from the board.
      final List<BoardColumn> columns = build(
        sections: <TaskSection>[section('s1', 'Doing', 0)],
        open: <Task>[
          task('orphan', sectionId: 'deleted-section', sortOrder: 5),
          task('plain', sortOrder: 1),
        ],
      );

      expect(columns.first.tasks.map((Task value) => value.id), <String>[
        'plain',
        'orphan',
      ]);
    });
  });
}
