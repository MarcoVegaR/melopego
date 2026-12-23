import 'package:material_ui/material_ui.dart';

import '../domain/bank_card.dart';
import '../domain/venezuelan_bank.dart';
import '../domain/bank_card_text.dart';
import '../../records/domain/saved_record.dart';
import '../../records/presentation/record_list_tile.dart';

class BankCardListItem extends StatelessWidget {
  const BankCardListItem({super.key, required this.card, required this.onTap});

  final BankCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = card.title;
    final bankName = card.bankName;
    final holder = card.holder;
    final showsBankInTitle =
        title == bankName || title.startsWith('$bankName · ');
    final showsHolder =
        holder != null && title != holder && !title.endsWith(' · $holder');
    return RecordListTile(
      record: card.id == null ? null : SavedBank(card),
      icon: Icons.account_balance_outlined,
      logoAsset: VenezuelanBank.fromCode(card.bankCode)?.logoAsset,
      title: title,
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
        ].join(' · '),
      ),
      fullText: () => formatBankCardText(card),
      onTap: onTap,
    );
  }
}
