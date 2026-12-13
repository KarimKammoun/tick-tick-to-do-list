import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('fr'),
  ];

  /// Application name. Not translated, kept in every ARB file.
  ///
  /// In en, this message translates to:
  /// **'TaskFlow'**
  String get appTitle;

  /// Mobile bottom bar, first icon. Icon only on the bar, the string is used as tooltip and for screen readers.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get shellTabTasks;

  /// Mobile bottom bar, second icon.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get shellTabCalendar;

  /// Mobile bottom bar, third icon (Eisenhower matrix).
  ///
  /// In en, this message translates to:
  /// **'Matrix'**
  String get shellTabMatrix;

  /// Mobile bottom bar, fourth icon (Pomodoro).
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get shellTabFocus;

  /// Mobile bottom bar, fifth icon, opens the side menu.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get shellTabMore;

  /// Smart view holding the tasks without a list.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get navInbox;

  /// Smart view of the tasks due today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// Smart view of the tasks due in the coming week.
  ///
  /// In en, this message translates to:
  /// **'Next 7 Days'**
  String get navNext7Days;

  /// Smart view of the finished tasks.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get navCompleted;

  /// Soft deleted tasks, purged after 30 days.
  ///
  /// In en, this message translates to:
  /// **'Trash'**
  String get navTrash;

  /// Sidebar section header above the user lists.
  ///
  /// In en, this message translates to:
  /// **'Lists'**
  String get navLists;

  /// Empty state of the sidebar list section.
  ///
  /// In en, this message translates to:
  /// **'No list yet'**
  String get navNoLists;

  /// Sidebar entry opening the settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// Sidebar entry opening the account screen (step 4).
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navProfile;

  /// Crown badge of the Premium plan.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get navPremium;

  /// Title of the task page placeholder.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get pageTasksTitle;

  /// Title of the Eisenhower matrix page placeholder.
  ///
  /// In en, this message translates to:
  /// **'Matrix'**
  String get pageMatrixTitle;

  /// Title of the Pomodoro page placeholder.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get pageFocusTitle;

  /// Title of the secondary menu page placeholder.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get pageMoreTitle;

  /// Title of the settings page.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get pageSettingsTitle;

  /// Title of the Inbox view placeholder.
  ///
  /// In en, this message translates to:
  /// **'Inbox'**
  String get pageInboxTitle;

  /// Title of the Today view placeholder.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get pageTodayTitle;

  /// Title of the Next 7 Days view placeholder.
  ///
  /// In en, this message translates to:
  /// **'Next 7 Days'**
  String get pageNext7DaysTitle;

  /// Title of the Completed view placeholder.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get pageCompletedTitle;

  /// Title of the task detail placeholder.
  ///
  /// In en, this message translates to:
  /// **'Task details'**
  String get pageTaskDetailTitle;

  /// Title of the profile placeholder.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get pageProfileTitle;

  /// Body text of the empty pages created in step 0.
  ///
  /// In en, this message translates to:
  /// **'This screen arrives in a later step.'**
  String get placeholderBody;

  /// Section header of the appearance settings.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearanceSection;

  /// Theme option: always light.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsThemeLight;

  /// Theme option: always dark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsThemeDark;

  /// Theme option: follow the operating system. Default.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get settingsThemeSystem;

  /// Section header of the accent colour picker.
  ///
  /// In en, this message translates to:
  /// **'Accent colour'**
  String get settingsAccentSection;

  /// Name of the default blue accent (#4772FA).
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get settingsAccentBlue;

  /// Name of the turquoise accent (#3FA796).
  ///
  /// In en, this message translates to:
  /// **'Turquoise'**
  String get settingsAccentTeal;

  /// Name of the violet accent.
  ///
  /// In en, this message translates to:
  /// **'Violet'**
  String get settingsAccentViolet;

  /// Name of the green accent.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get settingsAccentGreen;

  /// Name of the amber accent.
  ///
  /// In en, this message translates to:
  /// **'Amber'**
  String get settingsAccentAmber;

  /// Name of the red accent.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get settingsAccentRed;

  /// Name of the pink accent.
  ///
  /// In en, this message translates to:
  /// **'Pink'**
  String get settingsAccentPink;

  /// Name of the neutral graphite accent.
  ///
  /// In en, this message translates to:
  /// **'Graphite'**
  String get settingsAccentGraphite;

  /// Section header of the density setting (Annexe D.3.3).
  ///
  /// In en, this message translates to:
  /// **'Density'**
  String get settingsDensitySection;

  /// Density option with regular spacing.
  ///
  /// In en, this message translates to:
  /// **'Comfortable'**
  String get settingsDensityComfortable;

  /// Density option with tighter spacing.
  ///
  /// In en, this message translates to:
  /// **'Compact'**
  String get settingsDensityCompact;

  /// Section header of the language setting.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// Language option following the device language.
  ///
  /// In en, this message translates to:
  /// **'System language'**
  String get settingsLanguageSystem;

  /// Language name, written in its own language.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get settingsLanguageFrench;

  /// Language name, written in its own language.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get settingsLanguageEnglish;

  /// Language name, written in its own language.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get settingsLanguageArabic;

  /// Badge shown on settings that are not implemented yet.
  ///
  /// In en, this message translates to:
  /// **'Coming in a later step'**
  String get settingsSoon;

  /// Floating action button tooltip.
  ///
  /// In en, this message translates to:
  /// **'Add task'**
  String get commonAddTask;

  /// Fallback error message.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;

  /// Task form, title field label.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// Task form, title field hint.
  ///
  /// In en, this message translates to:
  /// **'What needs to be done?'**
  String get fieldTitlePlaceholder;

  /// Task form, description field label.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get fieldNotes;

  /// Task form, priority selector label.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get fieldPriority;

  /// Task form, due date selector label.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get fieldDueDate;

  /// Task form, list selector label.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get fieldList;

  /// Task form, time selector label.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get fieldTime;

  /// Priority level 0, no priority.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get priorityNone;

  /// Priority level 1.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// Priority level 2.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// Priority level 3.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// Primary action of every form.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// Destructive action of the task detail.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commonDelete;

  /// Secondary action of dialogs and sheets.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// Closes a sheet or a dialog.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// Removes the current value, e.g. the due date.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get commonClear;

  /// Title of the quick-add sheet.
  ///
  /// In en, this message translates to:
  /// **'Add a task'**
  String get actionAddTask;

  /// Title of the edit sheet.
  ///
  /// In en, this message translates to:
  /// **'Edit task'**
  String get actionEditTask;

  /// Creates a list from the sidebar.
  ///
  /// In en, this message translates to:
  /// **'New list'**
  String get actionCreateList;

  /// Field of the list creation sheet.
  ///
  /// In en, this message translates to:
  /// **'List name'**
  String get listNameLabel;

  /// Empty list state, body.
  ///
  /// In en, this message translates to:
  /// **'Add your first task with the + button.'**
  String get emptyTasksBody;

  /// Relative date label.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get dateToday;

  /// Relative date label.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get dateTomorrow;

  /// Relative date label, used for overdue tasks.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get dateYesterday;

  /// Shown when a task has no due date.
  ///
  /// In en, this message translates to:
  /// **'No date'**
  String get dueDateNone;

  /// Detail page section.
  ///
  /// In en, this message translates to:
  /// **'Sub-tasks'**
  String get detailSubtasks;

  /// Detail page, sub-task input hint.
  ///
  /// In en, this message translates to:
  /// **'Add a sub-task'**
  String get detailAddSubtask;

  /// Detail page, metadata label.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get detailCreatedAt;

  /// Detail page, metadata label.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get detailUpdatedAt;

  /// Group of the done tasks in the list.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedSection;

  /// Validation message of the task form.
  ///
  /// In en, this message translates to:
  /// **'A title is required.'**
  String get errorTitleRequired;

  /// Card title of the calendar when the selected day is today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get calendarToday;

  /// Accessibility label of the week strip.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get calendarThisWeek;

  /// Arrow of the week strip.
  ///
  /// In en, this message translates to:
  /// **'Previous week'**
  String get calendarPreviousWeek;

  /// Arrow of the week strip.
  ///
  /// In en, this message translates to:
  /// **'Next week'**
  String get calendarNextWeek;

  /// Empty state of the calendar day card.
  ///
  /// In en, this message translates to:
  /// **'No task this day'**
  String get calendarNoTasks;

  /// Eisenhower quadrant I.
  ///
  /// In en, this message translates to:
  /// **'Urgent and important'**
  String get matrixUrgentImportant;

  /// Eisenhower quadrant II.
  ///
  /// In en, this message translates to:
  /// **'Not urgent but important'**
  String get matrixNotUrgentImportant;

  /// Eisenhower quadrant III.
  ///
  /// In en, this message translates to:
  /// **'Urgent but not important'**
  String get matrixUrgentNotImportant;

  /// Eisenhower quadrant IV.
  ///
  /// In en, this message translates to:
  /// **'Not urgent and not important'**
  String get matrixNotUrgentNotImportant;

  /// Expands a quadrant that holds more tasks than fit.
  ///
  /// In en, this message translates to:
  /// **'Show more'**
  String get matrixShowMore;

  /// Focus screen, Pomodoro tab.
  ///
  /// In en, this message translates to:
  /// **'Pomo'**
  String get focusPomodoro;

  /// Focus screen, stopwatch tab.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get focusStopwatch;

  /// Focus screen, link that picks the task of the session.
  ///
  /// In en, this message translates to:
  /// **'Stay focused'**
  String get focusStayFocused;

  /// Focus screen, main button.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get focusStart;

  /// Focus screen, main button while the timer runs.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get focusPause;

  /// Focus screen, main button when paused.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get focusResume;

  /// Focus screen, secondary button.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get focusReset;

  /// Focus screen, sheet title.
  ///
  /// In en, this message translates to:
  /// **'Pick a task'**
  String get focusPickTask;

  /// Focus screen, when the session has no task.
  ///
  /// In en, this message translates to:
  /// **'No task selected'**
  String get focusNoTask;

  /// Focus screen, duration selector.
  ///
  /// In en, this message translates to:
  /// **'Session length'**
  String get focusDuration;

  /// Focus screen, a session length.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String focusMinutes(int count);

  /// Focus screen, message shown when the timer reaches zero.
  ///
  /// In en, this message translates to:
  /// **'Session finished'**
  String get focusCompleted;

  /// Default Kanban column, the one tasks without a section fall into.
  ///
  /// In en, this message translates to:
  /// **'To do'**
  String get boardDefaultColumn;

  /// Kanban column listing the done tasks; it cannot be renamed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get boardCompleted;

  /// Kanban action that creates a column.
  ///
  /// In en, this message translates to:
  /// **'Add a column'**
  String get boardAddSection;

  /// Field of the new column sheet.
  ///
  /// In en, this message translates to:
  /// **'Column name'**
  String get boardSectionName;

  /// Kanban column menu entry.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get boardRenameSection;

  /// Kanban column menu entry.
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get boardMoveLeft;

  /// Kanban column menu entry.
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get boardMoveRight;

  /// Kanban column menu entry.
  ///
  /// In en, this message translates to:
  /// **'Delete column'**
  String get boardDeleteSection;

  /// Confirmation body of the column deletion.
  ///
  /// In en, this message translates to:
  /// **'The tasks of this column move back to the first one.'**
  String get boardDeleteSectionBody;

  /// Kanban empty state.
  ///
  /// In en, this message translates to:
  /// **'No task on this board'**
  String get boardEmpty;

  /// View switcher, list mode.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get viewList;

  /// View switcher, Kanban mode.
  ///
  /// In en, this message translates to:
  /// **'Board'**
  String get viewBoard;

  /// Title of the habit screen.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habitsTitle;

  /// Button that creates a habit.
  ///
  /// In en, this message translates to:
  /// **'Add a habit'**
  String get habitsAdd;

  /// Title of the habit form when editing.
  ///
  /// In en, this message translates to:
  /// **'Edit habit'**
  String get habitsEdit;

  /// Empty state title of Annexe B.4 when no habit is due today.
  ///
  /// In en, this message translates to:
  /// **'You have a day off'**
  String get habitsFreeDay;

  /// Empty state subtitle of Annexe B.4.
  ///
  /// In en, this message translates to:
  /// **'Every little bit counts'**
  String get habitsFreeDaySubtitle;

  /// Field of the habit form.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitsNameLabel;

  /// Validation message of the habit form.
  ///
  /// In en, this message translates to:
  /// **'A name is required.'**
  String get habitsNameRequired;

  /// Label of the weekday row of the habit form.
  ///
  /// In en, this message translates to:
  /// **'Repeat on'**
  String get habitsFrequency;

  /// Habit frequency preset.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get habitsPresetEveryDay;

  /// Habit frequency preset.
  ///
  /// In en, this message translates to:
  /// **'Weekdays'**
  String get habitsPresetWeekdays;

  /// Habit frequency preset.
  ///
  /// In en, this message translates to:
  /// **'Weekend'**
  String get habitsPresetWeekend;

  /// Label of the daily goal stepper.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get habitsDailyGoal;

  /// Current streak of a habit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day in a row} other{{count} days in a row}}'**
  String habitsStreakDays(int count);

  /// Best streak of a habit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{best 1 day} other{best {count} days}}'**
  String habitsBestDays(int count);

  /// Title of the focus statistics screen.
  ///
  /// In en, this message translates to:
  /// **'Statistics'**
  String get focusStats;

  /// Overview card of Annexe C.10.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Pomos'**
  String get focusTodayPomos;

  /// Overview card of Annexe C.10.
  ///
  /// In en, this message translates to:
  /// **'Today\'s focus duration'**
  String get focusTodayDuration;

  /// Overview card of Annexe C.10.
  ///
  /// In en, this message translates to:
  /// **'Total Pomos'**
  String get focusTotalPomos;

  /// Overview card of Annexe C.10.
  ///
  /// In en, this message translates to:
  /// **'Total focus duration'**
  String get focusTotalDuration;

  /// Section listing the past sessions, grouped by date.
  ///
  /// In en, this message translates to:
  /// **'Focus record'**
  String get focusRecord;

  /// Empty state of the focus record.
  ///
  /// In en, this message translates to:
  /// **'No session recorded yet. Your first Pomodoro will show up here.'**
  String get focusRecordEmpty;

  /// Title of the bar chart.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get focusLast7Days;

  /// Number of Pomodoro sessions, used in the statistics card.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 Pomodoro} other{{count} Pomodoros}}'**
  String focusPomoCount(int count);

  /// A duration under an hour, in the statistics cards.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String focusDurationShort(int minutes);

  /// A duration of an hour or more, in the statistics cards.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String focusDurationHours(int minutes, int hours);

  /// Date sheet, third row: when the task should alert.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get fieldReminder;

  /// Date sheet, fourth row: how often the task comes back.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get fieldRecurrence;

  /// Value of a row that is not set, e.g. "None >" for the reminder.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneValue;

  /// Reminder option: when the task is due.
  ///
  /// In en, this message translates to:
  /// **'At the time'**
  String get reminderAtTime;

  /// Reminder option, N minutes before the due time.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute before} other{{count} minutes before}}'**
  String reminderMinutesBefore(int count);

  /// Reminder option, N hours before the due time.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour before} other{{count} hours before}}'**
  String reminderHoursBefore(int count);

  /// Reminder option, N days before the due time.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day before} other{{count} days before}}'**
  String reminderDaysBefore(int count);

  /// How many reminders are set, on the row of the date sheet.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 reminder} other{{count} reminders}}'**
  String reminderCount(int count);

  /// Recurrence option: no repetition.
  ///
  /// In en, this message translates to:
  /// **'Does not repeat'**
  String get recurrenceNever;

  /// Recurrence option.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get recurrenceDaily;

  /// Recurrence option.
  ///
  /// In en, this message translates to:
  /// **'Every week'**
  String get recurrenceWeekly;

  /// Recurrence option.
  ///
  /// In en, this message translates to:
  /// **'Every month'**
  String get recurrenceMonthly;

  /// Recurrence option.
  ///
  /// In en, this message translates to:
  /// **'Every year'**
  String get recurrenceYearly;

  /// Label before the number of periods, e.g. "Every 2".
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get recurrenceEveryNumber;

  /// Unit of a custom daily interval.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{day} other{days}}'**
  String recurrenceUnitDays(int count);

  /// Unit of a custom weekly interval.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{week} other{weeks}}'**
  String recurrenceUnitWeeks(int count);

  /// Unit of a custom monthly interval.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{month} other{months}}'**
  String recurrenceUnitMonths(int count);

  /// Unit of a custom yearly interval.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{year} other{years}}'**
  String recurrenceUnitYears(int count);

  /// Recurrence option: a weekly repetition restricted to chosen weekdays.
  ///
  /// In en, this message translates to:
  /// **'On these days'**
  String get recurrenceOnWeekdays;

  /// Recurrence option: how the series ends.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get recurrenceEnds;

  /// Recurrence end: endless series.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get recurrenceEndsNever;

  /// Recurrence end: a number of occurrences.
  ///
  /// In en, this message translates to:
  /// **'After {count, plural, =1{1 time} other{{count} times}}'**
  String recurrenceEndsAfter(int count);

  /// Whether the next occurrence follows the planned date or the day the
  /// task is ticked.
  ///
  /// In en, this message translates to:
  /// **'Repeat mode'**
  String get recurrenceMode;

  /// Recurrence mode: the next occurrence follows the planned date.
  ///
  /// In en, this message translates to:
  /// **'From the planned date'**
  String get recurrenceFromDue;

  /// Recurrence mode: the next occurrence follows the day the task is ticked.
  ///
  /// In en, this message translates to:
  /// **'From the completion date'**
  String get recurrenceFromCompletion;

  /// Snack bar shown when ticking a repeated task creates its next occurrence.
  ///
  /// In en, this message translates to:
  /// **'Next: {date}'**
  String taskNextOccurrence(String date);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
