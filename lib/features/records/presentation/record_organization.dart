import 'package:material_ui/material_ui.dart';

import '../../categories/presentation/category_picker.dart';
import '../../categories/presentation/organization_scope.dart';
import '../domain/saved_record.dart';

class FavoriteButton extends StatefulWidget {
  const FavoriteButton({super.key, required this.record});

  final SavedRecord record;

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  bool _saving = false;

  Future<void> _toggle() async {
    if (_saving) return;
    final record = widget.record;
    final scope = OrganizationScope.of(context);
    setState(() => _saving = true);
    try {
      await scope.store.setFavorite(record.kind, record.id, !record.isFavorite);
      scope.refreshRecords(record.kind);
    } catch (_) {
      if (mounted) {
        _organizationError(
          context,
          'No se cambió el favorito. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final favorite = widget.record.isFavorite;
    return IconButton(
      tooltip: favorite ? 'Quitar de favoritos' : 'Agregar a favoritos',
      color: favorite
          ? Theme.of(context).colorScheme.primary
          : Theme.of(context).colorScheme.onSurfaceVariant,
      icon: Icon(favorite ? Icons.star : Icons.star_border),
      onPressed: _toggle,
    );
  }
}

Future<void> changeRecordCategory(
  BuildContext context,
  SavedRecord record,
) async {
  final scope = OrganizationScope.of(context);
  final choice = await pickCategory(context, record.categoryId);
  if (choice == null || choice.id == record.categoryId || !context.mounted) {
    return;
  }
  try {
    await scope.store.setCategory(record.kind, record.id, choice.id);
    scope.refreshRecords(record.kind);
  } catch (_) {
    if (context.mounted) {
      _organizationError(
        context,
        'No se cambió la categoría. Inténtalo de nuevo.',
      );
    }
  }
}

void _organizationError(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}

enum _RecordAction { edit, category, delete }

class RecordDetailMenu extends StatelessWidget {
  const RecordDetailMenu({
    super.key,
    required this.record,
    required this.tooltip,
    required this.enabled,
    required this.onEdit,
    required this.onDelete,
    this.editLabel = 'Editar',
    this.deleteLabel = 'Eliminar',
  });

  final SavedRecord record;
  final String tooltip;
  final bool enabled;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final String editLabel;
  final String deleteLabel;

  @override
  Widget build(BuildContext context) => PopupMenuButton<_RecordAction>(
    tooltip: tooltip,
    enabled: enabled,
    onSelected: (action) {
      switch (action) {
        case _RecordAction.edit:
          onEdit();
        case _RecordAction.category:
          changeRecordCategory(context, record);
        case _RecordAction.delete:
          onDelete();
      }
    },
    itemBuilder: (context) => [
      PopupMenuItem(value: _RecordAction.edit, child: Text(editLabel)),
      const PopupMenuItem(
        value: _RecordAction.category,
        child: Text('Cambiar categoría'),
      ),
      PopupMenuItem(value: _RecordAction.delete, child: Text(deleteLabel)),
    ],
  );
}

class CategoryTag extends StatelessWidget {
  const CategoryTag({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Text(
            name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class RecordOrganizationSection extends StatelessWidget {
  const RecordOrganizationSection({super.key, required this.categoryId});

  final int? categoryId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Organización',
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          CategoryName(
            id: categoryId,
            builder: (name) => CategoryTag(
              name:
                  name ??
                  (categoryId == null
                      ? 'Sin categoría'
                      : 'Categoría no disponible'),
            ),
          ),
        ],
      ),
    );
  }
}
