import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/localization_providers.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_theme_extension.dart';
import '../../../../shared/presentation/widgets/app_bottom_sheet.dart';
import '../../data/list_providers.dart';
import '../../data/list_repository.dart';
import '../../domain/task_list.dart';

/// Creates a list (Annexe A.4: the sidebar ends with a "new list" entry).
///
/// Only the name, the colour and the default view are asked for; the icon keeps
/// its default and the folders arrive with the folder screen, so asking for a
/// parent folder here would be a dead control.
class ListFormSheet extends ConsumerStatefulWidget {
  const ListFormSheet({super.key});

  static Future<bool?> show(BuildContext context) {
    return AppBottomSheet.show<bool>(
      context,
      builder: (BuildContext sheetContext) => const ListFormSheet(),
    );
  }

  @override
  ConsumerState<ListFormSheet> createState() => _ListFormSheetState();
}

class _ListFormSheetState extends ConsumerState<ListFormSheet> {
  final TextEditingController _name = TextEditingController();
  Color _color = AppColors.accentPalette.first;
  ListDefaultView _view = ListDefaultView.list;
  bool _showError = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final String name = _name.text.trim();
    if (name.isEmpty) {
      setState(() => _showError = true);
      return;
    }
    final ListRepository repository = ref.read(listRepositoryProvider);
    final TaskList created = await repository.create(
      name: name,
      color: _color,
      icon: 'list',
    );
    if (_view != ListDefaultView.list) {
      await repository.update(created.id, defaultView: _view);
    }
    if (mounted) {
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;

    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            l10n.actionCreateList,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _name,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              labelText: l10n.listNameLabel,
              errorText: _showError ? l10n.errorTitleRequired : null,
            ),
            onChanged: (_) {
              if (_showError) {
                setState(() => _showError = false);
              }
            },
            onSubmitted: (_) => _save(),
          ),
          const SizedBox(height: AppSpacing.md),
          // The eight accents of the settings double as the list colours, so
          // no new palette has to be invented (Annexe D.3).
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              for (final Color color in AppColors.accentPalette)
                InkResponse(
                  onTap: () => setState(() => _color = color),
                  radius: AppSizes.accentSwatch / 2,
                  child: Container(
                    width: AppSizes.accentSwatchSelected,
                    height: AppSizes.accentSwatchSelected,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: color == _color
                          ? Border.all(
                              color: context.colors.textPrimary,
                              width: 2,
                            )
                          : null,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          // The default view of a list (spec 5.8), so a board-first list opens
          // as a board instead of needing a tap every time.
          SegmentedButton<ListDefaultView>(
            segments: <ButtonSegment<ListDefaultView>>[
              ButtonSegment<ListDefaultView>(
                value: ListDefaultView.list,
                icon: const Icon(Icons.view_list_outlined),
                label: Text(l10n.viewList),
              ),
              ButtonSegment<ListDefaultView>(
                value: ListDefaultView.kanban,
                icon: const Icon(Icons.view_kanban_outlined),
                label: Text(l10n.viewBoard),
              ),
            ],
            selected: <ListDefaultView>{_view},
            onSelectionChanged: (Set<ListDefaultView> selection) =>
                setState(() => _view = selection.first),
          ),
          const SizedBox(height: AppSpacing.lg),
          Row(
            children: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(l10n.commonCancel),
              ),
              const Spacer(),
              FilledButton(onPressed: _save, child: Text(l10n.commonSave)),
            ],
          ),
        ],
      ),
    );
  }
}
