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
import 'package:taskflow/features/lists/data/list_providers.dart';
import 'package:taskflow/features/lists/domain/task_list.dart';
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
    // The sidebar subscribes to a drift stream while the widget tree is being
    // written. Tearing the tree down closes the database, and drift cancels the
    // subscription on a microtask *after* the test has already finished, which
    // `flutter_test` reports as "a Timer is still pending". Draining the event
    // queue here gives that cancellation a chance to run.
    await Future<void>.delayed(Duration.zero);
    await database.close();
    await Future<void>.delayed(Duration.zero);
  });

  Future<GoRouter> pumpRouter(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    late GoRouter router;
    final ProviderContainer container = ProviderContainer(
      overrides: <Override>[
        settingsRepositoryProvider.overrideWithValue(
          _MemorySettingsRepository(),
        ),
        appDatabaseProvider.overrideWithValue(database),
        // Fixed list stream: the sidebar must not stay in its loading state,
        // which would keep `pumpAndSettle` waiting forever.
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
        AppRoutes.focus,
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
