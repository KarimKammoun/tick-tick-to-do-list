import 'package:flutter/material.dart';

import '../../../core/localization/localization_providers.dart';
import '../../../core/theme/app_spacing.dart';

/// Floating "+" button shared by the list pages (Annexe A.5).
///
/// Step 0 only exposes the button; the quick-add sheet is built in step 2.
class AddTaskButton extends StatelessWidget {
  const AddTaskButton({this.onPressed, this.tooltip, super.key});

  final VoidCallback? onPressed;

  /// Overrides the default "Add task" label, used by the habit screen where the
  /// same button creates a habit.
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip ?? context.l10n.commonAddTask,
      elevation: 2,
      shape: const RoundedRectangleBorder(borderRadius: AppRadius.card),
      child: const Icon(Icons.add, size: AppSizes.icon),
    );
  }
}
