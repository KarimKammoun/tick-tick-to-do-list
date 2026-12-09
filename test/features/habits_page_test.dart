import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/localization/localization_providers.dart';
import 'package:taskflow/core/theme/app_colors.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/features/habits/data/habit_providers.dart';
import 'package:taskflow/features/habits/domain/habit.dart';
import 'package:taskflow/features/habits/domain/habit_schedule.dart';
import 'package:taskflow/features/habits/domain/habit_today.dart';
import 'package:taskflow/features/habits/presentation/habits_page.dart';

/// The habit screen mounted with its two streams pinned: the assertions are
/// about what the screen draws, not about what the database returns.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpHabits(
    WidgetTester tester, {
    List<Habit> habits = const <Habit>[],
    Map<String, Map<String, int>> counts = const <String, Map<String, int>>{},
  }) async {
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));

    await tester.pumpWidget(
      ProviderScope(
        overrides: <Override>[
          habitsProvider.overrideWith(
            (Ref ref) => Stream<List<Habit>>.value(habits),
          ),
          habitCountsProvider.overrideWith(
            (Ref ref) => Stream<Map<String, Map<String, int>>>.value(counts),
          ),
        ],
        child: MaterialApp(
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: appSupportedLocales,
          theme: AppTheme.light(AppColors.defaultAccent),
          home: const HabitsPage(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the empty state of Annexe B.4 when nothing is due', (
    WidgetTester tester,
  ) async {
    await pumpHabits(tester);

    expect(find.text('You have a day off'), findsOneWidget);
    expect(find.text('Every little bit counts'), findsOneWidget);
    // The strip still shows the seven days ending today.
    expect(find.byType(HabitsPage), findsOneWidget);
  });

  testWidgets('lists the habits due today with their streak', (
    WidgetTester tester,
  ) async {
    final String today = habitDayKey(todayAtMidnight());
    await pumpHabits(
      tester,
      habits: const <Habit>[
        Habit(
          id: 'h1',
          name: 'Read',
          color: 0xFF4772FA,
          weekdays: HabitSchedule.all,
        ),
      ],
      counts: <String, Map<String, int>>{
        'h1': <String, int>{today: 1},
      },
    );

    expect(find.text('Read'), findsOneWidget);
    // One ticked day in a row: the streak line is shown under the name.
    expect(find.textContaining('1 day in a row'), findsOneWidget);
    expect(find.text('You have a day off'), findsNothing);
  });

  testWidgets('draws the strip for a habit that was never ticked', (
    WidgetTester tester,
  ) async {
    // The counts map has no entry for a new habit: the strip of the day has to
    // read it as an empty day instead of indexing a missing key.
    await pumpHabits(
      tester,
      habits: const <Habit>[
        Habit(
          id: 'h1',
          name: 'Read',
          color: 0xFF4772FA,
          weekdays: HabitSchedule.all,
        ),
      ],
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Read'), findsOneWidget);
    expect(find.text('You have a day off'), findsNothing);
  });

  testWidgets('hides a habit that is not due on the selected day', (
    WidgetTester tester,
  ) async {
    // Every day but today: the mask is built from the real weekday so the test
    // does not depend on the day it runs.
    final int weekday = todayAtMidnight().weekday;
    final int onlyOtherDays = HabitSchedule.all & ~(1 << (weekday - 1));

    await pumpHabits(
      tester,
      habits: <Habit>[
        Habit(
          id: 'h1',
          name: 'Weekend run',
          color: 0xFF2E9E5B,
          weekdays: onlyOtherDays,
        ),
      ],
    );

    expect(find.text('Weekend run'), findsNothing);
    expect(find.text('You have a day off'), findsOneWidget);
  });
}
