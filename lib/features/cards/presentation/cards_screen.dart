import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../addresses/data/address_cards_store.dart';
import '../../records/data/additional_cards_store.dart';
import '../../records/presentation/saved_records_content.dart';
import '../data/bank_cards_store.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({
    super.key,
    required this.bankCards,
    required this.addressCards,
    required this.additionalCards,
  });

  final BankCardsStore bankCards;
  final AddressCardsStore addressCards;
  final AdditionalCardsStore additionalCards;

  @override
  Widget build(BuildContext context) {
    final add = FilledButton.icon(
      onPressed: () async {
        final detail = await context.push<String>('/records/new?from=cards');
        if (context.mounted && detail != null) context.push(detail);
      },
      icon: const Icon(Icons.add),
      label: const Text('Nueva tarjeta'),
    );
    return SavedRecordsContent(
      bankCards: bankCards,
      addressCards: addressCards,
      additionalCards: additionalCards,
      builder: (cards) {
        if (cards.isEmpty) {
          return EmptyState(
            icon: Icons.credit_card,
            title: 'Aún no hay tarjetas',
            description: 'Aquí verás los datos de uso frecuente que guardes.',
            action: add,
          );
        }
        return SafeArea(
          child: ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: cards.length + 1,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              if (index == 0) {
                return Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: add,
                );
              }
              final card = cards[index - 1];
              return SavedRecordTile(
                key: ValueKey(card.identity),
                record: card,
                onTap: () => context.push(card.path),
              );
            },
          ),
        );
      },
    );
  }
}
