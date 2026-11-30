import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/records_read.dart';
import '../../categories/presentation/category_picker.dart';
import '../../documents/data/documents_store.dart';
import '../domain/record_search.dart';
import '../domain/saved_record.dart';
import 'record_filters_sheet.dart';
import 'saved_records_content.dart';

class RecordSearchState extends ValueNotifier<RecordFilters> {
  RecordSearchState() : super(noRecordFilters);

  final query = TextEditingController();

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }
}

class SearchableRecords extends StatefulWidget {
  const SearchableRecords({
    super.key,
    required this.records,
    required this.search,
    required this.empty,
    required this.documents,
    this.addCard,
  });

  final List<SavedRecord> records;
  final RecordSearchState search;
  final Widget empty;
  final DocumentsStore documents;
  final Widget? addCard;

  @override
  State<SearchableRecords> createState() => _SearchableRecordsState();
}

class _SearchableRecordsState extends State<SearchableRecords> {
  final _scroll = ScrollController();

  void _backToTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _setFilters(RecordFilters filters) {
    _backToTop();
    widget.search.value = filters;
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([widget.search, widget.search.query]),
    builder: (context, _) {
      final filters = widget.search.value;
      final query = widget.search.query.text;
      if (filters.category?.id != null ||
          widget.records.any((record) => record.categoryId != null)) {
        return CategoryRead(
          builder: (context, snapshot) {
            final names = <int, String>{
              for (final category in snapshot.data ?? [])
                category.id: category.name,
            };
            if (snapshot.hasData &&
                readFinished(snapshot) &&
                filters.category?.id != null &&
                !names.containsKey(filters.category!.id)) {
              final reset = (
                kind: filters.kind,
                category: null,
                favoritesOnly: filters.favoritesOnly,
              );
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && widget.search.value == filters) {
                  _setFilters(reset);
                }
              });
              return _content(query, reset, names);
            }
            return _content(
              query,
              filters,
              names,
              categoryError: snapshot.hasError,
              categoryLoading: !snapshot.hasData && !snapshot.hasError,
            );
          },
        );
      }
      return _content(query, filters, const {});
    },
  );

  Widget _content(
    String query,
    RecordFilters filters,
    Map<int, String> categories, {
    bool categoryError = false,
    bool categoryLoading = false,
  }) {
    final theme = Theme.of(context);
    final home = widget.addCard == null;
    final active = query.trim().isNotEmpty || filters != noRecordFilters;
    final needsCategories =
        query.trim().isNotEmpty || filters.category?.id != null;
    final waitingForCategories = needsCategories && categoryLoading;
    final incompleteResults =
        needsCategories && (categoryLoading || categoryError);
    final records = findSavedRecords(
      widget.records,
      query,
      filters,
      categories,
    );
    final items = <Object>[];
    if (home && !active) {
      final favorites = records.where((record) => record.isFavorite).toList();
      final other = records.where((record) => !record.isFavorite).toList();
      if (favorites.isNotEmpty) items.add(favorites.take(2).toList());
      if (favorites.length > 2) {
        items.addAll(['Más favoritos', ...favorites.skip(2)]);
      }
      if (other.isNotEmpty) items.addAll(['Mis registros', ...other]);
    } else {
      items.addAll(records);
    }
    final category = filters.category;
    final kind = filters.kind;
    final count = [
      kind != null,
      category != null,
      filters.favoritesOnly,
    ].where((active) => active).length;
    final hasHeader = active || !home || categoryError;
    Widget tile(SavedRecord record) => SavedRecordTile(
      key: ValueKey(record.identity),
      record: record,
      documents: widget.documents,
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
        if (home) {
          context.go(record.path);
        } else {
          context.push(record.path);
        }
      },
    );
    final content = SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widget.search.query,
                    onChanged: (_) => _backToTop(),
                    autocorrect: false,
                    enableSuggestions: false,
                    enableIMEPersonalizedLearning: false,
                    smartDashesType: SmartDashesType.disabled,
                    smartQuotesType: SmartQuotesType.disabled,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      labelText: 'Buscar registros',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpiar búsqueda',
                              onPressed: () {
                                _backToTop();
                                widget.search.query.clear();
                              },
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: switch (count) {
                    0 => 'Filtros',
                    1 => 'Filtros (1 activo)',
                    _ => 'Filtros ($count activos)',
                  },
                  onPressed: () async {
                    final selected = await showRecordFilters(context, filters);
                    if (mounted && selected != null) _setFilters(selected);
                  },
                  icon: ExcludeSemantics(
                    child: Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      backgroundColor: theme.colorScheme.primary,
                      textColor: theme.colorScheme.onPrimary,
                      child: const Icon(Icons.tune),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.records.isEmpty && count == 0
                ? widget.empty
                : ListView.separated(
                    controller: _scroll,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount:
                        (hasHeader ? 1 : 0) +
                        (widget.records.isEmpty ? 1 : items.length),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      if (index == 0 && hasHeader) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (count > 0)
                              Wrap(
                                spacing: 8,
                                children: [
                                  if (kind != null)
                                    _chip(
                                      kind.label,
                                      () => _setFilters((
                                        kind: null,
                                        category: category,
                                        favoritesOnly: filters.favoritesOnly,
                                      )),
                                    ),
                                  if (category != null)
                                    _chip(
                                      category.id == null
                                          ? 'Sin categoría'
                                          : categories[category.id] ??
                                                'Categoría',
                                      () => _setFilters((
                                        kind: kind,
                                        category: null,
                                        favoritesOnly: filters.favoritesOnly,
                                      )),
                                    ),
                                  if (filters.favoritesOnly)
                                    _chip(
                                      'Solo favoritos',
                                      () => _setFilters((
                                        kind: kind,
                                        category: category,
                                        favoritesOnly: false,
                                      )),
                                      icon: Icons.star_outline,
                                    ),
                                ],
                              ),
                            if (categoryError) const CategoryRetry(),
                            if (widget.records.isNotEmpty &&
                                widget.addCard != null)
                              widget.addCard!,
                            if (waitingForCategories)
                              const LinearProgressIndicator(),
                            if (active &&
                                !incompleteResults &&
                                widget.records.isNotEmpty) ...[
                              Semantics(
                                header: true,
                                child: Text(
                                  'Resultados',
                                  style: theme.textTheme.headlineSmall,
                                ),
                              ),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  records.length == 1
                                      ? '1 resultado'
                                      : '${records.length} resultados',
                                ),
                              ),
                              if (records.isEmpty) ...[
                                const SizedBox(height: 16),
                                Text(
                                  'No encontramos registros',
                                  style: theme.textTheme.titleLarge,
                                ),
                                const Text(
                                  'Prueba con otra búsqueda o modifica los filtros.',
                                ),
                                TextButton(
                                  onPressed: () {
                                    FocusManager.instance.primaryFocus
                                        ?.unfocus();
                                    widget.search.query.clear();
                                    _setFilters(noRecordFilters);
                                  },
                                  child: const Text(
                                    'Limpiar búsqueda y filtros',
                                  ),
                                ),
                              ],
                            ],
                          ],
                        );
                      }
                      if (widget.records.isEmpty) {
                        return SizedBox(height: 320, child: widget.empty);
                      }
                      final item = items[index - (hasHeader ? 1 : 0)];
                      if (item is List<SavedRecord>) {
                        final colors = theme.colorScheme;
                        return Container(
                          padding: const EdgeInsets.fromLTRB(12, 14, 12, 8),
                          margin: const EdgeInsetsDirectional.only(
                            end: 4,
                            bottom: 8,
                          ),
                          decoration: BoxDecoration(
                            color: colors.onPrimaryContainer,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: colors.primaryContainer,
                                offset: const Offset(4, 4),
                              ),
                            ],
                          ),
                          child: Theme(
                            data: theme.copyWith(
                              colorScheme: colors.copyWith(
                                primary: Colors.white,
                                onSurface: Colors.white,
                                onSurfaceVariant: colors.primaryContainer,
                                outlineVariant: const Color(0xFF7654A0),
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  container: true,
                                  header: true,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Favoritos',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: colors.primaryContainer,
                                            ),
                                      ),
                                      Text(
                                        'A mano',
                                        style: theme.textTheme.headlineSmall
                                            ?.copyWith(color: Colors.white),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 4),
                                for (final record in item) tile(record),
                              ],
                            ),
                          ),
                        );
                      }
                      if (item is String) {
                        return Semantics(
                          header: true,
                          child: Text(
                            item,
                            style: theme.textTheme.headlineSmall,
                          ),
                        );
                      }
                      return tile(item as SavedRecord);
                    },
                  ),
          ),
        ],
      ),
    );
    return content;
  }

  Widget _chip(String label, VoidCallback remove, {IconData? icon}) =>
      InputChip(
        avatar: icon == null ? null : Icon(icon, size: 18),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        deleteButtonTooltipMessage: 'Quitar filtro: $label',
        onDeleted: remove,
      );
}
