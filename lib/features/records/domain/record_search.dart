import '../../billing/domain/billing_card.dart';
import '../../categories/domain/category.dart';
import '../../documents/domain/document_record.dart';
import '../../payments/domain/payment_card.dart';
import '../../texts/domain/text_card.dart';
import 'saved_record.dart';

extension RecordKindLabel on RecordKind {
  String get label => switch (this) {
    RecordKind.bank => 'Datos bancarios',
    RecordKind.address => 'Dirección',
    RecordKind.billing => 'Datos de facturación',
    RecordKind.text => 'Texto libre',
    RecordKind.payment => 'Otros medios de pago',
    RecordKind.document => 'Documentos',
  };
}

// Null means all categories; a choice with a null ID means uncategorized.
typedef RecordFilters = ({
  RecordKind? kind,
  CategoryChoice? category,
  bool favoritesOnly,
});

const RecordFilters noRecordFilters = (
  kind: null,
  category: null,
  favoritesOnly: false,
);

final _whitespace = RegExp(r'\s+');
final _vowelMarks = RegExp(r'([aeiou])[\u0300\u0301\u0302\u0308]+');

String normalizeRecordSearch(String value) => value
    .toLowerCase()
    .replaceAll('á', 'a')
    .replaceAll('é', 'e')
    .replaceAll('í', 'i')
    .replaceAll('ó', 'o')
    .replaceAll('ú', 'u')
    .replaceAll('ü', 'u')
    .replaceAllMapped(_vowelMarks, (match) => match[1]!)
    .trim()
    .replaceAll(_whitespace, ' ');

final _formattedNumber = RegExp(r'^[a-z+]?[(). -]*[0-9][0-9(). -]*$');
final _visualSeparators = RegExp(r'[(). -]');

String? _compactNumber(String value) {
  if (!_formattedNumber.hasMatch(value)) return null;
  final compact = value.replaceAll(_visualSeparators, '');
  return compact == value ? null : compact;
}

List<SavedRecord> findSavedRecords(
  List<SavedRecord> records,
  String query,
  RecordFilters filters,
  Map<int, String> categoryNames,
) {
  final normalized = normalizeRecordSearch(query);
  final terms = normalized.isEmpty ? const <String>[] : normalized.split(' ');
  final compactTerms = terms.map(_compactNumber).toList();
  final compactQuery = _compactNumber(normalized);
  if (terms.isEmpty && filters == noRecordFilters) return records;
  return [
    for (final record in records)
      if ((filters.kind == null || filters.kind == record.kind) &&
          (filters.category == null ||
              filters.category!.id == record.categoryId) &&
          (!filters.favoritesOnly || record.isFavorite) &&
          (terms.isEmpty ||
              _matches(
                record,
                categoryNames[record.categoryId],
                terms,
                compactTerms,
                compactQuery,
              )))
        record,
  ];
}

bool _matches(
  SavedRecord record,
  String? category,
  List<String> terms,
  List<String?> compactTerms,
  String? compactQuery,
) {
  final (text, numbers) = _fields(record);
  final fields = [
    record.kind.label,
    category,
    ...text,
    ...numbers,
  ].nonNulls.map(normalizeRecordSearch).toList();
  final identifiers = numbers.nonNulls.map((value) {
    final normalized = normalizeRecordSearch(value);
    return _compactNumber(normalized) ?? normalized;
  }).toList();
  return (compactQuery != null &&
          identifiers.any((value) => value.contains(compactQuery))) ||
      terms.indexed.every((entry) {
        final (index, term) = entry;
        return fields.any((field) => field.contains(term)) ||
            identifiers.any(
              (value) => value.contains(compactTerms[index] ?? term),
            );
      });
}

(List<String?>, List<String?>) _fields(SavedRecord record) => switch (record) {
  SavedBank(:final card) => (
    [
      card.alias,
      card.title,
      card.bankName,
      card.documentType.label,
      card.holder,
      card.accountType?.label,
      card.paymentMethods,
      if (card.documentType.code == 'P')
        '${card.documentType.code}-${card.documentNumber}',
    ],
    [
      card.bankCode,
      card.documentNumber,
      card.phone,
      card.accountNumber,
      if (card.documentType.code != 'P')
        '${card.documentType.code}-${card.documentNumber}',
    ],
  ),
  SavedAddress(:final card) => (
    [
      card.alias,
      card.title,
      card.address,
      card.reference,
      card.locationUrl,
      card.contactName,
    ],
    [card.contactPhone],
  ),
  SavedAdditional(:final card) => switch (card) {
    BillingCard() => (
      [
        card.alias,
        card.title,
        card.name,
        card.documentKind.label,
        card.documentKind.option,
        card.documentNumber,
        card.fiscalAddress,
        card.email,
      ],
      [
        card.phone,
        if (card.documentKind == BillingDocumentKind.identity ||
            card.documentKind == BillingDocumentKind.rif)
          card.documentNumber,
      ],
    ),
    TextCard() => ([card.alias, card.title, card.content], []),
    PaymentCard() => (
      [
        card.alias,
        card.title,
        card.method.label,
        card.methodName,
        card.holder,
        card.email,
        card.paymentUrl,
        card.customDetails,
      ],
      [card.phone, card.binanceUid],
    ),
    _ => ([card.alias, card.title], []),
  },
  SavedDocument(:final document) => (
    [
      document.alias,
      document.title,
      document.type == DocumentType.receipt
          ? 'Comprobante de pago'
          : 'Documento personal',
      document.note,
      document.recipient,
      document.reference,
      document.documentDate?.toIso8601String(),
      document.amount,
      document.currency?.code,
    ],
    [],
  ),
};
