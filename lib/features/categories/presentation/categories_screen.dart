import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../domain/category.dart';
import 'category_picker.dart';
import 'organization_scope.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  bool _editing = false;

  Future<void> _edit({RecordCategory? category}) async {
    setState(() => _editing = true);
    await editCategory(
      context,
      OrganizationScope.of(context).store,
      category: category,
    );
    if (mounted) setState(() => _editing = false);
  }

  Future<void> _delete(RecordCategory category) async {
    setState(() => _editing = true);
    final scope = OrganizationScope.of(context);
    final count = category.recordCount;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text('Eliminar categoría ${category.name}'),
        content: Text(switch (count) {
          0 => '¿Quieres eliminar esta categoría?',
          1 => 'Esta categoría contiene 1 registro. El registro se conservará, pero quedará sin categoría.',
          _ =>
            'Esta categoría contiene $count registros. Los registros se conservarán, pero quedarán sin categoría.',
        }),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (confirm == true) {
      try {
        await scope.store.deleteCategory(category.id);
        scope.refreshRecords(null);
      } catch (_) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se eliminó la categoría. Inténtalo de nuevo.'),
            ),
          );
        }
      }
    }
    if (mounted) setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final add = FilledButton.icon(
      onPressed: _editing ? null : () => _edit(),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Nueva categoría'),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('Categorías')),
      body: CategoryRead(
        builder: (context, snapshot) {
          if (snapshot.hasError) return const Center(child: CategoryRetry());
          final categories = snapshot.data;
          if (categories == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (categories.isEmpty) {
            return EmptyState(
              icon: Icons.folder_outlined,
              title: 'Aún no hay categorías',
              description:
                  'Agrupa tus registros de Casa, Trabajo u otros temas.',
              action: add,
            );
          }
          return SafeArea(
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              itemCount: categories.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(4, 4, 4, 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          'Organiza tus registros como prefieras.',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(height: 52, child: add),
                      ],
                    ),
                  );
                }
                final category = categories[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Material(
                    color: colors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                      side: BorderSide(color: colors.outlineVariant),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      key: ValueKey(category.id),
                      contentPadding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
                      horizontalTitleGap: 12,
                      minLeadingWidth: 42,
                      leading: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: colors.primaryContainer,
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(
                          Icons.folder_outlined,
                          size: 21,
                          color: colors.onPrimaryContainer,
                        ),
                      ),
                      title: Text(
                        category.name,
                        style: theme.textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        category.recordCount == 1
                            ? '1 registro'
                            : '${category.recordCount} registros',
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Editar ${category.name}',
                            onPressed: _editing
                                ? null
                                : () => _edit(category: category),
                            icon: const Icon(Icons.edit_outlined, size: 20),
                          ),
                          IconButton(
                            tooltip: 'Eliminar ${category.name}',
                            onPressed: _editing
                                ? null
                                : () => _delete(category),
                            icon: const Icon(Icons.delete_outline, size: 20),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
