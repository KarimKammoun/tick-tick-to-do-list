import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/ids/id_generator.dart';
import '../domain/focus_session.dart';

/// Persistence of the focus sessions (Annexe C.10).
abstract interface class FocusSessionRepository {
  /// Every session, most recent first, with the title of its task resolved.
  Stream<List<FocusSession>> watchAll();

  /// Records a finished session. A session too short to mean anything is
  /// dropped by the caller, not here.
  Future<void> add({
    required String kind,
    required DateTime startedAt,
    required DateTime endedAt,
    required int seconds,
    String? taskId,
  });

  Future<void> delete(String id);
}

/// Drift implementation of [FocusSessionRepository].
class DriftFocusSessionRepository implements FocusSessionRepository {
  DriftFocusSessionRepository(this._db, {IdGenerator? idGenerator})
    : _ids = idGenerator ?? UuidGenerator();

  final AppDatabase _db;
  final IdGenerator _ids;

  @override
  Stream<List<FocusSession>> watchAll() {
    final JoinedSelectStatement<HasResultSet, dynamic> query = _db
        .select(_db.focusSessions)
        .join(<Join<HasResultSet, dynamic>>[
          leftOuterJoin(
            _db.tasks,
            _db.tasks.id.equalsExp(_db.focusSessions.taskId),
          ),
        ]);
    query.orderBy(<OrderingTerm>[
      OrderingTerm.desc(_db.focusSessions.startedAt),
    ]);
    return query.watch().map((List<TypedResult> rows) {
      return <FocusSession>[
        // A deleted session leaves the record, but the row stays for the
        // synchronisation of step 4.
        for (final TypedResult row in rows)
          if (row.readTable(_db.focusSessions).deletedAt == null)
            FocusSession.fromRow(
              row.readTable(_db.focusSessions),
              taskTitle: row.readTableOrNull(_db.tasks)?.title,
            ),
      ];
    });
  }

  @override
  Future<void> add({
    required String kind,
    required DateTime startedAt,
    required DateTime endedAt,
    required int seconds,
    String? taskId,
  }) async {
    final DateTime now = DateTime.now().toUtc();
    await _db
        .into(_db.focusSessions)
        .insert(
          FocusSessionsCompanion.insert(
            id: _ids.next(),
            kind: Value<String>(kind),
            taskId: Value<String?>(taskId),
            startedAt: startedAt.toUtc(),
            endedAt: endedAt.toUtc(),
            seconds: seconds,
            updatedAt: Value<DateTime>(now),
          ),
        );
  }

  @override
  Future<void> delete(String id) async {
    final DateTime now = DateTime.now().toUtc();
    await (_db.update(
      _db.focusSessions,
    )..where(($FocusSessionsTable row) => row.id.equals(id))).write(
      FocusSessionsCompanion(
        deletedAt: Value<DateTime>(now),
        updatedAt: Value<DateTime>(now),
      ),
    );
  }
}
