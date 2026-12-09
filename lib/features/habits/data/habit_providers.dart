import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_providers.dart';
import '../domain/habit.dart';
import 'habit_repository.dart';

final Provider<HabitRepository> habitRepositoryProvider =
    Provider<HabitRepository>((Ref ref) {
      return DriftHabitRepository(ref.watch(appDatabaseProvider));
    });

/// Habits shown on the habit screen, archived ones hidden.
final StreamProvider<List<Habit>> habitsProvider = StreamProvider<List<Habit>>(
  (Ref ref) => ref.watch(habitRepositoryProvider).watchAll(),
);

/// Ticked days of every habit, `habitId -> (day -> count)`.
final StreamProvider<Map<String, Map<String, int>>> habitCountsProvider =
    StreamProvider<Map<String, Map<String, int>>>(
      (Ref ref) => ref.watch(habitRepositoryProvider).watchCounts(),
    );
