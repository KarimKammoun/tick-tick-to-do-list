import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/localization/localization_providers.dart';
import 'package:taskflow/core/theme/app_colors.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/features/focus/data/focus_providers.dart';
import 'package:taskflow/features/focus/domain/focus_session.dart';
import 'package:taskflow/features/focus/presentation/focus_stats_page.dart';

/// The statistics screen mounted with its stream pinned, in the two layouts of
/// Annexe C.10: the phone one and the two-column one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  FocusSession session({
    String id = 's1',
    String kind = 'pomodoro',
    DateTime? start,
    int minutes = 25,
    String? taskTitle,
  }) {
    final DateTime now = DateTime.now();
    final DateTime startedAt =
        start ?? DateTime(now.year, now.month, now.day, 12);
    return FocusSession(
      id: id,
      kind: kind,
      startedAt: startedAt,
      endedAt: startedAt.add(Duration(minutes: minutes)),
      seconds: minutes * 60,
      taskTitle: taskTitle,
    );
  }

  Future<void> pumpStats(
    WidgetTester tester, {
    List<FocusSession> sessions = const <FocusSession>[],
    Size size = const Size(420, 900),
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          focusSessionsProvider.overrideWith(
            (Ref ref) => Stream<List<FocusSession>>.value(sessions),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: appSupportedLocales,
          theme: AppTheme.light(AppColors.defaultAccent),
          home: const FocusStatsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the empty record before any session', (
    WidgetTester tester,
  ) async {
    await pumpStats(tester);

    expect(find.text('Statistics'), findsOneWidget);
    // Two cards show "0 Pomodoros", the other two show "0 min".
    expect(find.text('0 Pomodoros'), findsNWidgets(2));
    expect(find.text('0 min'), findsNWidgets(2));
    expect(find.textContaining('No session recorded yet'), findsOneWidget);
    expect(find.text('Last 7 days'), findsOneWidget);
  });

  testWidgets('fills the four cards and the record', (
    WidgetTester tester,
  ) async {
    final DateTime now = DateTime.now();
    final DateTime noon = DateTime(now.year, now.month, now.day, 12);
    await pumpStats(
      tester,
      sessions: <FocusSession>[
        session(id: 'a', start: noon, minutes: 25),
        session(
          id: 'b',
          kind: 'stopwatch',
          start: noon,
          minutes: 90,
          taskTitle: 'Write the report',
        ),
      ],
    );

    // One Pomodoro today, and a Pomodoro plus the stopwatch in total.
    expect(find.text('1 Pomodoro'), findsNWidgets(2));
    // Today's duration and the total are the same: both sessions are today.
    expect(find.text('1 h 55 min'), findsNWidgets(2));
    expect(find.text('25 min'), findsOneWidget);
    expect(find.text('1 h 30 min'), findsOneWidget);
    expect(find.text('Write the report'), findsOneWidget);
    expect(find.textContaining('No session recorded yet'), findsNothing);
  });

  testWidgets('keeps the record beside the cards on a wide window', (
    WidgetTester tester,
  ) async {
    await pumpStats(
      tester,
      size: const Size(1280, 1000),
      sessions: <FocusSession>[session(taskTitle: 'Design review')],
    );

    // The two columns of the mock-up: the cards on the left of the record.
    final double cards = tester.getCenter(find.text('Today\'s Pomos')).dx;
    final double record = tester.getCenter(find.text('Focus record')).dx;
    expect(cards, lessThan(record));
    expect(find.text('Design review'), findsOneWidget);
  });
}
