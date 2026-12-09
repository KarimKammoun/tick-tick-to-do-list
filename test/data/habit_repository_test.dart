import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/database/app_database.dart';
import 'package:taskflow/features/habits/data/habit_repository.dart';
import 'package:taskflow/features/habits/domain/habit.dart';
import 'package:taskflow/features/habits/domain/habit_schedule.dart';

import 'test_database.dart';

void main() {
  late AppDatabase database;
  late DriftHabitRepository habits;

  setUp(() {
    database = openTestDatabase();
    habits = DriftHabitRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('DriftHabitRepository', () {
    test('creates a habit due every day by default', () async {
      final Habit created = await habits.create(
        name: 'Read',
        color: 0xFF4772FA,
      );

      final List<Habit> stored = await habits.watchAll().first;
      expect(stored.single.name, 'Read');
      expect(stored.single.weekdays, HabitSchedule.all);
      expect(stored.single.dailyGoal, 1);
    });

    test('updates the frequency and the daily goal', () async {
      final Habit created = await habits.create(name: 'Run', color: 0xFF2E9E5B);
      await habits.update(
        created.id,
        weekdays: HabitSchedule.weekend,
        dailyGoal: 2,
      );

      final Habit? stored = await habits.findById(created.id);
      expect(stored!.weekdays, HabitSchedule.weekend);
      expect(stored.dailyGoal, 2);
    });

    test('ticking the same day twice adds up to the goal', () async {
      final Habit created = await habits.create(
        name: 'Water',
        color: 0xFF4772FA,
        dailyGoal: 3,
      );
      const String day = '2026-11-25';

      expect(await habits.tick(created.id, day), 1);
      expect(await habits.tick(created.id, day), 2);
      expect(await habits.tick(created.id, day), 3);

      final Map<String, Map<String, int>> counts = await habits
          .watchCounts()
          .first;
      expect(counts[created.id]![day], 3);
    });

    test('un-ticking cannot go below zero', () async {
      final Habit created = await habits.create(name: 'Stretch', color: 1);
      await habits.tick(created.id, '2026-11-25');
      expect(await habits.tick(created.id, '2026-11-25', delta: -1), 0);
      expect(await habits.tick(created.id, '2026-11-25', delta: -1), 0);
    });

    test('archived habits are hidden unless asked for', () async {
      final Habit created = await habits.create(name: 'Old', color: 1);
      await habits.update(created.id, isArchived: true);

      expect(await habits.watchAll().first, isEmpty);
      expect(await habits.watchAll(includeArchived: true).first, hasLength(1));
    });

    test('deleting a habit hides it and its ticks', () async {
      final Habit created = await habits.create(name: 'Gone', color: 1);
      await habits.tick(created.id, '2026-11-25');

      await habits.delete(created.id);

      expect(await habits.watchAll().first, isEmpty);
      final Map<String, Map<String, int>> counts = await habits
          .watchCounts()
          .first;
      expect(counts, isEmpty);
    });
  });
}
