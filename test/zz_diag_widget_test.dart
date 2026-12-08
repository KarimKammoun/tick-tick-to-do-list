// TEMPORARY diagnostic file. It mounts the desktop and tablet shells and prints
// the observed state as `::error::` lines, which the runner turns into GitHub
// check-run annotations (the raw job log is not reachable from here).
// Delete this file once the failures are understood.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:taskflow/app/app.dart';
import 'package:taskflow/core/database/app_database.dart';
import 'package:taskflow/core/database/database_providers.dart';
import 'package:taskflow/core/settings/settings_providers.dart';
import 'package:taskflow/core/settings/settings_repository.dart';
import 'package:taskflow/features/lists/data/list_providers.dart';
import 'package:taskflow/features/lists/domain/task_list.dart';

import 'data/test_database.dart';

void annotate(String title, Object? payload) {
  final String text = payload.toString().replaceAll(RegExp(r'[\r\n]+'), ' | ');
  final String safe = text
      .replaceAll('%', '%25')
      .replaceAll('\r', '%0D')
      .replaceAll('\n', '%0A');
  // ignore: avoid_print
  print('::error title=$title::$safe');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;

  setUp(() {
    database = openTestDatabase();
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpApp(WidgetTester tester, Size window) async {
    tester.view.physicalSize = window;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences preferences = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          settingsRepositoryProvider.overrideWithValue(
            SharedPreferencesSettingsRepository(preferences),
          ),
          appDatabaseProvider.overrideWithValue(database),
          listsProvider.overrideWith(
            (Ref ref) => Stream<List<TaskList>>.value(const <TaskList>[]),
          ),
        ],
        child: const TaskFlowApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('diag desktop', (WidgetTester tester) async {
    await pumpApp(tester, const Size(1400, 900));

    final Object? error = tester.takeException();
    annotate('DESKTOP_EXCEPTION', error);
    annotate('DESKTOP_NAVBAR', find.byType(NavigationBar).evaluate().length);
    annotate('DESKTOP_INBOX', find.text('Inbox').evaluate().length);
    annotate(
      'DESKTOP_TASKDETAILS',
      find.text('Task details').evaluate().length,
    );
    // Dump the texts currently on screen to see what actually rendered.
    final List<String> texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text t) => t.data ?? '')
        .where((String s) => s.isNotEmpty)
        .toList();
    annotate('DESKTOP_TEXTS', texts.join(' / '));
  });

  testWidgets('diag tablet', (WidgetTester tester) async {
    await pumpApp(tester, const Size(800, 900));

    annotate('TABLET_EXCEPTION', tester.takeException());
    annotate('TABLET_NAVBAR', find.byType(NavigationBar).evaluate().length);
    annotate('TABLET_INBOX', find.text('Inbox').evaluate().length);
    annotate(
      'TABLET_TASKDETAILS',
      find.text('Task details').evaluate().length,
    );
    final List<String> texts = tester
        .widgetList<Text>(find.byType(Text))
        .map((Text t) => t.data ?? '')
        .where((String s) => s.isNotEmpty)
        .toList();
    annotate('TABLET_TEXTS', texts.join(' / '));
  });
}
