import 'bank_card.dart';
import 'venezuelan_bank.dart';

typedef BankCardField = ({
  String label,
  String display,
  String copy,
  String export,
});

final _accountGroups = RegExp(r'.{4}(?=.)');
final _thousands = RegExp(r'\B(?=(?:\d{3})+(?!\d))');

String? _bankName(BankCard card) =>
    VenezuelanBank.fromCode(card.bankCode)?.displayName;

List<BankCardField> bankCardFields(BankCard card) => [
  if (_bankName(card) case final name?) _field('Banco', name),
  _field('Código bancario', card.bankCode),
  ..._details(card),
];

List<BankCardField> _details(BankCard card) {
  final number = card.documentNumber;
  final documentLabel = switch (card.documentType) {
    DocumentType.venezuelan || DocumentType.foreign => 'Cédula',
    DocumentType.company || DocumentType.government => 'RIF',
    DocumentType.passport => 'Pasaporte',
  };
  final document = switch (card.documentType) {
    DocumentType.venezuelan ||
    DocumentType.foreign => number.replaceAll(_thousands, '.'),
    _ => number,
  };
  return [
    _field(
      documentLabel,
      number,
      display: '${card.documentType.code}-$document',
      export: '${card.documentType.code}-$number',
    ),
    if (card.phone case final phone? when phone.trim().isNotEmpty)
      _field(
        'Teléfono',
        phone,
        display: phone.length == 11
            ? '${phone.substring(0, 4)}-${phone.substring(4)}'
            : phone,
      ),
    if (card.accountNumber case final account? when account.trim().isNotEmpty)
      _field(
        'Cuenta',
        account,
        display: account.replaceAllMapped(
          _accountGroups,
          (match) => '${match[0]} ',
        ),
      ),
    if (card.holder case final holder? when holder.trim().isNotEmpty)
      _field('Titular', holder),
    if (card.accountType case final type?) _field('Tipo de cuenta', type.label),
  ];
}

BankCardField _field(
  String label,
  String copy, {
  String? display,
  String? export,
}) => (
  label: label,
  display: display ?? copy,
  copy: copy,
  export: export ?? copy,
);

String formatBankCardText(BankCard card) {
  final bankName = _bankName(card);
  final fields = bankCardFields(card);
  return [
    if (bankName case final name?) 'Banco: $name (${card.bankCode})',
    if (bankName == null) 'Código bancario: ${card.bankCode}',
    for (final field in fields.skip(bankName == null ? 1 : 2))
      '${field.label}: ${field.export}',
  ].join('\n');
}
