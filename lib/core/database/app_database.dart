import 'package:drift/drift.dart';

import 'database_connection.dart';
import 'database_tables.dart';

part 'app_database.g.dart';

/// Local SQLite database of the application.
///
/// Declares the schema of spec section 4 (`folders`, `lists`, `tasks` with
/// `parent_id`, `tags`, `task_tags`, `sections`), then the habit tables and the
/// focus sessions of step 6, together with the shared synchronisation columns
/// (UUID, `updated_at`, `deleted_at`). Queries live in the repositories of each
/// feature.
///
/// `app_database.g.dart` is the output of `dart run build_runner build`
/// (drift_dev) and is **not** committed: the workflows regenerate it before
/// analysing, testing and compiling, so it always matches this file and the
/// version of drift actually resolved. Never write it by hand - a hand-written
/// copy drifted from drift_dev and broke the Android and Windows builds.
@DriftDatabase(
  tables: <Type>[
    Folders,
    Lists,
    Sections,
    Tasks,
    Tags,
    TaskTags,
    Habits,
    HabitLogs,
    FocusSessions,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(AppDatabaseConnection connection) : super(connection.open());

  /// Stores every [DateTime] as an ISO-8601 string instead of a UNIX
  /// timestamp.
  ///
  /// The default integer encoding truncates to the second and loses the
  /// `isUtc` flag: `2026-03-01T09:00:00Z` comes back as
  /// `2026-03-01T09:00:00.000` in the local time zone, so a value never equals
  /// the one that was written. The ISO encoding keeps both, which is what the
  /// sync columns (`updated_at`, `deleted_at`) and the due dates need.
  @override
  DriftDatabaseOptions get options =>
      const DriftDatabaseOptions(storeDateTimeAsText: true);

  /// Version 2 adds [Habits] and [HabitLogs], version 3 [FocusSessions],
  /// version 4 the recurrence columns of the tasks.
  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (Migrator migrator) => migrator.createAll(),
    onUpgrade: (Migrator migrator, int from, int to) async {
      // Step 5 shipped version 1: only the habit tables are new, so the upgrade
      // creates them and leaves the existing rows untouched.
      if (from < 2) {
        await migrator.createTable(habits);
        await migrator.createTable(habitLogs);
      }
      // Version 3 adds the focus sessions (step 6, statistics).
      if (from < 3) {
        await migrator.createTable(focusSessions);
      }
      // Version 4 adds the two columns the recurrence of step 3 needs on the
      // existing tasks: the mode of the series and its occurrence count.
      if (from < 4) {
        await migrator.addColumn(tasks, tasks.recurrenceMode);
        await migrator.addColumn(tasks, tasks.recurrenceCount);
      }
    },
    beforeOpen: (OpeningDetails details) async {
      // Foreign keys are off by default in SQLite and must be enabled per
      // connection for `onDelete` actions to run.
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
