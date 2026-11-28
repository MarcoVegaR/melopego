import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../data/bank_cards_store.dart';
import '../domain/bank_card.dart';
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
                onPressed: () => context.go('/cards'),
                child: const Text('Volver a Tarjetas'),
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
        if (mounted) context.go('/cards');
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
    final rows = [
      if (card.alias != null)
        ('Banco', '${card.bankName} · ${card.bankCode}')
      else
        ('Código bancario', card.bankCode),
      if (card.holder case final value?) ('Titular', value),
      (card.documentType.label, card.documentNumber),
      if (card.phone case final value?) ('Teléfono de Pago Móvil', value),
      if (card.accountNumber case final value?) ('Número de cuenta', value),
      if (card.accountType case final value?) ('Tipo de cuenta', value.label),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de tarjeta'),
        actions: [
          IconButton(
            tooltip: 'Editar tarjeta',
            onPressed: _deleting
                ? null
                : () => context.go('/cards/${card.id}/edit'),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(card.title, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(
              card.paymentMethods,
              style: TextStyle(color: theme.colorScheme.onPrimaryContainer),
            ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  for (final (index, (label, value)) in rows.indexed) ...[
                    if (index > 0) const Divider(height: 1),
                    ListTile(title: Text(label), subtitle: Text(value)),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                onPressed: _deleting ? null : _delete,
                icon: const Icon(Icons.delete_outline),
                label: const Text('Eliminar tarjeta'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
