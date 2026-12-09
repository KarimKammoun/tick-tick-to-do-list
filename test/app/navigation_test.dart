import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/app/router.dart';
import 'package:taskflow/core/database/app_database.dart';
import 'package:taskflow/core/database/database_providers.dart';
import 'package:taskflow/core/localization/localization_providers.dart';
import 'package:taskflow/core/settings/app_settings.dart';
import 'package:taskflow/core/settings/settings_providers.dart';
import 'package:taskflow/core/settings/settings_repository.dart';
import 'package:taskflow/features/focus/data/focus_providers.dart';
import 'package:taskflow/features/focus/domain/focus_session.dart';
import 'package:taskflow/features/habits/data/habit_providers.dart';
import 'package:taskflow/features/habits/domain/habit.dart';
import 'package:taskflow/features/lists/data/list_providers.dart';
import 'package:taskflow/features/lists/domain/task_list.dart';
import 'package:taskflow/features/sections/data/section_providers.dart';
import 'package:taskflow/features/sections/domain/task_section.dart';
import 'package:taskflow/features/tasks/data/task_providers.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/shell/presentation/app_shell.dart';

import '../data/test_database.dart';

/// Settings kept in memory so the router tests do not touch the disk.
class _MemorySettingsRepository implements SettingsRepository {
  AppSettings _settings = const AppSettings();

  @override
  AppSettings read() => _settings;

  @override
  Future<void> write(AppSettings settings) async => _settings = settings;
}

/// Current location of the router.
///
/// `GoRouter.state` is nullable in go_router 14, the delegate configuration is
/// the non-null source of truth for the tests.
String _locationOf(GoRouter router) =>
    router.routerDelegate.currentConfiguration.uri.toString();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;

  setUp(() {
    database = openTestDatabase();
    SharedPreferences.setMockInitialValues(<String, Object>{});
  });

  tearDown(() async {
    await database.close();
  });

  Future<GoRouter> pumpRouter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // Unmounting inside the test is what keeps drift quiet: the page streams
    // are cancelled while the fake clock still owns the timers, instead of
    // during the binding's own teardown, where a cancellation scheduled on a
    // timer surfaces as "a Timer is still pending".
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));

    late GoRouter router;
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        settingsRepositoryProvider.overrideWithValue(
          _MemorySettingsRepository(),
        ),
        appDatabaseProvider.overrideWithValue(database),
        // Fixed list stream: the sidebar must not stay in its loading state,
        // which would keep `pumpAndSettle` waiting forever.
        // The task pages stream their rows from drift. Those queries are
        // cancelled on a timer when the tree goes away, which the test binding
        // reports as "a Timer is still pending" once the sub-list page is
        // mounted at phone width. These tests are about the shell, not about
        // the data, so every task stream is pinned.
        inboxTasksProvider.overrideWith(
          (Ref ref) => Stream<List<Task>>.value(const <Task>[]),
        ),
        todayTasksProvider.overrideWith(
          (Ref ref) => Stream<List<Task>>.value(const <Task>[]),
        ),
        next7DaysTasksProvider.overrideWith(
          (Ref ref) => Stream<List<Task>>.value(const <Task>[]),
        ),
        completedTasksProvider.overrideWith(
          (Ref ref) => Stream<List<Task>>.value(const <Task>[]),
        ),
        tasksByListProvider.overrideWith(
          (Ref ref, String? listId) => Stream<List<Task>>.value(const <Task>[]),
        ),
        allTasksProvider.overrideWith(
          (Ref ref) => Stream<List<Task>>.value(const <Task>[]),
        ),
        focusSessionsProvider.overrideWith(
          (Ref ref) =>
              Stream<List<FocusSession>>.value(const <FocusSession>[]),
        ),
        habitsProvider.overrideWith(
          (Ref ref) => Stream<List<Habit>>.value(const <Habit>[]),
        ),
        habitCountsProvider.overrideWith(
          (Ref ref) => Stream<Map<String, Map<String, int>>>.value(
            const <String, Map<String, int>>{},
          ),
        ),
        sectionsProvider.overrideWith(
          (Ref ref, String listId) =>
              Stream<List<TaskSection>>.value(const <TaskSection>[]),
        ),
        listsProvider.overrideWith(
          (Ref ref) => Stream<List<TaskList>>.value(const <TaskList>[]),
        ),
      ],
    );
    addTearDown(container.dispose);
    router = container.read(routerProvider);
    // The router is created by a plain provider: disposing the container does
    // not close it, so the test does it explicitly.
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: const <Locale>[
            Locale('fr'),
            Locale('en'),
            Locale('ar'),
          ],
          theme: container.read(lightThemeProvider),
          darkTheme: container.read(darkThemeProvider),
          themeMode: ThemeMode.light,
        ),
      ),
    );
    await tester.pumpAndSettle();
    // See app_shell_test: the list page's drift query must have completed
    // before the test ends, or drift cancels it on a later timer.
    await tester.pump(Duration.zero);
    await tester.pumpAndSettle();
    return router;
  }

  group('Router', () {
    testWidgets('starts on the tasks branch', (WidgetTester tester) async {
      final GoRouter router = await pumpRouter(tester);

      expect(_locationOf(router), AppRoutes.tasks);
      expect(find.byType(AppShell), findsOneWidget);
      // The desktop layout has no bottom bar: it uses the icon rail instead.
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('reaches every top-level route', (WidgetTester tester) async {
      final GoRouter router = await pumpRouter(tester);

      for (final String location in <String>[
        AppRoutes.calendar,
        AppRoutes.matrix,
        AppRoutes.habits,
        AppRoutes.focus,
        AppRoutes.focusStats,
        AppRoutes.more,
        AppRoutes.settings,
        AppRoutes.inbox,
        AppRoutes.today,
        AppRoutes.next7Days,
        AppRoutes.completed,
      ]) {
        router.go(location);
        await tester.pumpAndSettle();
        expect(_locationOf(router), location, reason: location);
        expect(tester.takeException(), isNull, reason: location);
      }
    });

    testWidgets('opens a list and a task detail by id', (
      WidgetTester tester,
    ) async {
      final GoRouter router = await pumpRouter(tester);

      final String listLocation = AppRoutes.list('list-1');
      router.go(listLocation);
      await tester.pumpAndSettle();
      expect(_locationOf(router), listLocation);

      final String taskLocation = AppRoutes.task('task-1');
      router.go(taskLocation);
      await tester.pumpAndSettle();
      expect(_locationOf(router), taskLocation);
    });
  });
}
