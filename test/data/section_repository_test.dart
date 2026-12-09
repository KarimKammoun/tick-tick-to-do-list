import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/database/app_database.dart';
import 'package:taskflow/features/lists/data/list_repository.dart';
import 'package:taskflow/features/sections/data/section_repository.dart';
import 'package:taskflow/features/sections/domain/task_section.dart';
import 'package:taskflow/features/tasks/data/task_repository.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

import 'test_database.dart';

/// Persistence of the Kanban columns, and the two moves the board performs:
/// a card changes column, and a card changes place inside its column.
void main() {
  late AppDatabase database;
  late DriftSectionRepository sections;
  late DriftTaskRepository tasks;
  late DriftListRepository lists;
  late String listId;

  setUp(() async {
    database = openTestDatabase();
    sections = DriftSectionRepository(database);
    tasks = DriftTaskRepository(database);
    lists = DriftListRepository(database);
    listId = (await lists.create(
      name: 'Work',
      color: const Color(0xFF4772FA),
      icon: 'list',
    )).id;
  });

  tearDown(() async {
    await database.close();
  });

  group('DriftSectionRepository', () {
    test('creates columns in insertion order', () async {
      await sections.create(listId: listId, name: 'Doing');
      await sections.create(listId: listId, name: 'Review');

      final List<TaskSection> stored = await sections.watchByList(listId).first;
      expect(
        stored.map((TaskSection section) => section.name),
        <String>['Doing', 'Review'],
      );
    });

    test('renames a column', () async {
      final TaskSection section = await sections.create(
        listId: listId,
        name: 'Doing',
      );
      await sections.rename(section.id, 'In review');

      final List<TaskSection> stored = await sections.watchByList(listId).first;
      expect(stored.single.name, 'In review');
    });

    test('moves a column left and right', () async {
      final TaskSection first = await sections.create(
        listId: listId,
        name: 'A',
      );
      await sections.create(listId: listId, name: 'B');

      await sections.move(first.id, up: false);
      List<TaskSection> stored = await sections.watchByList(listId).first;
      expect(
        stored.map((TaskSection section) => section.name),
        <String>['B', 'A'],
      );

      await sections.move(first.id, up: true);
      stored = await sections.watchByList(listId).first;
      expect(
        stored.map((TaskSection section) => section.name),
        <String>['A', 'B'],
      );
    });

    test('moving past the end is a no-op', () async {
      final TaskSection only = await sections.create(
        listId: listId,
        name: 'A',
      );
      await sections.move(only.id, up: true);

      final List<TaskSection> stored = await sections.watchByList(listId).first;
      expect(stored.single.name, 'A');
    });

    test('dropping a card into a column moves it there', () async {
      final TaskSection doing = await sections.create(
        listId: listId,
        name: 'Doing',
      );
      final Task card = await tasks.create(title: 'Ship', listId: listId);
      expect(card.sectionId, isNull);

      await tasks.moveToSection(card.id, doing.id);
      Task? moved = await tasks.findById(card.id);
      expect(moved!.sectionId, doing.id);

      await tasks.moveToSection(card.id, null);
      moved = await tasks.findById(card.id);
      expect(moved!.sectionId, isNull);
    });

    test('an explicit order is what the board reads back', () async {
      final Task card = await tasks.create(title: 'Ship', listId: listId);
      await tasks.setSortOrder(card.id, 42);

      final Task? stored = await tasks.findById(card.id);
      expect(stored!.sortOrder, 42);
    });

    test('deleting a column detaches its tasks', () async {
      final TaskSection doing = await sections.create(
        listId: listId,
        name: 'Doing',
      );
      final Task card = await tasks.create(title: 'Ship', listId: listId);
      await tasks.moveToSection(card.id, doing.id);

      await sections.delete(doing.id);

      expect(await sections.watchByList(listId).first, isEmpty);
      final Task? stored = await tasks.findById(card.id);
      expect(stored, isNotNull);
      expect(stored!.sectionId, isNull);
    });
  });
}
