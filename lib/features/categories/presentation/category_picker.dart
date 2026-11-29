import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/records_read.dart';
import '../data/organization_store.dart';
import '../domain/category.dart';
import 'organization_scope.dart';

Future<int?> editCategory(
  BuildContext context,
  OrganizationStore store, {
  RecordCategory? category,
}) => showDialog<int>(
  context: context,
  builder: (context) => _CategoryEditor(store: store, category: category),
);

class _CategoryEditor extends StatefulWidget {
  const _CategoryEditor({required this.store, this.category});

  final OrganizationStore store;
  final RecordCategory? category;

  @override
  State<_CategoryEditor> createState() => _CategoryEditorState();
}

class _CategoryEditorState extends State<_CategoryEditor> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.category?.name);
  bool _saving = false;
  String? _error;

  Future<void> _save() async {
    if (_saving) return;
    if (validateCategoryName(_name.text) != null) {
      _form.currentState!.validate();
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final id = await widget.store.saveCategory(
        _name.text,
        id: widget.category?.id,
      );
      if (mounted) Navigator.of(context).pop(id);
    } on DuplicateCategoryName {
      if (mounted) {
        setState(() => _error = 'Ya existe una categoría con ese nombre.');
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => _error = 'No se guardó la categoría. Inténtalo de nuevo.',
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_saving,
    child: AlertDialog(
      scrollable: true,
      title: Text(
        widget.category == null ? 'Nueva categoría' : 'Editar categoría',
      ),
      content: Form(
        key: _form,
        child: TextFormField(
          autofocus: true,
          controller: _name,
          enabled: !_saving,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _save(),
          validator: validateCategoryName,
          forceErrorText: _error,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          decoration: const InputDecoration(
            labelText: 'Nombre',
            errorMaxLines: 4,
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: Text(widget.category == null ? 'Crear' : 'Guardar'),
        ),
      ],
    ),
  );
}

Future<CategoryChoice?> pickCategory(BuildContext context, int? selectedId) {
  final store = OrganizationScope.of(context).store;
  return showDialog<CategoryChoice>(
    context: context,
    builder: (context) => AlertDialog(
      scrollable: true,
      title: const Text('Categoría'),
      content: SizedBox(
        width: 360,
        child: CategoryRead(
          builder: (context, snapshot) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Sin categoría'),
                selected: selectedId == null,
                trailing: selectedId == null ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(context, (id: null)),
              ),
              if (snapshot.hasError)
                const CategoryRetry()
              else if (!snapshot.hasData)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                )
              else
                for (final category in snapshot.data!)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(category.name),
                    selected: selectedId == category.id,
                    trailing: selectedId == category.id
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () => Navigator.pop(context, (id: category.id)),
                  ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () async {
            final id = await editCategory(context, store);
            if (id != null && context.mounted) Navigator.pop(context, (id: id));
          },
          child: const Text('Crear categoría'),
        ),
      ],
    ),
  );
}

class CategoryRead extends StatelessWidget {
  const CategoryRead({super.key, required this.builder});

  final Widget Function(BuildContext, AsyncSnapshot<List<RecordCategory>>)
  builder;

  @override
  Widget build(BuildContext context) {
    final store = OrganizationScope.of(context).store;
    return RecordsRead<RecordCategory>(
      listenable: store,
      read: () => store.categories,
      builder: builder,
    );
  }
}

class CategoryRetry extends StatelessWidget {
  const CategoryRetry({super.key});

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: OrganizationScope.of(context).store.refresh,
    child: const Text('No se cargaron las categorías. Reintentar'),
  );
}

class CategoryField extends StatelessWidget {
  const CategoryField({
    super.key,
    required this.categoryId,
    required this.onChanged,
    required this.enabled,
  });

  final int? categoryId;
  final ValueChanged<CategoryChoice> onChanged;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: CategoryName(
      id: categoryId,
      builder: (name) => InkWell(
        onTap: !enabled
            ? null
            : () async {
                final choice = await pickCategory(context, categoryId);
                if (context.mounted && choice != null) onChanged(choice);
              },
        borderRadius: BorderRadius.circular(12),
        child: InputDecorator(
          decoration: const InputDecoration(
            labelText: 'Categoría',
            suffixIcon: Icon(Icons.arrow_drop_down),
          ),
          child: Text(
            name ?? (categoryId == null ? 'Sin categoría' : 'Ver categoría'),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ),
    ),
  );
}

class CategoryName extends StatelessWidget {
  const CategoryName({super.key, required this.id, required this.builder});

  final int? id;
  final Widget Function(String?) builder;

  @override
  Widget build(BuildContext context) => id == null
      ? builder(null)
      : CategoryRead(
          builder: (context, snapshot) => builder(
            snapshot.data
                ?.where((category) => category.id == id)
                .firstOrNull
                ?.name,
          ),
        );
}
