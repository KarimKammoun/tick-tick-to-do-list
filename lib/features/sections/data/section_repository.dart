import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids/id_generator.dart';
import '../domain/task_section.dart';

/// Persistence of the Kanban columns of a list (spec section 4, `sections`).
abstract interface class SectionRepository {
  /// Columns of [listId], in their display order.
  Stream<List<TaskSection>> watchByList(String listId);

  Future<TaskSection> create({required String listId, required String name});

  Future<void> rename(String id, String name);

  /// Moves a column one place up or down; the order is kept dense.
  Future<void> move(String id, {required bool up});

  /// Soft delete of a column; its tasks fall back to the default column.
  Future<void> delete(String id);
}

/// Drift implementation of [SectionRepository].
class DriftSectionRepository implements SectionRepository {
  DriftSectionRepository(this._db, {IdGenerator? idGenerator})
    : _ids = idGenerator ?? UuidGenerator();

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Stream<List<TaskSection>> watchByList(String listId) {
    final Selectable<SectionRow> query = _db.select(_db.sections)
      ..where(
        ($SectionsTable row) =>
            row.listId.equals(listId) & row.deletedAt.isNull(),
      )
      ..orderBy(<OrderClauseGenerator<$SectionsTable>>[
        ($SectionsTable row) => OrderingTerm.asc(row.sortOrder),
        ($SectionsTable row) => OrderingTerm.asc(row.name),
      ]);
    return query.watch().map(
      (List<SectionRow> rows) =>
          rows.map(TaskSection.fromRow).toList(growable: false),
    );
  }

  @override
  Future<TaskSection> create({
    required String listId,
    required String name,
  }) async {
    final String id = _ids.next();
    final DateTime now = DateTime.now().toUtc();
    final int nextOrder = await _lastOrder(listId) + 1;
    await _db
        .into(_db.sections)
        .insert(
          SectionsCompanion.insert(
            id: id,
            listId: listId,
            name: name,
            sortOrder: Value<int>(nextOrder),
            updatedAt: Value<DateTime>(now),
          ),
        );
    return TaskSection(
      id: id,
      listId: listId,
      name: name,
      sortOrder: nextOrder,
      updatedAt: now,
    );
  }

  @override
  Future<void> rename(String id, String name) {
    return (_db.update(_db.sections)
          ..where(($SectionsTable row) => row.id.equals(id)))
        .write(
          SectionsCompanion(
            name: Value<String>(name),
            updatedAt: Value<DateTime>(DateTime.now().toUtc()),
          ),
        );
  }

  @override
  Future<void> move(String id, {required bool up}) async {
    final SectionRow? row = await (_db.select(
      _db.sections,
    )..where(($SectionsTable row) => row.id.equals(id))).getSingleOrNull();
    if (row == null) {
      return;
    }
    final List<SectionRow> siblings = await (_db.select(_db.sections)
          ..where(
            ($SectionsTable sibling) =>
                sibling.listId.equals(row.listId) &
                sibling.deletedAt.isNull(),
          )
          ..orderBy(<OrderClauseGenerator<$SectionsTable>>[
            ($SectionsTable sibling) => OrderingTerm.asc(sibling.sortOrder),
            ($SectionsTable sibling) => OrderingTerm.asc(sibling.name),
          ]))
        .get();
    final int index = siblings.indexWhere(
      (SectionRow sibling) => sibling.id == id,
    );
    final int target = index + (up ? -1 : 1);
    if (index < 0 || target < 0 || target >= siblings.length) {
      return;
    }
    final SectionRow swapped = siblings[target];
    final DateTime now = DateTime.now().toUtc();
    await (_db.update(_db.sections)
          ..where(($SectionsTable section) => section.id.equals(id)))
        .write(
          SectionsCompanion(
            sortOrder: Value<int>(swapped.sortOrder),
            updatedAt: Value<DateTime>(now),
          ),
        );
    await (_db.update(_db.sections)
          ..where(($SectionsTable section) => section.id.equals(swapped.id)))
        .write(
          SectionsCompanion(
            sortOrder: Value<int>(row.sortOrder),
            updatedAt: Value<DateTime>(now),
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    final DateTime now = DateTime.now().toUtc();
    // `tasks.section_id` is declared `ON DELETE SET NULL`, but this is a soft
    // delete: the tasks have to be detached by hand, otherwise they keep
    // pointing at a column no board shows any more.
    await (_db.update(_db.tasks)
          ..where(($TasksTable row) => row.sectionId.equals(id)))
        .write(const TasksCompanion(sectionId: Value<String?>(null)));
    await (_db.update(_db.sections)
          ..where(($SectionsTable row) => row.id.equals(id)))
        .write(
          SectionsCompanion(
            deletedAt: Value<DateTime>(now),
            updatedAt: Value<DateTime>(now),
          ),
        );
  }

  Future<int> _lastOrder(String listId) async {
    final List<SectionRow> rows = await (_db.select(_db.sections)
          ..where(
            ($SectionsTable row) =>
                row.listId.equals(listId) & row.deletedAt.isNull(),
          ))
        .get();
    int highest = -1;
    for (final SectionRow row in rows) {
      if (row.sortOrder > highest) {
        highest = row.sortOrder;
      }
    }
    return highest;
  }
}
