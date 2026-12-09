import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/localization/localization_providers.dart';
import 'package:taskflow/core/theme/app_colors.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/features/focus/data/focus_providers.dart';
import 'package:taskflow/features/focus/data/focus_session_repository.dart';
import 'package:taskflow/features/focus/domain/focus_session.dart';
import 'package:taskflow/features/focus/presentation/focus_page.dart';
import 'package:taskflow/features/tasks/data/task_providers.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

/// A repository that only keeps what the screen writes, so the test asserts on
/// what the timer actually persists.
class _RecordingRepository implements FocusSessionRepository {
  final List<FocusSession> recorded = <FocusSession>[];

  @override
  Stream<List<FocusSession>> watchAll() =>
      Stream<List<FocusSession>>.value(recorded);

  @override
  Future<void> add({
    required String kind,
    required DateTime startedAt,
    required DateTime endedAt,
    required int seconds,
    String? taskId,
  }) async {
    recorded.add(
      FocusSession(
        id: 'recorded-${recorded.length}',
        kind: kind,
        startedAt: startedAt,
        endedAt: endedAt,
        seconds: seconds,
        taskId: taskId,
      ),
    );
  }

  @override
  Future<void> delete(String id) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _RecordingRepository repository;

  setUp(() {
    repository = _RecordingRepository();
  });

  Future<void> pumpFocus(WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          focusSessionRepositoryProvider.overrideWithValue(repository),
          allTasksProvider.overrideWith(
            (Ref ref) => Stream<List<Task>>.value(const <Task>[]),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: appSupportedLocales,
          theme: AppTheme.light(AppColors.defaultAccent),
          home: const FocusPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('records a finished Pomodoro', (WidgetTester tester) async {
    await pumpFocus(tester);

    // The shortest length the sheet offers, then a whole session of it.
    await tester.tap(find.text('Session length'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('10 min'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    for (int second = 0; second < 600; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    await tester.pumpAndSettle();

    expect(repository.recorded, hasLength(1));
    expect(repository.recorded.single.kind, 'pomodoro');
    expect(repository.recorded.single.seconds, 600);
    expect(find.text('Session finished'), findsOneWidget);
    expect(find.text('00:00'), findsOneWidget);

    // Starting again runs a fresh Pomodoro instead of ending on the first tick.
    // The confirmation is left to expire first: it covers the button, and
    // `pumpAndSettle` never settles while the ticker schedules frames.
    await tester.pump(const Duration(seconds: 5));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Start'));
    await tester.pump();
    expect(find.text('10:00'), findsOneWidget);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    expect(repository.recorded, hasLength(1));
  });

  testWidgets('offers Reset only once the session has moved', (
    WidgetTester tester,
  ) async {
    await pumpFocus(tester);

    expect(find.text('Reset'), findsNothing);
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();

    expect(find.text('Reset'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
  });

  testWidgets('records a stopwatch run when it is paused', (
    WidgetTester tester,
  ) async {
    await pumpFocus(tester);

    await tester.tap(find.text('Stopwatch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    // Two minutes, a whole minute at a time: the ticker is periodic, so one
    // pump of each second is what the screen sees.
    for (int minute = 0; minute < 2; minute++) {
      for (int second = 0; second < 60; second++) {
        await tester.pump(const Duration(seconds: 1));
      }
    }
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();

    expect(repository.recorded, hasLength(1));
    expect(repository.recorded.single.kind, 'stopwatch');
    expect(repository.recorded.single.seconds, 120);
  });

  testWidgets('ignores a run stopped before a minute', (
    WidgetTester tester,
  ) async {
    await pumpFocus(tester);

    await tester.tap(find.text('Stopwatch'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Start'));
    for (int second = 0; second < 5; second++) {
      await tester.pump(const Duration(seconds: 1));
    }
    // A five-second run is a misclick, not a session.
    await tester.tap(find.text('Pause'));
    await tester.pumpAndSettle();

    expect(repository.recorded, isEmpty);
    // The time is still on screen, and Reset clears it without recording.
    expect(find.text('00:05'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    expect(find.text('00:00'), findsOneWidget);
    expect(repository.recorded, isEmpty);
  });
}
