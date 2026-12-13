// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TaskFlow';

  @override
  String get shellTabTasks => 'Tasks';

  @override
  String get shellTabCalendar => 'Calendar';

  @override
  String get shellTabMatrix => 'Matrix';

  @override
  String get shellTabFocus => 'Focus';

  @override
  String get shellTabMore => 'More';

  @override
  String get navInbox => 'Inbox';

  @override
  String get navToday => 'Today';

  @override
  String get navNext7Days => 'Next 7 Days';

  @override
  String get navCompleted => 'Completed';

  @override
  String get navTrash => 'Trash';

  @override
  String get navLists => 'Lists';

  @override
  String get navNoLists => 'No list yet';

  @override
  String get navSettings => 'Settings';

  @override
  String get navProfile => 'Profile';

  @override
  String get navPremium => 'Premium';

  @override
  String get pageTasksTitle => 'Tasks';

  @override
  String get pageMatrixTitle => 'Matrix';

  @override
  String get pageFocusTitle => 'Focus';

  @override
  String get pageMoreTitle => 'More';

  @override
  String get pageSettingsTitle => 'Settings';

  @override
  String get pageInboxTitle => 'Inbox';

  @override
  String get pageTodayTitle => 'Today';

  @override
  String get pageNext7DaysTitle => 'Next 7 Days';

  @override
  String get pageCompletedTitle => 'Completed';

  @override
  String get pageTaskDetailTitle => 'Task details';

  @override
  String get pageProfileTitle => 'Profile';

  @override
  String get placeholderBody => 'This screen arrives in a later step.';

  @override
  String get settingsAppearanceSection => 'Appearance';

  @override
  String get settingsThemeLight => 'Light';

  @override
  String get settingsThemeDark => 'Dark';

  @override
  String get settingsThemeSystem => 'System';

  @override
  String get settingsAccentSection => 'Accent colour';

  @override
  String get settingsAccentBlue => 'Blue';

  @override
  String get settingsAccentTeal => 'Turquoise';

  @override
  String get settingsAccentViolet => 'Violet';

  @override
  String get settingsAccentGreen => 'Green';

  @override
  String get settingsAccentAmber => 'Amber';

  @override
  String get settingsAccentRed => 'Red';

  @override
  String get settingsAccentPink => 'Pink';

  @override
  String get settingsAccentGraphite => 'Graphite';

  @override
  String get settingsDensitySection => 'Density';

  @override
  String get settingsDensityComfortable => 'Comfortable';

  @override
  String get settingsDensityCompact => 'Compact';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsLanguageSystem => 'System language';

  @override
  String get settingsLanguageFrench => 'Français';

  @override
  String get settingsLanguageEnglish => 'English';

  @override
  String get settingsLanguageArabic => 'العربية';

  @override
  String get settingsSoon => 'Coming in a later step';

  @override
  String get commonAddTask => 'Add task';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldTitlePlaceholder => 'What needs to be done?';

  @override
  String get fieldNotes => 'Note';

  @override
  String get fieldPriority => 'Priority';

  @override
  String get fieldDueDate => 'Date';

  @override
  String get fieldList => 'List';

  @override
  String get fieldTime => 'Time';

  @override
  String get priorityNone => 'None';

  @override
  String get priorityLow => 'Low';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityHigh => 'High';

  @override
  String get commonSave => 'Save';

  @override
  String get commonDelete => 'Delete';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonClose => 'Close';

  @override
  String get commonClear => 'Clear';

  @override
  String get actionAddTask => 'Add a task';

  @override
  String get actionEditTask => 'Edit task';

  @override
  String get actionCreateList => 'New list';

  @override
  String get listNameLabel => 'List name';

  @override
  String get emptyTasksBody => 'Add your first task with the + button.';

  @override
  String get dateToday => 'Today';

  @override
  String get dateTomorrow => 'Tomorrow';

  @override
  String get dateYesterday => 'Yesterday';

  @override
  String get dueDateNone => 'No date';

  @override
  String get detailSubtasks => 'Sub-tasks';

  @override
  String get detailAddSubtask => 'Add a sub-task';

  @override
  String get detailCreatedAt => 'Created';

  @override
  String get detailUpdatedAt => 'Updated';

  @override
  String get completedSection => 'Completed';

  @override
  String get errorTitleRequired => 'A title is required.';

  @override
  String get calendarToday => 'Today';

  @override
  String get calendarThisWeek => 'This week';

  @override
  String get calendarPreviousWeek => 'Previous week';

  @override
  String get calendarNextWeek => 'Next week';

  @override
  String get calendarNoTasks => 'No task this day';

  @override
  String get matrixUrgentImportant => 'Urgent and important';

  @override
  String get matrixNotUrgentImportant => 'Not urgent but important';

  @override
  String get matrixUrgentNotImportant => 'Urgent but not important';

  @override
  String get matrixNotUrgentNotImportant => 'Not urgent and not important';

  @override
  String get matrixShowMore => 'Show more';

  @override
  String get focusPomodoro => 'Pomo';

  @override
  String get focusStopwatch => 'Stopwatch';

  @override
  String get focusStayFocused => 'Stay focused';

  @override
  String get focusStart => 'Start';

  @override
  String get focusPause => 'Pause';

  @override
  String get focusResume => 'Resume';

  @override
  String get focusReset => 'Reset';

  @override
  String get focusPickTask => 'Pick a task';

  @override
  String get focusNoTask => 'No task selected';

  @override
  String get focusDuration => 'Session length';

  @override
  String focusMinutes(int count) {
    return '$count min';
  }

  @override
  String get focusCompleted => 'Session finished';

  @override
  String get boardDefaultColumn => 'To do';

  @override
  String get boardCompleted => 'Completed';

  @override
  String get boardAddSection => 'Add a column';

  @override
  String get boardSectionName => 'Column name';

  @override
  String get boardRenameSection => 'Rename';

  @override
  String get boardMoveLeft => 'Move left';

  @override
  String get boardMoveRight => 'Move right';

  @override
  String get boardDeleteSection => 'Delete column';

  @override
  String get boardDeleteSectionBody =>
      'The tasks of this column move back to the first one.';

  @override
  String get boardEmpty => 'No task on this board';

  @override
  String get viewList => 'List';

  @override
  String get viewBoard => 'Board';

  @override
  String get habitsTitle => 'Habits';

  @override
  String get habitsAdd => 'Add a habit';

  @override
  String get habitsEdit => 'Edit habit';

  @override
  String get habitsFreeDay => 'You have a day off';

  @override
  String get habitsFreeDaySubtitle => 'Every little bit counts';

  @override
  String get habitsNameLabel => 'Habit name';

  @override
  String get habitsNameRequired => 'A name is required.';

  @override
  String get habitsFrequency => 'Repeat on';

  @override
  String get habitsPresetEveryDay => 'Every day';

  @override
  String get habitsPresetWeekdays => 'Weekdays';

  @override
  String get habitsPresetWeekend => 'Weekend';

  @override
  String get habitsDailyGoal => 'Daily goal';

  @override
  String habitsStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days in a row',
      one: '1 day in a row',
    );
    return '$_temp0';
  }

  @override
  String habitsBestDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'best $count days',
      one: 'best 1 day',
    );
    return '$_temp0';
  }

  @override
  String get focusStats => 'Statistics';

  @override
  String get focusTodayPomos => 'Today\'s Pomos';

  @override
  String get focusTodayDuration => 'Today\'s focus duration';

  @override
  String get focusTotalPomos => 'Total Pomos';

  @override
  String get focusTotalDuration => 'Total focus duration';

  @override
  String get focusRecord => 'Focus record';

  @override
  String get focusRecordEmpty =>
      'No session recorded yet. Your first Pomodoro will show up here.';

  @override
  String get focusLast7Days => 'Last 7 days';

  @override
  String focusPomoCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Pomodoros',
      one: '1 Pomodoro',
    );
    return '$_temp0';
  }

  @override
  String focusDurationShort(int minutes) {
    return '$minutes min';
  }

  @override
  String focusDurationHours(int minutes, int hours) {
    return '$hours h $minutes min';
  }

  @override
  String get fieldReminder => 'Reminder';

  @override
  String get fieldRecurrence => 'Repeat';

  @override
  String get noneValue => 'None';

  @override
  String get reminderAtTime => 'At the time';

  @override
  String reminderMinutesBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes before',
      one: '1 minute before',
    );
    return '$_temp0';
  }

  @override
  String reminderHoursBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours before',
      one: '1 hour before',
    );
    return '$_temp0';
  }

  @override
  String reminderDaysBefore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days before',
      one: '1 day before',
    );
    return '$_temp0';
  }

  @override
  String reminderCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reminders',
      one: '1 reminder',
    );
    return '$_temp0';
  }

  @override
  String get recurrenceNever => 'Does not repeat';

  @override
  String get recurrenceDaily => 'Every day';

  @override
  String get recurrenceWeekly => 'Every week';

  @override
  String get recurrenceMonthly => 'Every month';

  @override
  String get recurrenceYearly => 'Every year';

  @override
  String get recurrenceEveryNumber => 'Every';

  @override
  String recurrenceUnitDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days',
      one: 'day',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'weeks',
      one: 'week',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'months',
      one: 'month',
    );
    return '$_temp0';
  }

  @override
  String recurrenceUnitYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'years',
      one: 'year',
    );
    return '$_temp0';
  }

  @override
  String get recurrenceOnWeekdays => 'On these days';

  @override
  String get recurrenceEnds => 'Ends';

  @override
  String get recurrenceEndsNever => 'Never';

  @override
  String recurrenceEndsAfter(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: '1 time',
    );
    return 'After $_temp0';
  }

  @override
  String get recurrenceMode => 'Repeat mode';

  @override
  String get recurrenceFromDue => 'From the planned date';

  @override
  String get recurrenceFromCompletion => 'From the completion date';

  @override
  String taskNextOccurrence(String date) {
    return 'Next: $date';
  }
}
