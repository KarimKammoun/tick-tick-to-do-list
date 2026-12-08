import 'package:flutter/material.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../domain/task_priority.dart';

/// Colour of a priority level, always read from the theme tokens (Annexe D):
/// grey none, blue low, amber medium, red high.
Color priorityColor(BuildContext context, TaskPriority priority) {
  final AppColors colors = context.colors;
  return switch (priority) {
    TaskPriority.none => colors.priorityNone,
    TaskPriority.low => colors.priorityLow,
    TaskPriority.medium => colors.priorityMedium,
    TaskPriority.high => colors.priorityHigh,
  };
}

/// Localised name of a priority level.
String priorityLabel(BuildContext context, TaskPriority priority) {
  final AppLocalizations l10n = context.l10n;
  return switch (priority) {
    TaskPriority.none => l10n.priorityNone,
    TaskPriority.low => l10n.priorityLow,
    TaskPriority.medium => l10n.priorityMedium,
    TaskPriority.high => l10n.priorityHigh,
  };
}

/// Flag-filled chip opening the four priority levels (Annexe C.7, "Priority").
///
/// The flag is filled with the priority colour, which is the only place where
/// the colour carries information: the label spells the level out.
class PrioritySelector extends StatelessWidget {
  const PrioritySelector({
    required this.value,
    required this.onChanged,
    super.key,
  });

  final TaskPriority value;
  final ValueChanged<TaskPriority> onChanged;

  @override
  Widget build(BuildContext context) {
    final AppColors colors = context.colors;
    final Color tint = priorityColor(context, value);

    return PopupMenuButton<TaskPriority>(
      onSelected: onChanged,
      tooltip: context.l10n.fieldPriority,
      itemBuilder: (BuildContext menuContext) => <PopupMenuEntry<TaskPriority>>[
        for (final TaskPriority priority in TaskPriority.values)
          PopupMenuItem<TaskPriority>(
            value: priority,
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.flag,
                  size: AppSizes.iconSmall,
                  color: priorityColor(menuContext, priority),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(priorityLabel(menuContext, priority)),
                if (priority == value) ...<Widget>[
                  const Spacer(),
                  const Icon(Icons.check, size: AppSizes.iconSmall),
                ],
              ],
            ),
          ),
      ],
      child: Material(
        color: value == TaskPriority.none ? colors.input : colors.selected,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(Icons.flag, size: AppSizes.iconSmall, color: tint),
              const SizedBox(width: AppSpacing.xs),
              Text(
                priorityLabel(context, value),
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: value == TaskPriority.none
                      ? colors.textSecondary
                      : tint,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
