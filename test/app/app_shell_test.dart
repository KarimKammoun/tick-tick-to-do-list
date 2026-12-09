import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/app/app.dart';
import 'package:taskflow/core/database/app_database.dart';
import 'package:taskflow/core/database/database_providers.dart';
import 'package:taskflow/core/settings/app_settings.dart';
import 'package:taskflow/core/settings/settings_providers.dart';
import 'package:taskflow/core/settings/settings_repository.dart';
import 'package:taskflow/core/theme/app_colors.dart';
import 'package:taskflow/core/theme/app_theme_extension.dart';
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

import '../data/test_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;

  setUp(() {
    database = openTestDatabase();
  });

  tearDown(() async {
    await database.close();
  });

  /// Pumps the whole application on an in-memory database and resets the
  /// appearance settings between tests.
  Future<void> pumpApp(WidgetTester tester, Size window) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    // Unmounting inside the test is what keeps drift quiet: the page streams
    // are cancelled while the fake clock still owns the timers, instead of
    // during the binding's own teardown, where a cancellation scheduled on a
    // timer surfaces as "a Timer is still pending".
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          settingsRepositoryProvider.overrideWithValue(
            SharedPreferencesSettingsRepository(preferences),
          ),
          appDatabaseProvider.overrideWithValue(database),
          // The sidebar watches the lists through a stream; feeding it a
          // fixed value keeps `pumpAndSettle` from waiting on the (animated)
          // loading state.
          // The task pages stream their rows from drift. Those queries are
          // cancelled on a timer when the tree goes away, which the binding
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
            (Ref ref, String? listId) =>
                Stream<List<Task>>.value(const <Task>[]),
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
        child: const TaskFlowApp(),
      ),
    );
    await tester.pumpAndSettle();
    // The task list page opens its own drift query. Its first rows can land
    // after the first settle, and a query still in flight when the next test
    // replaces the tree leaves a timer behind, reported as "a Timer is still
    // pending". One more turn lets it complete here.
    await tester.pump(Duration.zero);
    await tester.pumpAndSettle();
  }

  group('Shell', () {
    testWidgets('mobile layout shows five icon-only destinations', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, const Size(400, 800));

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationDestination), findsNWidgets(5));
      // Annexe A: the bottom bar carries icons only, never text.
      expect(
        Theme.of(
          tester.element(find.byType(NavigationBar)),
        ).navigationBarTheme.labelBehavior,
        NavigationDestinationLabelBehavior.alwaysHide,
      );
    });

    testWidgets('the fifth destination opens the side menu', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, const Size(400, 800));

      await tester.tap(find.byIcon(Icons.more_horiz).first);
      await tester.pumpAndSettle();

      expect(find.byType(Drawer), findsOneWidget);
      expect(find.text('Settings'), findsWidgets);
      expect(find.text('Inbox'), findsWidgets);
    });

    testWidgets('desktop layout uses the four zones above 1000 px', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, const Size(1400, 900));

      expect(find.byType(NavigationBar), findsNothing);
      // Zone 2 (sidebar) and zone 4 (detail panel) are both visible.
      expect(find.text('Inbox'), findsWidgets);
      expect(find.text('Task details'), findsOneWidget);
    });

    testWidgets('tablet layout keeps the rail but drops the detail panel', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, const Size(800, 900));

      expect(find.byType(NavigationBar), findsNothing);
      expect(find.text('Task details'), findsNothing);
      expect(find.text('Inbox'), findsWidgets);
    });

    testWidgets('navigates to the calendar branch', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, const Size(400, 800));

      await tester.tap(find.byIcon(Icons.calendar_today_outlined).first);
      await tester.pumpAndSettle();

      expect(find.text('Calendar'), findsWidgets);
    });
  });

  group('Appearance settings', () {
    testWidgets('switching to dark mode applies the dark tokens', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, const Size(500, 1000));

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(NavigationBar)),
        listen: false,
      );
      await container
          .read(appSettingsProvider.notifier)
          .setThemeMode(AppThemeMode.dark);
      await tester.pumpAndSettle();

      final ThemeData theme = Theme.of(
        tester.element(find.byType(NavigationBar)),
      );
      expect(theme.brightness, Brightness.dark);
      expect(
        theme.extension<AppColorsTheme>()!.colors.background,
        AppColors.dark().background,
      );
    });

    testWidgets('the accent colour drives the primary colour', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, const Size(500, 1000));

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(NavigationBar)),
        listen: false,
      );
      await container
          .read(appSettingsProvider.notifier)
          .setAccentColor(const Color(0xFF3FA796));
      await tester.pumpAndSettle();

      final ThemeData theme = Theme.of(
        tester.element(find.byType(NavigationBar)),
      );
      expect(theme.colorScheme.primary, isNot(AppColors.defaultAccent));
      expect(
        theme.extension<AppColorsTheme>()!.colors.accentedColor,
        theme.colorScheme.primary,
      );
    });

    testWidgets('the compact density reaches the theme', (
      WidgetTester tester,
    ) async {
      await pumpApp(tester, const Size(500, 1000));

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(NavigationBar)),
        listen: false,
      );
      await container
          .read(appSettingsProvider.notifier)
          .setDensity(AppDensity.compact);
      await tester.pumpAndSettle();

      final ThemeData theme = Theme.of(
        tester.element(find.byType(NavigationBar)),
      );
      expect(theme.visualDensity, VisualDensity.compact);
    });

    testWidgets('choosing a language translates the interface', (
      WidgetTester tester,
    ) async {
      // The desktop layout shows the sidebar entry, which is the cheapest
      // visible string to check outside of the bottom bar (icon only).
      await pumpApp(tester, const Size(1400, 900));
      expect(find.text('Settings'), findsWidgets);

      final ProviderContainer container = ProviderScope.containerOf(
        tester.element(find.byType(TaskFlowApp)),
        listen: false,
      );
      // The choice goes through the remembered settings, not through a
      // transient provider, so that it survives a restart.
      await container.read(appSettingsProvider.notifier).setLanguage('fr');
      await tester.pumpAndSettle();

      expect(container.read(appSettingsProvider).languageCode, 'fr');
      expect(find.text('Paramètres'), findsWidgets);
      expect(find.text('Settings'), findsNothing);
    });
  });
}
