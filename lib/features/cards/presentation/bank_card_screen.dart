import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/record_field_tile.dart';
import '../../../core/widgets/text_actions.dart';
import '../../records/domain/saved_record.dart';
import '../../records/presentation/record_organization.dart';
import '../data/bank_cards_store.dart';
import '../domain/bank_card.dart';
import '../domain/bank_card_text.dart';
import 'bank_card_form.dart';
import 'bank_cards_content.dart';

class BankCardScreen extends StatelessWidget {
  const BankCardScreen({
    super.key,
    required this.store,
    required this.id,
    this.editing = false,
  });

  final BankCardsStore store;
  final int? id;
  final bool editing;

  @override
  Widget build(BuildContext context) {
    return BankCardsContent(
      store: store,
      builder: (cards) {
        final card = cards.where((card) => card.id == id).firstOrNull;
        if (card == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Tarjeta no disponible')),
            body: Center(
              child: TextButton(
                onPressed: () => context.pop(),
                child: const Text('Volver'),
              ),
            ),
          );
        }
        return editing
            ? BankCardForm(store: store, card: card)
            : _BankCardDetail(store: store, card: card);
      },
    );
  }
}

class _BankCardDetail extends StatefulWidget {
  const _BankCardDetail({required this.store, required this.card});

  final BankCardsStore store;
  final BankCard card;

  @override
  State<_BankCardDetail> createState() => _BankCardDetailState();
}

class _BankCardDetailState extends State<_BankCardDetail> {
  bool _deleting = false;

  Future<void> _delete() async {
    setState(() => _deleting = true);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Eliminar esta tarjeta?'),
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
            content: Text('No se eliminó la tarjeta. Inténtalo de nuevo.'),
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
    final rows = bankCardFields(card);
    final record = SavedBank(card);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Datos bancarios'),
        actions: [
          FavoriteButton(record: record),
          RecordDetailMenu(
            record: record,
            tooltip: 'Acciones de tarjeta',
            enabled: !_deleting,
            onEdit: () => context.push('${record.path}/edit'),
            onDelete: _delete,
            editLabel: 'Editar tarjeta',
            deleteLabel: 'Eliminar tarjeta',
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: const Icon(Icons.account_balance_outlined),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(card.title, style: theme.textTheme.headlineSmall),
                      const SizedBox(height: 4),
                      Text(
                        card.paymentMethods,
                        style: TextStyle(color: colors.onPrimaryContainer),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            RecordOrganizationSection(categoryId: record.categoryId),
            Card(
              child: Column(
                children: [
                  for (final (index, field) in rows.indexed) ...[
                    if (index > 0) const Divider(height: 1),
                    RecordFieldTile(
                      label: field.label,
                      value: field.copy,
                      display: field.display,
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
                  onPressed: () =>
                      copyRecordText(context, formatBankCardText(card)),
                  icon: const Icon(Icons.content_copy_outlined),
                  label: const Text('Copiar todo'),
                ),
                FilledButton.icon(
                  onPressed: () =>
                      shareRecordText(context, formatBankCardText(card)),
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
