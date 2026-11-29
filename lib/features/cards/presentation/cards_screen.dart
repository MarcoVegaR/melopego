import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../data/bank_cards_store.dart';
import '../domain/bank_card_text.dart';
import 'bank_card_actions.dart';
import 'bank_cards_content.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({super.key, required this.store});

  final BankCardsStore store;

  @override
  Widget build(BuildContext context) {
    final add = FilledButton.icon(
      onPressed: () => context.push('/records/new/bank-details'),
      icon: const Icon(Icons.add),
      label: const Text('Nueva tarjeta'),
    );
    return BankCardsContent(
      store: store,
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
              return Card(
                child: ListTile(
                  leading: Icon(
                    Icons.account_balance_outlined,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  title: Text(card.title),
                  subtitle: Text(
                    [
                      if (card.alias != null) card.bankName,
                      if (card.alias != null && card.holder != null)
                        card.holder!,
                      card.paymentMethods,
                    ].join('\n'),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: 'Copiar todo',
                        icon: const Icon(Icons.content_copy_outlined),
                        onPressed: () =>
                            copyBankText(context, formatBankCardText(card)),
                      ),
                      IconButton(
                        tooltip: 'Compartir todo',
                        icon: const Icon(Icons.share_outlined),
                        onPressed: () =>
                            shareBankText(context, formatBankCardText(card)),
                      ),
                    ],
                  ),
                  onTap: () => context.go('/cards/${card.id}'),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
