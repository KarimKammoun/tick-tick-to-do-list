import 'package:flutter/material.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../shared/presentation/widgets/app_bottom_sheet.dart';
import '../../domain/reminder_schedule.dart';

/// Reminder picker of Annexe B.3, the « Rappel » row of the date card.
///
/// The five presets of spec 5.4 are listed as one row of checkboxes rather
/// than a menu: several reminders per task are the point of the section, and
/// the row shows both the choice and the fact that it is a choice.
class ReminderSheet extends StatefulWidget {
  const ReminderSheet({required this.initial, super.key});

  final List<Duration> initial;

  /// Returns the chosen offsets, sorted; `null` when the sheet was dismissed.
  static Future<List<Duration>?> show(
    BuildContext context, {
    List<Duration> initial = const <Duration>[],
  }) {
    return AppBottomSheet.show<List<Duration>>(
      context,
      builder: (BuildContext sheetContext) => ReminderSheet(initial: initial),
    );
  }

  @override
  State<ReminderSheet> createState() => _ReminderSheetState();
}

class _ReminderSheetState extends State<ReminderSheet> {
  late List<Duration> _offsets = List<Duration>.of(widget.initial);

  void _toggle(Duration offset) {
    setState(() {
      _offsets = _offsets.contains(offset)
          ? ReminderSchedule.withoutOffset(_offsets, offset)
          : ReminderSchedule.withOffset(_offsets, offset);
    });
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.fieldReminder,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final Duration offset in ReminderSchedule.presets)
            CheckboxListTile(
              value: _offsets.contains(offset),
              onChanged: (_) => _toggle(offset),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text(ReminderLabels.of(context, offset)),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(l10n.commonCancel),
              ),
              const Spacer(),
              FilledButton(
                // Sorted and de-duplicated, so the stored JSON is stable.
                onPressed: () => Navigator.of(context).pop(
                  List<Duration>.unmodifiable(
                    _offsets.toList()
                      ..sort((Duration a, Duration b) => a.compareTo(b)),
                  ),
                ),
                child: Text(l10n.commonSave),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }

}

/// Wording of a reminder offset, shared by the sheet and by the row of the date
/// card: « At the time », « 30 minutes before », « 1 day before ».
abstract final class ReminderLabels {
  static String of(BuildContext context, Duration offset) {
    final AppLocalizations l10n = context.l10n;
    if (offset == Duration.zero) {
      return l10n.reminderAtTime;
    }
    if (offset.inMinutes >= 24 * 60) {
      return l10n.reminderDaysBefore(offset.inDays);
    }
    if (offset.inMinutes % 60 == 0) {
      return l10n.reminderHoursBefore(offset.inHours);
    }
    return l10n.reminderMinutesBefore(offset.inMinutes);
  }
}
