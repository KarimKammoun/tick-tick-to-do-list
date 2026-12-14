import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/core/localization/localization_providers.dart';
import 'package:taskflow/core/theme/app_colors.dart';
import 'package:taskflow/core/theme/app_theme.dart';
import 'package:taskflow/features/tasks/domain/recurrence_rule.dart';
import 'package:taskflow/features/tasks/presentation/widgets/date_picker_sheet.dart';
import 'package:taskflow/features/tasks/presentation/widgets/recurrence_sheet.dart';

/// The two rows the date sheet gained in step 3, mounted on their own: the
/// assertions are about the choices on offer, not about the database.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> pumpSheet(WidgetTester tester, Widget sheet) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() => tester.pumpWidget(const SizedBox.shrink()));

    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: appSupportedLocales,
        theme: AppTheme.light(AppColors.defaultAccent),
        home: Scaffold(body: SingleChildScrollView(child: sheet)),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('DatePickerSheet', () {
    testWidgets('shows the three rows of the date options', (
      WidgetTester tester,
    ) async {
      await pumpSheet(
        tester,
        const DatePickerSheet(initial: TaskDueDate(date: null)),
      );

      expect(find.text('Time'), findsOneWidget);
      expect(find.text('Reminder'), findsOneWidget);
      expect(find.text('Repeat'), findsOneWidget);
      // Without a date the rows are inert rather than misleading.
      expect(find.text('None'), findsNWidgets(3));
    });

    testWidgets('reports the reminder and the rule it was given', (
      WidgetTester tester,
    ) async {
      await pumpSheet(
        tester,
        DatePickerSheet(
          initial: TaskDueDate(
            date: DateTime(2026, 11, 25),
            reminders: const <Duration>[Duration(minutes: 30)],
            rule: RecurrenceRule.weekly,
          ),
        ),
      );

      expect(find.text('30 minutes before'), findsOneWidget);
      expect(find.text('Every week'), findsOneWidget);
    });
  });

  group('RecurrenceSheet', () {
    testWidgets('offers the five frequencies of the specification', (
      WidgetTester tester,
    ) async {
      await pumpSheet(
        tester,
        const RecurrenceSheet(initial: null, mode: RecurrenceMode.due),
      );

      expect(find.text('Does not repeat'), findsOneWidget);
      expect(find.text('Every day'), findsOneWidget);
      expect(find.text('Every week'), findsOneWidget);
      expect(find.text('Every month'), findsOneWidget);
      expect(find.text('Every year'), findsOneWidget);
    });

    testWidgets('builds a weekly rule with its weekday and its end', (
      WidgetTester tester,
    ) async {
      RecurrenceChoice? choice;
      await pumpSheet(
        tester,
        Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () async {
              choice = await RecurrenceSheet.show(
                context,
                weekday: DateTime.monday,
              );
            },
            child: const Text('open'),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Every week'));
      await tester.pumpAndSettle();

      // The due weekday is preselected, so "every week" means the same day.
      expect(find.text('On these days'), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(choice, isNotNull);
      expect(
        choice!.rule,
        RecurrenceRule.weekly.copyWith(weekdays: <int>{DateTime.monday}),
      );
      expect(choice!.mode, RecurrenceMode.due);
    });

    testWidgets('picking "does not repeat" clears the rule', (
      WidgetTester tester,
    ) async {
      RecurrenceChoice? choice;
      await pumpSheet(
        tester,
        Builder(
          builder: (BuildContext context) => TextButton(
            onPressed: () async {
              choice = await RecurrenceSheet.show(
                context,
                initial: RecurrenceRule.daily,
              );
            },
            child: const Text('open'),
          ),
        ),
      );

      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Does not repeat'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(choice!.rule, isNull);
    });
  });
}
