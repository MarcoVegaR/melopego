import '../../addresses/domain/address_card.dart';
import '../../cards/domain/bank_card.dart';
import '../../documents/domain/document_record.dart';
import 'additional_card.dart';

enum RecordKind { bank, address, billing, text, payment, document }

sealed class SavedRecord {
  const SavedRecord(this.kind, this.id, this.createdAt);

  final RecordKind kind;
  final int id;
  final DateTime? createdAt;

  int? get categoryId => switch (this) {
    SavedBank(:final card) => card.categoryId,
    SavedAddress(:final card) => card.categoryId,
    SavedAdditional(:final card) => card.categoryId,
    SavedDocument(:final document) => document.categoryId,
  };

  bool get isFavorite => switch (this) {
    SavedBank(:final card) => card.isFavorite,
    SavedAddress(:final card) => card.isFavorite,
    SavedAdditional(:final card) => card.isFavorite,
    SavedDocument(:final document) => document.isFavorite,
  };

  (RecordKind, int) get identity => (kind, id);
  String get path => switch (kind) {
    RecordKind.bank => '/cards/$id',
    RecordKind.address => '/addresses/$id',
    RecordKind.billing => AdditionalCardKind.billing.detailPath(id),
    RecordKind.text => AdditionalCardKind.text.detailPath(id),
    RecordKind.payment => AdditionalCardKind.payment.detailPath(id),
    RecordKind.document => '/documents/$id',
  };

  static List<SavedRecord> combine(
    List<BankCard> banks,
    List<AddressCard> addresses, [
    List<AdditionalCard> additional = const [],
    List<DocumentRecord> documents = const [],
  ]) =>
      [
        for (final bank in banks) SavedBank(bank),
        for (final address in addresses) SavedAddress(address),
        for (final card in additional) SavedAdditional(card),
        for (final document in documents) SavedDocument(document),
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

final class SavedAdditional extends SavedRecord {
  SavedAdditional(this.card)
    : super(
        switch (card.kind) {
          AdditionalCardKind.billing => RecordKind.billing,
          AdditionalCardKind.text => RecordKind.text,
          AdditionalCardKind.payment => RecordKind.payment,
        },
        card.id!,
        card.createdAt,
      );

  final AdditionalCard card;
}

final class SavedDocument extends SavedRecord {
  SavedDocument(this.document)
    : super(RecordKind.document, document.id!, document.createdAt);

  final DocumentRecord document;

  @override
  int? get categoryId => document.categoryId;
}
