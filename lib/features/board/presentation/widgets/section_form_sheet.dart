import 'package:flutter/material.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/presentation/widgets/app_bottom_sheet.dart';

/// Small sheet asking for the name of a Kanban column: used both to create a
/// column and to rename one, so the two paths cannot drift apart.
class SectionFormSheet extends StatefulWidget {
  const SectionFormSheet({this.initialName, super.key});

  final String? initialName;

  /// Returns the trimmed name, or `null` when the user backed out.
  static Future<String?> show(BuildContext context, {String? initialName}) {
    return AppBottomSheet.show<String>(
      context,
      builder: (BuildContext sheetContext) =>
          SectionFormSheet(initialName: initialName),
    );
  }

  @override
  State<SectionFormSheet> createState() => _SectionFormSheetState();
}

class _SectionFormSheetState extends State<SectionFormSheet> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialName ?? '',
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final String name = _controller.text.trim();
    if (name.isEmpty) {
      return;
    }
    Navigator.of(context).pop(name);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            context.l10n.boardSectionName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              hintText: context.l10n.boardSectionName,
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _submit,
            child: Text(context.l10n.commonSave),
          ),
        ],
      ),
    );
  }
}
