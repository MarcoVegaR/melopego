import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/record_field_tile.dart';
import '../../../core/widgets/record_detail_header.dart';
import '../../../core/widgets/records_read.dart';
import '../../../core/widgets/text_actions.dart';
import '../../billing/domain/billing_card.dart';
import '../../billing/presentation/billing_card_form.dart';
import '../../payments/domain/payment_card.dart';
import '../../payments/presentation/payment_card_form.dart';
import '../../texts/domain/text_card.dart';
import '../../texts/presentation/text_card_form.dart';
import '../data/additional_cards_store.dart';
import '../domain/additional_card.dart';
import '../domain/saved_record.dart';
import 'record_organization.dart';
import 'additional_card_form.dart';

IconData additionalCardIcon(AdditionalCard card) => switch (card) {
  PaymentCard(:final method) => paymentMethodIcon(method),
  BillingCard() => Icons.description_outlined,
  _ => Icons.notes_outlined,
};

class AdditionalCardScreen extends StatelessWidget {
  const AdditionalCardScreen({
    super.key,
    required this.store,
    required this.kind,
    required this.id,
    this.editing = false,
  });

  final AdditionalCardsStore store;
  final AdditionalCardKind kind;
  final int? id;
  final bool editing;

  @override
  Widget build(BuildContext context) => RecordsRead<AdditionalCard>(
    listenable: store,
    read: () => store.cards,
    builder: (context, snapshot) {
      final card = snapshot.data
          ?.where((card) => card.kind == kind && card.id == id)
          .firstOrNull;
      if (card != null) {
        if (!editing) return _AdditionalDetail(store: store, card: card);
        return switch (card) {
          BillingCard() => BillingCardForm(
            store: store,
            card: card,
            returnToSelector: false,
          ),
          PaymentCard() => PaymentCardForm(
            store: store,
            card: card,
            returnToSelector: false,
          ),
          TextCard() => TextCardForm(
            store: store,
            card: card,
            returnToSelector: false,
          ),
          _ => throw StateError('Unsupported card type'),
        };
      }
      return Scaffold(
        appBar: AppBar(title: Text(kind.label)),
        body: !readFinished(snapshot)
            ? const Center(child: CircularProgressIndicator())
            : snapshot.hasError
            ? RecordReadFailure(retry: store.refresh)
            : const Center(child: Text('Registro no disponible')),
      );
    },
  );
}

class _AdditionalDetail extends StatefulWidget {
  const _AdditionalDetail({required this.store, required this.card});

  final AdditionalCardsStore store;
  final AdditionalCard card;

  @override
  State<_AdditionalDetail> createState() => _AdditionalDetailState();
}

class _AdditionalDetailState extends State<_AdditionalDetail> {
  bool _deleting = false;

  Future<void> _delete() async {
    setState(() => _deleting = true);
    final confirmed = await confirmRecordAction(
      context,
      title: '¿Eliminar este registro?',
      message: 'Esta acción no se puede deshacer.',
      action: 'Eliminar',
    );
    if (!mounted) return;
    if (confirmed) {
      try {
        await widget.store.delete(widget.card.kind, widget.card.id!);
        if (mounted) context.pop();
        return;
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se eliminó el registro. Inténtalo de nuevo.'),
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
    final url = card is PaymentCard ? card.paymentUrl : null;
    final fields = card.fields;
    final isText = card is TextCard;
    final record = SavedAdditional(card);
    return Scaffold(
      appBar: AppBar(
        title: Text(card.kind.label),
        actions: [
          FavoriteButton(record: record),
          RecordDetailMenu(
            record: record,
            tooltip: 'Acciones del registro',
            enabled: !_deleting,
            onEdit: () => context.push('${record.path}/edit'),
            onDelete: _delete,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            RecordDetailHeader(
              icon: additionalCardIcon(card),
              title: card.title,
            ),
            Card(
              child: isText
                  ? Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        card.content,
                        style: theme.textTheme.bodyLarge,
                      ),
                    )
                  : Column(
                      children: [
                        for (final (index, field) in fields.indexed) ...[
                          if (index > 0) const Divider(height: 1),
                          RecordFieldTile(
                            label: field.label,
                            value: field.value,
                          ),
                        ],
                        if (url != null && isPayPalMeLink(url))
                          Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: TextButton.icon(
                              onPressed: () => openLocation(
                                context,
                                url,
                                errorMessage:
                                    'No se pudo abrir el enlace PayPal.Me.',
                              ),
                              icon: const Icon(Icons.open_in_new),
                              label: const Text('Abrir enlace PayPal.Me'),
                            ),
                          ),
                      ],
                    ),
            ),
            RecordOrganizationSection(categoryId: record.categoryId),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 4, 16, 8),
        child: OverflowBar(
          spacing: 8,
          overflowSpacing: 8,
          alignment: MainAxisAlignment.end,
          children: [
            OutlinedButton.icon(
              style: isText
                  ? OutlinedButton.styleFrom(
                      backgroundColor: theme.colorScheme.onPrimaryContainer,
                      foregroundColor: theme.colorScheme.onPrimary,
                    )
                  : null,
              onPressed: () => copyRecordText(context, card.formattedText),
              icon: const Icon(Icons.content_copy_outlined),
              label: Text(isText ? 'Copiar' : 'Copiar todo'),
            ),
            FilledButton.icon(
              style: isText
                  ? FilledButton.styleFrom(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      foregroundColor: theme.colorScheme.onPrimaryContainer,
                    )
                  : null,
              onPressed: () => shareRecordText(context, card.formattedText),
              icon: const Icon(Icons.share_outlined),
              label: Text(isText ? 'Compartir' : 'Compartir todo'),
            ),
          ],
        ),
      ),
    );
  }
}
