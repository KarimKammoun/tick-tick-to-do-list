import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids/id_generator.dart';
import '../domain/habit.dart';

/// Persistence of habits and of their daily ticks (spec 5.10).
abstract interface class HabitRepository {
  /// Habits in display order; archived ones are hidden unless asked for.
  Stream<List<Habit>> watchAll({bool includeArchived = false});

  /// Every ticked day of every habit, as `habitId -> (day -> count)`.
  ///
  /// One query for the whole screen: a habit board shows the streaks of all its
  /// habits on the same day strip, so watching each habit separately would open
  /// one query per habit.
  Stream<Map<String, Map<String, int>>> watchCounts();

  Future<Habit?> findById(String id);

  Future<Habit> create({
    required String name,
    required int color,
    String icon = 'check',
    int dailyGoal = 1,
    int weekdays = 0x7F,
  });

  Future<void> update(
    String id, {
    String? name,
    String? icon,
    int? color,
    int? dailyGoal,
    int? weekdays,
    bool? isArchived,
  });

  /// Adds one tick to [day] (`yyyy-MM-dd`), or removes one when [delta] is -1.
  ///
  /// Returns the count left for that day, so the caller can react without
  /// re-reading the table.
  Future<int> tick(String habitId, String day, {int delta = 1});

  /// Soft delete of a habit; its ticks go with it.
  Future<void> delete(String id);
}

/// Drift implementation of [HabitRepository].
class DriftHabitRepository implements HabitRepository {
  DriftHabitRepository(this._db, {IdGenerator? idGenerator})
    : _ids = idGenerator ?? UuidGenerator();

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Stream<List<Habit>> watchAll({bool includeArchived = false}) {
    final Selectable<HabitRow> query = _db.select(_db.habits)
      ..where(($HabitsTable row) {
        final Expression<bool> alive = row.deletedAt.isNull();
        return includeArchived
            ? alive
            : alive & row.isArchived.equals(false);
      })
      ..orderBy(<OrderClauseGenerator<$HabitsTable>>[
        ($HabitsTable row) => OrderingTerm.asc(row.sortOrder),
        ($HabitsTable row) => OrderingTerm.asc(row.name),
      ]);
    return query.watch().map(
      (List<HabitRow> rows) => <Habit>[
        for (final HabitRow row in rows) Habit.fromRow(row),
      ],
    );
  }

  @override
  Stream<Map<String, Map<String, int>>> watchCounts() {
    final Selectable<HabitLogRow> query = _db.select(_db.habitLogs)
      ..where(($HabitLogsTable row) => row.deletedAt.isNull());
    return query.watch().map((List<HabitLogRow> rows) {
      final Map<String, Map<String, int>> byHabit =
          <String, Map<String, int>>{};
      for (final HabitLogRow row in rows) {
        (byHabit[row.habitId] ??= <String, int>{})[row.day] = row.count;
      }
      return byHabit;
    });
  }

  @override
  Future<Habit?> findById(String id) async {
    final HabitRow? row = await (_db.select(
      _db.habits,
    )..where(($HabitsTable row) => row.id.equals(id))).getSingleOrNull();
    return row == null ? null : Habit.fromRow(row);
  }

  @override
  Future<Habit> create({
    required String name,
    required int color,
    String icon = 'check',
    int dailyGoal = 1,
    int weekdays = 0x7F,
  }) async {
    final String id = _ids.next();
    final DateTime now = DateTime.now().toUtc();
    await _db
        .into(_db.habits)
        .insert(
          HabitsCompanion.insert(
            id: id,
            name: name,
            color: color,
            icon: Value<String>(icon),
            dailyGoal: Value<int>(dailyGoal),
            weekdays: Value<int>(weekdays),
            sortOrder: Value<int>(await _nextSortOrder()),
            updatedAt: Value<DateTime>(now),
          ),
        );
    return Habit(
      id: id,
      name: name,
      icon: icon,
      color: color,
      dailyGoal: dailyGoal,
      weekdays: weekdays,
      updatedAt: now,
    );
  }

  @override
  Future<void> update(
    String id, {
    String? name,
    String? icon,
    int? color,
    int? dailyGoal,
    int? weekdays,
    bool? isArchived,
  }) async {
    await (_db.update(
      _db.habits,
    )..where(($HabitsTable row) => row.id.equals(id))).write(
      HabitsCompanion(
        name: name == null ? const Value<String>.absent() : Value<String>(name),
        icon: icon == null ? const Value<String>.absent() : Value<String>(icon),
        color: color == null
            ? const Value<int>.absent()
            : Value<int>(color),
        dailyGoal: dailyGoal == null
            ? const Value<int>.absent()
            : Value<int>(dailyGoal),
        weekdays: weekdays == null
            ? const Value<int>.absent()
            : Value<int>(weekdays),
        isArchived: isArchived == null
            ? const Value<bool>.absent()
            : Value<bool>(isArchived),
        updatedAt: Value<DateTime>(DateTime.now().toUtc()),
      ),
    );
  }

  @override
  Future<int> tick(String habitId, String day, {int delta = 1}) async {
    final DateTime now = DateTime.now().toUtc();
    final HabitLogRow? existing = await (_db.select(_db.habitLogs)..where(
          ($HabitLogsTable row) =>
              row.habitId.equals(habitId) & row.day.equals(day),
        ))
        .getSingleOrNull();

    if (existing == null) {
      final int count = delta > 0 ? delta : 0;
      if (count == 0) {
        return 0;
      }
      await _db
          .into(_db.habitLogs)
          .insert(
            HabitLogsCompanion.insert(
              id: _ids.next(),
              habitId: habitId,
              day: day,
              count: Value<int>(count),
              updatedAt: Value<DateTime>(now),
            ),
          );
      return count;
    }

    final int count = (existing.count + delta).clamp(0, 999);
    await (_db.update(_db.habitLogs)
          ..where(($HabitLogsTable row) => row.id.equals(existing.id)))
        .write(
          HabitLogsCompanion(
            count: Value<int>(count),
            updatedAt: Value<DateTime>(now),
          ),
        );
    return count;
  }

  @override
  Future<void> delete(String id) async {
    final DateTime now = DateTime.now().toUtc();
    await (_db.update(_db.habitLogs)
          ..where(($HabitLogsTable row) => row.habitId.equals(id)))
        .write(
          HabitLogsCompanion(
            deletedAt: Value<DateTime>(now),
            updatedAt: Value<DateTime>(now),
          ),
        );
    await (_db.update(_db.habits)
          ..where(($HabitsTable row) => row.id.equals(id)))
        .write(
          HabitsCompanion(
            deletedAt: Value<DateTime>(now),
            updatedAt: Value<DateTime>(now),
          ),
        );
  }

  Future<int> _nextSortOrder() async {
    final List<HabitRow> rows = await _db.select(_db.habits).get();
    int highest = 0;
    for (final HabitRow row in rows) {
      if (row.sortOrder > highest) {
        highest = row.sortOrder;
      }
    }
    return highest + 1;
  }
}
