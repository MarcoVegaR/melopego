import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/records_read.dart';
import '../../categories/presentation/category_picker.dart';
import '../domain/record_search.dart';
import '../domain/saved_record.dart';

Future<RecordFilters?> showRecordFilters(
  BuildContext context,
  RecordFilters filters,
) {
  FocusManager.instance.primaryFocus?.unfocus();
  return showModalBottomSheet<RecordFilters>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _RecordFiltersSheet(initial: filters),
  );
}

class _RecordFiltersSheet extends StatefulWidget {
  const _RecordFiltersSheet({required this.initial});

  final RecordFilters initial;

  @override
  State<_RecordFiltersSheet> createState() => _RecordFiltersSheetState();
}

class _RecordFiltersSheetState extends State<_RecordFiltersSheet> {
  late RecordFilters _draft = widget.initial;

  @override
  Widget build(BuildContext context) => SafeArea(
    top: false,
    child: SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: CategoryRead(
        builder: (context, snapshot) {
          final categories = snapshot.data ?? [];
          final selected = _draft.category;
          final missing =
              selected?.id != null &&
              !categories.any((category) => category.id == selected!.id);
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  'Filtros',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ),
              const SizedBox(height: 16),
              _FilterDropdown<RecordKind?>(
                label: 'Tipo de registro',
                value: _draft.kind,
                options: {
                  null: 'Todas',
                  for (final kind in RecordKind.values) kind: kind.label,
                },
                onChanged: (kind) => setState(
                  () => _draft = (
                    kind: kind,
                    category: _draft.category,
                    favoritesOnly: _draft.favoritesOnly,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              _FilterDropdown(
                label: 'Categoría',
                value: missing ? null : selected,
                options: {
                  null: 'Todas las categorías',
                  (id: null): 'Sin categoría',
                  for (final category in categories)
                    (id: category.id): category.name,
                },
                onChanged: (choice) => setState(
                  () => _draft = (
                    kind: _draft.kind,
                    category: choice,
                    favoritesOnly: _draft.favoritesOnly,
                  ),
                ),
              ),
              if (snapshot.hasError)
                const CategoryRetry()
              else if (!snapshot.hasData)
                const LinearProgressIndicator(),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Solo favoritos'),
                value: _draft.favoritesOnly,
                onChanged: (value) => setState(
                  () => _draft = (
                    kind: _draft.kind,
                    category: _draft.category,
                    favoritesOnly: value,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              OverflowBar(
                alignment: MainAxisAlignment.end,
                spacing: 8,
                children: [
                  TextButton(
                    onPressed: _draft == noRecordFilters
                        ? null
                        : () => setState(() => _draft = noRecordFilters),
                    child: const Text('Limpiar filtros'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(
                      context,
                      missing && snapshot.hasData && readFinished(snapshot)
                          ? (
                              kind: _draft.kind,
                              category: null,
                              favoritesOnly: _draft.favoritesOnly,
                            )
                          : _draft,
                    ),
                    child: const Text('Aplicar filtros'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    ),
  );
}

class _FilterDropdown<T> extends StatelessWidget {
  const _FilterDropdown({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
  });

  final String label;
  final T value;
  final Map<T, String> options;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) => InputDecorator(
    decoration: InputDecoration(
      labelText: label,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
    ),
    child: DropdownButtonHideUnderline(
      child: DropdownButton<T>(
        value: value,
        hint: Text(
          options[null] ?? '',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        isExpanded: true,
        itemHeight: null,
        onChanged: onChanged,
        selectedItemBuilder: (context) => [
          for (final label in options.values)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
        ],
        items: [
          for (final item in options.entries)
            DropdownMenuItem<T>(
              value: item.key,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  item.value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
