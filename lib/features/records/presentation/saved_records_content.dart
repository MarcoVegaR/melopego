import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/records_read.dart';
import '../../addresses/data/address_cards_store.dart';
import '../../addresses/domain/address_card.dart';
import '../../cards/data/bank_cards_store.dart';
import '../../cards/domain/bank_card.dart';
import '../../cards/presentation/bank_card_list_item.dart';
import '../domain/saved_record.dart';
import 'record_list_tile.dart';

class SavedRecordsContent extends StatelessWidget {
  const SavedRecordsContent({
    super.key,
    required this.bankCards,
    required this.addressCards,
    required this.builder,
  });

  final BankCardsStore bankCards;
  final AddressCardsStore addressCards;
  final Widget Function(List<SavedRecord>) builder;

  @override
  Widget build(BuildContext context) => RecordsRead<BankCard>(
    listenable: bankCards,
    read: () => bankCards.cards,
    builder: (context, banks) => RecordsRead<AddressCard>(
      listenable: addressCards,
      read: () => addressCards.cards,
      builder: (context, addresses) {
        final bankError = readFinished(banks) && banks.hasError;
        final addressError = readFinished(addresses) && addresses.hasError;
        if (bankError || addressError) {
          return RecordReadFailure(
            retry: () {
              if (bankError) bankCards.refresh();
              if (addressError) addressCards.refresh();
            },
          );
        }
        if (banks.data case final bankData?) {
          if (addresses.data case final addressData?) {
            if (bankData.isNotEmpty ||
                addressData.isNotEmpty ||
                (readFinished(banks) && readFinished(addresses))) {
              return builder(SavedRecord.combine(bankData, addressData));
            }
          }
        }
        return const Center(child: CircularProgressIndicator());
      },
    ),
  );
}

class SavedRecordTile extends StatelessWidget {
  const SavedRecordTile({super.key, required this.record, required this.onTap});

  final SavedRecord record;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => switch (record) {
    SavedBank(:final card) => BankCardListItem(card: card, onTap: onTap),
    SavedAddress(:final card) => RecordListTile(
      icon: Icons.place_outlined,
      title: card.title,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (card.alias != null && card.address != null)
            Text(card.address!, maxLines: 2, overflow: TextOverflow.ellipsis),
          Text(
            card.locationUrl == null ? 'Dirección' : 'Dirección · Con enlace',
          ),
        ],
      ),
      fullText: () => card.formattedText,
      onTap: onTap,
    ),
  };
}
