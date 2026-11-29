import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/record_field_tile.dart';
import '../../../core/widgets/records_read.dart';
import '../../../core/widgets/text_actions.dart';
import '../../records/domain/saved_record.dart';
import '../../records/presentation/record_organization.dart';
import '../data/address_cards_store.dart';
import '../domain/address_card.dart';
import '../domain/address_validation.dart';
import 'address_card_form.dart';

class AddressCardScreen extends StatelessWidget {
  const AddressCardScreen({
    super.key,
    required this.store,
    required this.id,
    this.editing = false,
  });

  final AddressCardsStore store;
  final int? id;
  final bool editing;

  @override
  Widget build(BuildContext context) => RecordsRead<AddressCard>(
    listenable: store,
    read: () => store.cards,
    builder: (context, snapshot) {
      if (snapshot.data case final cards?) {
        final card = cards.where((card) => card.id == id).firstOrNull;
        if (card != null) {
          return editing
              ? AddressCardForm(store: store, card: card)
              : _AddressDetail(store: store, card: card);
        }
        if (readFinished(snapshot)) {
          return Scaffold(
            appBar: AppBar(title: const Text('Dirección')),
            body: const Center(child: Text('Dirección no disponible')),
          );
        }
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Dirección')),
        body: readFinished(snapshot) && snapshot.hasError
            ? RecordReadFailure(retry: store.refresh)
            : const Center(child: CircularProgressIndicator()),
      );
    },
  );
}

class _AddressDetail extends StatefulWidget {
  const _AddressDetail({required this.store, required this.card});

  final AddressCardsStore store;
  final AddressCard card;

  @override
  State<_AddressDetail> createState() => _AddressDetailState();
}

class _AddressDetailState extends State<_AddressDetail> {
  bool _deleting = false;

  Future<void> _delete() async {
    setState(() => _deleting = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar esta dirección?'),
        content: const Text('Esta acción no se puede deshacer.'),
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
    if (confirmed == true) {
      try {
        await widget.store.delete(widget.card.id!);
        if (mounted) context.pop();
        return;
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se eliminó la dirección. Inténtalo de nuevo.'),
          ),
        );
      }
    }
    setState(() => _deleting = false);
  }

  @override
  Widget build(BuildContext context) {
    final card = widget.card;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final url = card.locationUrl;
    final record = SavedAddress(card);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dirección'),
        actions: [
          FavoriteButton(record: record),
          RecordDetailMenu(
            record: record,
            tooltip: 'Acciones de dirección',
            enabled: !_deleting,
            onEdit: () => context.push('${record.path}/edit'),
            onDelete: _delete,
            editLabel: 'Editar dirección',
            deleteLabel: 'Eliminar dirección',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: colors.primaryContainer,
                foregroundColor: colors.onPrimaryContainer,
                child: const Icon(Icons.place_outlined),
              ),
              title: Text(card.title, style: theme.textTheme.headlineSmall),
            ),
            RecordOrganizationSection(categoryId: record.categoryId),
            Card(
              child: Column(
                children: [
                  for (final (index, field) in card.fields.indexed) ...[
                    if (index > 0) const Divider(height: 1),
                    RecordFieldTile(label: field.label, value: field.value),
                    if (field.label == 'Ubicación' &&
                        url != null &&
                        isWebLocation(url))
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: const EdgeInsetsDirectional.only(
                            start: 8,
                            bottom: 4,
                          ),
                          child: TextButton.icon(
                            onPressed: () => openLocation(context, url),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Abrir ubicación'),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            OverflowBar(
              spacing: 8,
              overflowSpacing: 8,
              alignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () => copyRecordText(context, card.formattedText),
                  icon: const Icon(Icons.content_copy_outlined),
                  label: const Text('Copiar todo'),
                ),
                FilledButton.icon(
                  onPressed: () => shareRecordText(context, card.formattedText),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Compartir todo'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
