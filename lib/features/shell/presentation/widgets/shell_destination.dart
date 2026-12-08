import 'package:flutter/material.dart';

import '../../../../app/router.dart';
import '../../../../core/localization/localization_providers.dart';

/// The five entries of the mobile bottom bar (Annexe A: icons only, no text)
/// and of the desktop icon rail (Annexe C.1).
enum ShellDestination {
  tasks(
    route: AppRoutes.tasks,
    icon: Icons.check_circle_outline,
    selectedIcon: Icons.check_circle,
    label: ShellLabel.tasks,
  ),
  calendar(
    route: AppRoutes.calendar,
    icon: Icons.calendar_today_outlined,
    selectedIcon: Icons.calendar_today,
    label: ShellLabel.calendar,
  ),
  matrix(
    route: AppRoutes.matrix,
    icon: Icons.grid_view_outlined,
    selectedIcon: Icons.grid_view_rounded,
    label: ShellLabel.matrix,
  ),
  focus(
    route: AppRoutes.focus,
    icon: Icons.timer_outlined,
    selectedIcon: Icons.timer,
    label: ShellLabel.focus,
  ),
  more(
    route: AppRoutes.more,
    icon: Icons.more_horiz,
    selectedIcon: Icons.more_horiz,
    label: ShellLabel.more,
  );

  const ShellDestination({
    required this.route,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final String route;
  final IconData icon;
  final IconData selectedIcon;
  final ShellLabel label;

  /// Localised name, also used as tooltip and semantic label because the bar
  /// shows icons only.
  String localizedLabel(BuildContext context) => switch (label) {
    ShellLabel.tasks => context.l10n.shellTabTasks,
    ShellLabel.calendar => context.l10n.shellTabCalendar,
    ShellLabel.matrix => context.l10n.shellTabMatrix,
    ShellLabel.focus => context.l10n.shellTabFocus,
    ShellLabel.more => context.l10n.shellTabMore,
  };
}

/// Indirection so that [ShellDestination] stays const while the strings stay in
/// the ARB files.
///
/// Public even though it is an implementation detail: it is the type of
/// `ShellDestination.label`, and a private type in a public API fails the
/// `library_private_types_in_public_api` lint that `flutter_lints` enables.
enum ShellLabel { tasks, calendar, matrix, focus, more }
