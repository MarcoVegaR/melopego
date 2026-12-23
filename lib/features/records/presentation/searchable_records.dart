import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/records_read.dart';
import '../../categories/presentation/category_picker.dart';
import '../../documents/data/documents_store.dart';
import '../domain/record_search.dart';
import '../domain/saved_record.dart';
import 'record_create_bar.dart';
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
    required this.createAction,
    this.home = false,
  });

  final List<SavedRecord> records;
  final RecordSearchState search;
  final Widget empty;
  final DocumentsStore documents;
  final Widget createAction;
  final bool home;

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
    final colors = theme.colorScheme;
    final home = widget.home;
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
      if (favorites.isNotEmpty) items.addAll(['Favoritos', ...favorites]);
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
    final hasHeader = active || categoryError;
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
                      floatingLabelBehavior: FloatingLabelBehavior.never,
                      filled: true,
                      fillColor: colors.surface,
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Limpiar búsqueda',
                              onPressed: () {
                                _backToTop();
                                widget.search.query.clear();
                              },
                              icon: const Icon(Icons.close_rounded),
                            ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: colors.outlineVariant),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(
                          color: colors.primary,
                          width: 1.4,
                        ),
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
                  style: IconButton.styleFrom(
                    backgroundColor: colors.primaryContainer,
                    foregroundColor: colors.onPrimaryContainer,
                    fixedSize: const Size(54, 54),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: () async {
                    final selected = await showRecordFilters(context, filters);
                    if (mounted && selected != null) _setFilters(selected);
                  },
                  icon: ExcludeSemantics(
                    child: Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      backgroundColor: colors.primary,
                      textColor: colors.onPrimary,
                      child: const Icon(Icons.tune_rounded),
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
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                    itemCount:
                        (hasHeader ? 1 : 0) +
                        (widget.records.isEmpty ? 1 : items.length),
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      if (index == 0 && hasHeader) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (count > 0)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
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
                                        icon: Icons.star_outline_rounded,
                                      ),
                                  ],
                                ),
                              ),
                            if (categoryError) const CategoryRetry(),
                            if (waitingForCategories)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 8),
                                child: LinearProgressIndicator(),
                              ),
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
                              const SizedBox(height: 2),
                              Semantics(
                                liveRegion: true,
                                child: Text(
                                  records.length == 1
                                      ? '1 resultado'
                                      : '${records.length} resultados',
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              if (records.isEmpty) ...[
                                const SizedBox(height: 20),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: colors.surface,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: colors.outlineVariant,
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Icon(
                                        Icons.search_off_rounded,
                                        color: colors.primary,
                                        size: 28,
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        'No encontramos registros',
                                        style: theme.textTheme.titleLarge,
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        'Prueba con otra búsqueda o modifica los filtros.',
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                              color: colors.onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 12),
                                      TextButton(
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 10,
                                          ),
                                        ),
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
                      if (item == 'Favoritos') {
                        return _sectionHeader(
                          'Favoritos',
                          icon: Icons.star_rounded,
                        );
                      }
                      if (item is String) {
                        return _sectionHeader(item);
                      }
                      return tile(item as SavedRecord);
                    },
                  ),
          ),
          if (widget.records.isNotEmpty)
            RecordCreateBar(action: widget.createAction),
        ],
      ),
    );
    return content;
  }

  Widget _sectionHeader(String label, {IconData? icon}) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Padding(
      padding: EdgeInsets.only(
        top: icon == null && label == 'Mis registros' ? 8 : 4,
      ),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: colors.primary),
            const SizedBox(width: 6),
          ],
          Expanded(
            child: Semantics(
              header: true,
              child: Text(label, style: theme.textTheme.titleLarge),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, VoidCallback remove, {IconData? icon}) =>
      InputChip(
        avatar: icon == null ? null : Icon(icon, size: 18),
        label: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
        deleteButtonTooltipMessage: 'Quitar filtro: $label',
        onDeleted: remove,
      );
}
