import '../../addresses/domain/address_card.dart';
import '../../cards/domain/bank_card.dart';

enum RecordKind { bank, address }

sealed class SavedRecord {
  const SavedRecord(this.kind, this.id, this.createdAt);

  final RecordKind kind;
  final int id;
  final DateTime? createdAt;

  (RecordKind, int) get identity => (kind, id);
  String get path => '${kind == RecordKind.bank ? '/cards' : '/addresses'}/$id';

  static List<SavedRecord> combine(
    List<BankCard> banks,
    List<AddressCard> addresses,
  ) =>
      [
        for (final bank in banks) SavedBank(bank),
        for (final address in addresses) SavedAddress(address),
      ]..sort((a, b) {
        final creation = (b.createdAt?.millisecondsSinceEpoch ?? 0).compareTo(
          a.createdAt?.millisecondsSinceEpoch ?? 0,
        );
        if (creation != 0) return creation;
        final kind = a.kind.index.compareTo(b.kind.index);
        return kind == 0 ? b.id.compareTo(a.id) : kind;
      });
}

final class SavedBank extends SavedRecord {
  SavedBank(this.card) : super(RecordKind.bank, card.id!, card.createdAt);
  final BankCard card;
}

final class SavedAddress extends SavedRecord {
  SavedAddress(this.card) : super(RecordKind.address, card.id!, card.createdAt);
  final AddressCard card;
}
