import 'package:material_ui/material_ui.dart';

import '../domain/bank_card.dart';
import '../domain/bank_card_text.dart';
import 'bank_card_actions.dart';

class BankCardListItem extends StatelessWidget {
  const BankCardListItem({super.key, required this.card, required this.onTap});

  final BankCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final title = card.title;
    final bankName = card.bankName;
    final holder = card.holder;
    final showsBankInTitle =
        title == bankName || title.startsWith('$bankName · ');
    final showsHolder =
        holder != null && title != holder && !title.endsWith(' · $holder');
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: Icon(
              Icons.account_balance_outlined,
              color: colors.primary,
            ),
            title: Text(title),
            subtitle: Text(
              [
                if (showsBankInTitle)
                  'Código ${card.bankCode}'
                else if (bankName == 'Banco ${card.bankCode}')
                  bankName
                else
                  '${card.bankCode} · $bankName',
                if (showsHolder) holder,
                card.paymentMethods,
              ].join('\n'),
            ),
            onTap: onTap,
          ),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 8, bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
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
          ),
        ],
      ),
    );
  }
}
