// TEMPORARY diagnostic file. It captures the exceptions raised while the
// desktop shell mounts and prints them as `::error::` annotations.
// Delete this file once the failures are understood.
import 'package:flutter/foundation.dart';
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

  testWidgets('diag desktop exceptions', (WidgetTester tester) async {
    final List<FlutterErrorDetails> caught = <FlutterErrorDetails>[];
    final FlutterExceptionHandler? previous = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      caught.add(details);
    };
    addTearDown(() => FlutterError.onError = previous);

    tester.view.physicalSize = const Size(1400, 900);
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
    try {
      await tester.pumpAndSettle();
    } on Object catch (error) {
      annotate('PUMP_FAILED', error);
    }

    annotate('CAUGHT_COUNT', caught.length);
    for (int index = 0; index < caught.length; index++) {
      final FlutterErrorDetails details = caught[index];
      annotate('EXC_$index', details.exception.toString());
      final String context = details.context?.toString() ?? '';
      if (context.isNotEmpty) {
        annotate('CTX_$index', context);
      }
      final String stack = details.stack?.toString() ?? '';
      // First frames only: enough to see which widget builds the error.
      annotate('STACK_$index', stack.split('\n').take(9).join(' << '));
    }
  });
}
