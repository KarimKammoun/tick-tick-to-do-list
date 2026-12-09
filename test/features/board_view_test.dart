import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/localization/localization_providers.dart';
import 'package:taskflow/core/theme/app_colors.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/features/board/presentation/widgets/board_view.dart';
import 'package:taskflow/features/lists/data/list_providers.dart';
import 'package:taskflow/features/lists/domain/task_list.dart';
import 'package:taskflow/features/sections/data/section_providers.dart';
import 'package:taskflow/features/sections/domain/task_section.dart';
import 'package:taskflow/features/tasks/data/task_providers.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/domain/task_status.dart';

/// The board is mounted here with every stream pinned, so the test is about the
/// columns drawn on screen and not about the database.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpBoard(
    WidgetTester tester, {
    required List<Task> tasks,
    List<TaskSection> sections = const <TaskSection>[],
  }) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          sectionsProvider.overrideWith(
            (Ref ref, String listId) =>
                Stream<List<TaskSection>>.value(sections),
          ),
          listsProvider.overrideWith(
            (Ref ref) => Stream.value(const <TaskList>[]),
          ),
          tasksByListProvider.overrideWith(
            (Ref ref, String? listId) =>
                Stream<List<Task>>.value(const <Task>[]),
          ),
          allTasksProvider.overrideWith(
            (Ref ref) => Stream<List<Task>>.value(const <Task>[]),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: appSupportedLocales,
          theme: AppTheme.light(AppColors.defaultAccent),
          home: Scaffold(
            body: BoardView(
              listId: 'list-1',
              tasks: tasks,
              listColor: const Color(0xFF4772FA),
              allowAdding: false,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Task task(
    String id, {
    required String title,
    String? sectionId,
    int sortOrder = 0,
    TaskStatus status = TaskStatus.todo,
  }) {
    return Task(
      id: id,
      title: title,
      listId: 'list-1',
      sectionId: sectionId,
      sortOrder: sortOrder,
      status: status,
    );
  }

  testWidgets('renders the default column, the sections and Completed', (
    WidgetTester tester,
  ) async {
    await pumpBoard(
      tester,
      sections: <TaskSection>[
        const TaskSection(id: 's1', listId: 'list-1', name: 'Doing'),
      ],
      tasks: <Task>[task('a', title: 'Inbox work')],
    );

    expect(find.text('To do'), findsOneWidget);
    expect(find.text('Doing'), findsOneWidget);
    expect(find.text('Completed'), findsOneWidget);
    expect(find.text('Inbox work'), findsOneWidget);
  });

  testWidgets('shows a card in the column of its section', (
    WidgetTester tester,
  ) async {
    await pumpBoard(
      tester,
      sections: <TaskSection>[
        const TaskSection(id: 's1', listId: 'list-1', name: 'Doing'),
      ],
      tasks: <Task>[
        task('a', title: 'Inbox work'),
        task('b', title: 'Started', sectionId: 's1'),
      ],
    );

    // The two cards are in two different columns, so their x positions differ.
    final double inboxX = tester.getTopLeft(find.text('Inbox work')).dx;
    final double startedX = tester.getTopLeft(find.text('Started')).dx;
    expect(startedX, greaterThan(inboxX));
  });

  testWidgets('a done task goes to the completed column', (
    WidgetTester tester,
  ) async {
    await pumpBoard(
      tester,
      tasks: <Task>[
        task('done', title: 'Shipped', status: TaskStatus.done),
      ],
    );

    final double completedX = tester.getTopLeft(find.text('Completed')).dx;
    final double cardX = tester.getTopLeft(find.text('Shipped')).dx;
    expect(cardX, greaterThan(completedX));
  });

  testWidgets('an empty board shows its empty state', (
    WidgetTester tester,
  ) async {
    await pumpBoard(tester, tasks: const <Task>[]);

    expect(find.text('No task on this board'), findsOneWidget);
  });
}
