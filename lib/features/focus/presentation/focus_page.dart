import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../app/router.dart';
import '../../../core/localization/localization_providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme_extension.dart';
import '../../../shared/presentation/widgets/page_scaffold.dart';
import '../../tasks/data/task_providers.dart';
import '../../tasks/domain/task.dart';
import '../../tasks/presentation/widgets/task_form_sheet.dart';
import '../data/focus_providers.dart';
import '../data/focus_session_repository.dart';

/// The two modes of Annexe A.8.
enum FocusMode { pomodoro, stopwatch }

/// Focus screen of Annexe A.8: a Pomodoro tab with a thin ring, the remaining
/// time in large light digits and a pill button; a stopwatch tab.
///
/// The session runs on a one-second periodic timer, which is cancelled when the
/// screen is left, so nothing keeps running in the background.
///
/// Every session that lasted at least a minute is written to `focus_sessions`
/// when it ends: after a finished Pomodoro, when the stopwatch is stopped, and
/// when the screen is left with the timer running. Those rows feed the
/// statistics screen of Annexe C.10.
class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key});

  /// Default Pomodoro length, 25 minutes like the specification says.
  static const Duration defaultPomodoro = Duration(minutes: 25);

  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  /// A shorter run is not recorded: it is a misclick, not a session.
  static const int _minimumSessionSeconds = 60;

  FocusMode _mode = FocusMode.pomodoro;
  Duration _pomodoroLength = FocusPage.defaultPomodoro;
  Duration _remaining = FocusPage.defaultPomodoro;
  Duration _elapsed = Duration.zero;
  Timer? _ticker;
  bool _isRunning = false;
  String? _taskId;

  /// Start of the run in progress, and the seconds already focused before the
  /// current run when the timer was paused and resumed.
  DateTime? _runStartedAt;
  int _focusedSeconds = 0;

  /// Read once: `dispose` writes the last session, and reading a provider from
  /// a disposing widget is not allowed.
  FocusSessionRepository? _sessions;

  bool get _isPomodoro => _mode == FocusMode.pomodoro;

  @override
  void initState() {
    super.initState();
    _sessions = ref.read(focusSessionRepositoryProvider);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    // A session cut short by leaving the screen is still a session: it is
    // written before the repository provider goes away.
    _finishSession();
    super.dispose();
  }

  void _start() {
    _ticker?.cancel();
    // A finished Pomodoro left the ring at zero: starting again means a fresh
    // one, not a session that would end on its first second.
    if (_isPomodoro && _remaining == Duration.zero) {
      setState(() => _remaining = _pomodoroLength);
    }
    _runStartedAt ??= DateTime.now();
    setState(() => _isRunning = true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final bool finished = _isPomodoro && _remaining.inSeconds <= 1;
      setState(() {
        _focusedSeconds += 1;
        if (!_isPomodoro) {
          _elapsed += const Duration(seconds: 1);
        } else if (finished) {
          _remaining = Duration.zero;
          _isRunning = false;
        } else {
          _remaining -= const Duration(seconds: 1);
        }
      });
      if (finished) {
        timer.cancel();
        _finishSession();
        _announceEnd();
      }
    });
  }

  /// Stops the stopwatch: its run is a session of its own, so it is recorded
  /// right away instead of waiting for the screen to be left.
  void _pause() {
    _ticker?.cancel();
    if (!_isPomodoro) {
      _finishSession();
    }
    setState(() => _isRunning = false);
  }

  void _reset() {
    _ticker?.cancel();
    _finishSession();
    setState(() {
      _isRunning = false;
      _remaining = _pomodoroLength;
      _elapsed = Duration.zero;
    });
  }

  /// Writes the run that just ended to `focus_sessions`, if it was long enough
  /// to mean anything.
  ///
  /// Only a Pomodoro that reached its end is recorded as a `pomodoro`; one that
  /// was stopped early — reset, mode change, screen left — still counts as
  /// focused time but must not add to the Pomodoro count of the statistics.
  void _finishSession() {
    final DateTime? startedAt = _runStartedAt;
    final int seconds = _focusedSeconds;
    final bool completed = _isPomodoro && _remaining == Duration.zero;
    _runStartedAt = null;
    _focusedSeconds = 0;
    if (startedAt == null || seconds < _minimumSessionSeconds) {
      return;
    }
    unawaited(
      _sessions?.add(
        kind: completed ? 'pomodoro' : 'stopwatch',
        startedAt: startedAt,
        endedAt: DateTime.now(),
        seconds: seconds,
        taskId: _taskId,
      ),
    );
  }

  void _announceEnd() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.focusCompleted)));
  }

  void _selectMode(FocusMode mode) {
    if (mode == _mode) {
      return;
    }
    _reset();
    setState(() => _mode = mode);
  }

  Future<void> _pickDuration() async {
    final List<int> choices = <int>[10, 15, 20, 25, 30, 45, 60];
    final int? minutes = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  sheetContext.l10n.focusDuration,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              for (final int value in choices)
                ListTile(
                  title: Text(sheetContext.l10n.focusMinutes(value)),
                  trailing: value == _pomodoroLength.inMinutes
                      ? Icon(
                          Icons.check,
                          color: sheetContext.colors.accentedColor,
                        )
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(value),
                ),
            ],
          ),
        );
      },
    );
    if (minutes == null || !mounted) {
      return;
    }
    _ticker?.cancel();
    // A shorter length replaces the session in progress, so what was focused
    // so far is recorded first.
    _finishSession();
    setState(() {
      _pomodoroLength = Duration(minutes: minutes);
      _remaining = _pomodoroLength;
      _isRunning = false;
    });
  }

  Future<void> _pickTask() async {
    final List<Task> tasks = ref.read(allTasksProvider).value ?? const <Task>[];
    final String? picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: context.colors.surface,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.sheet),
      builder: (BuildContext sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  sheetContext.l10n.focusPickTask,
                  style: Theme.of(sheetContext).textTheme.titleMedium,
                ),
              ),
              for (final Task task in tasks)
                ListTile(
                  title: Text(task.title),
                  onTap: () => Navigator.of(sheetContext).pop(task.id),
                ),
              ListTile(
                title: Text(sheetContext.l10n.focusNoTask),
                onTap: () => Navigator.of(sheetContext).pop(''),
              ),
            ],
          ),
        );
      },
    );
    if (picked == null || !mounted) {
      return;
    }
    setState(() => _taskId = picked.isEmpty ? null : picked);
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final AppColors colors = context.colors;
    final List<Task> tasks =
        ref.watch(allTasksProvider).value ?? const <Task>[];
    final String taskLabel = _taskLabel(tasks, l10n);

    final Duration shown = _isPomodoro ? _remaining : _elapsed;
    final double progress = _isPomodoro
        ? (_pomodoroLength.inSeconds == 0
              ? 0
              : 1 - shown.inSeconds / _pomodoroLength.inSeconds)
        : 0;

    return PageScaffold(
      title: l10n.pageFocusTitle,
      showAppBar: false,
      body: Padding(
        padding: AppSpacing.screenPadding,
        child: Column(
          children: <Widget>[
            _ModeTabs(mode: _mode, onSelect: _selectMode),
            const SizedBox(height: AppSpacing.xxl),
            // "Stay focused >" picks the task of the session.
            InkWell(
              onTap: _pickTask,
              borderRadius: AppRadius.card,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm,
                  vertical: AppSpacing.xs,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      taskLabel,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      Icons.chevron_right,
                      size: AppSizes.iconSmall,
                      color: colors.textSecondary,
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            _Ring(progress: progress, label: _format(shown)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                // Reset only makes sense once there is something to reset; the
                // length stays adjustable before every Pomodoro, the default
                // one included.
                if (!_isRunning && _hasProgress)
                  TextButton(onPressed: _reset, child: Text(l10n.focusReset)),
                if (_isPomodoro && !_isRunning)
                  TextButton(
                    onPressed: _pickDuration,
                    child: Text(l10n.focusDuration),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            FilledButton(
              onPressed: _isRunning ? _pause : _start,
              style: FilledButton.styleFrom(
                minimumSize: const Size(160, 48),
                shape: const StadiumBorder(),
                backgroundColor: colors.accentedColor,
                foregroundColor: colors.onRail,
              ),
              child: Text(_buttonLabel(l10n)),
            ),
            const SizedBox(height: AppSpacing.xl),
          ],
        ),
      ),
    );
  }

  /// Whether the session in progress already moved away from its starting
  /// point, which is what makes the Reset button worth showing. A finished
  /// Pomodoro is back at rest, so it neither shows Reset nor says "Resume".
  bool get _hasProgress => _isPomodoro
      // A finished Pomodoro sits at zero, which is rest, not progress.
      ? _remaining != _pomodoroLength && _remaining > Duration.zero
      : _elapsed > Duration.zero;

  /// "Start" before the first run, "Resume" once the session has been started
  /// and paused, "Pause" while it runs.
  String _buttonLabel(AppLocalizations l10n) {
    if (_isRunning) {
      return l10n.focusPause;
    }
    return _hasProgress ? l10n.focusResume : l10n.focusStart;
  }

  /// Name of the selected task, or the "stay focused" invitation when none is
  /// chosen yet — the mock-up shows the invitation in both cases, but naming
  /// the task is what makes the choice visible.
  String _taskLabel(List<Task> tasks, AppLocalizations l10n) {
    final String? id = _taskId;
    if (id == null) {
      return '${l10n.focusStayFocused} ';
    }
    for (final Task task in tasks) {
      if (task.id == id) {
        return task.title;
      }
    }
    return '${l10n.focusStayFocused} ';
  }

  static String _format(Duration duration) {
    final int minutes = duration.inMinutes;
    final int seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}

/// "Pomo" and "Stopwatch", the active one underlined with the accent colour.
class _ModeTabs extends StatelessWidget {
  const _ModeTabs({required this.mode, required this.onSelect});

  final FocusMode mode;
  final ValueChanged<FocusMode> onSelect;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return Row(
      children: <Widget>[
        for (final FocusMode value in FocusMode.values)
          Padding(
            padding: const EdgeInsets.only(right: AppSpacing.lg),
            child: InkWell(
              onTap: () => onSelect(value),
              borderRadius: AppRadius.card,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      value == FocusMode.pomodoro
                          ? context.l10n.focusPomodoro
                          : context.l10n.focusStopwatch,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: value == mode
                            ? colors.textPrimary
                            : colors.textSecondary,
                        fontWeight: value == mode
                            ? FontWeight.w700
                            : FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Container(
                      height: 2,
                      width: AppSizes.icon + AppSpacing.lg,
                      color: value == mode
                          ? colors.accentedColor
                          : Colors.transparent,
                    ),
                  ],
                ),
              ),
            ),
          ),
        const Spacer(),
        IconButton(
          onPressed: () => context.go(AppRoutes.focusStats),
          icon: const Icon(Icons.donut_large),
          tooltip: context.l10n.focusStats,
        ),
        IconButton(
          onPressed: () => TaskFormSheet.show(context),
          icon: const Icon(Icons.add),
          tooltip: context.l10n.commonAddTask,
        ),
      ],
    );
  }
}

/// Thin ring that fills with the accent colour while the session runs, with the
/// remaining time in large light digits.
class _Ring extends StatelessWidget {
  const _Ring({required this.progress, required this.label});

  final double progress;
  final String label;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    return SizedBox.square(
      dimension: 260,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          SizedBox.square(
            dimension: 260,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: 2,
              backgroundColor: colors.divider,
              valueColor: AlwaysStoppedAnimation<Color>(colors.accentedColor),
            ),
          ),
          Text(
            label,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
              fontWeight: FontWeight.w300,
              color: colors.textPrimary,
              fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
