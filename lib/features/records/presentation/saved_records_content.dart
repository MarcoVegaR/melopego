import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/records_read.dart';
import '../../addresses/data/address_cards_store.dart';
import '../../addresses/domain/address_card.dart';
import '../../cards/data/bank_cards_store.dart';
import '../../cards/domain/bank_card.dart';
import '../../cards/presentation/bank_card_list_item.dart';
import '../../payments/domain/payment_card.dart';
import '../../texts/domain/text_card.dart';
import '../data/additional_cards_store.dart';
import '../domain/additional_card.dart';
import '../domain/saved_record.dart';
import 'additional_card_screen.dart';
import 'record_list_tile.dart';

class SavedRecordsContent extends StatelessWidget {
  const SavedRecordsContent({
    super.key,
    required this.bankCards,
    required this.addressCards,
    required this.additionalCards,
    required this.builder,
  });

  final BankCardsStore bankCards;
  final AddressCardsStore addressCards;
  final AdditionalCardsStore additionalCards;
  final Widget Function(List<SavedRecord>) builder;

  @override
  Widget build(BuildContext context) => RecordsRead<BankCard>(
    listenable: bankCards,
    read: () => bankCards.cards,
    builder: (context, banks) => RecordsRead<AddressCard>(
      listenable: addressCards,
      read: () => addressCards.cards,
      builder: (context, addresses) => RecordsRead<AdditionalCard>(
        listenable: additionalCards,
        read: () => additionalCards.cards,
        builder: (context, additional) {
          final bankError = readFinished(banks) && banks.hasError;
          final addressError = readFinished(addresses) && addresses.hasError;
          final additionalError =
              readFinished(additional) && additional.hasError;
          if (bankError || addressError || additionalError) {
            return RecordReadFailure(
              retry: () {
                if (bankError) bankCards.refresh();
                if (addressError) addressCards.refresh();
                if (additionalError) additionalCards.refresh();
              },
            );
          }
          if ((banks.data, addresses.data, additional.data) case (
            final bankData?,
            final addressData?,
            final additionalData?,
          )) {
            final records = SavedRecord.combine(
              bankData,
              addressData,
              additionalData,
            );
            if (records.isNotEmpty ||
                (readFinished(banks) &&
                    readFinished(addresses) &&
                    readFinished(additional))) {
              return builder(records);
            }
          }
          return const Center(child: CircularProgressIndicator());
        },
      ),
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
      record: record,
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
    SavedAdditional(:final card) => RecordListTile(
      record: record,
      icon: additionalCardIcon(card),
      title: card.title,
      subtitle: Text(
        switch (card) {
          PaymentCard(:final methodName, :final holder) =>
            holder != null && card.alias != null
                ? '$methodName · $holder'
                : methodName,
          TextCard(:final preview) => 'Texto libre · $preview',
          _ => card.kind.label,
        },
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      fullText: () => card.formattedText,
      onTap: onTap,
      isFreeText: card is TextCard,
    ),
  };
}
