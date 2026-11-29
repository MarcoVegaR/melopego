import 'venezuelan_bank.dart';

enum DocumentType {
  venezuelan('V', 'V · Cédula venezolana'),
  foreign('E', 'E · Cédula de extranjero'),
  company('J', 'J · RIF jurídico'),
  government('G', 'G · RIF gubernamental'),
  passport('P', 'P · Pasaporte');

  const DocumentType(this.code, this.label);

  final String code;
  final String label;
}

enum BankAccountType {
  checking('checking', 'Corriente'),
  savings('savings', 'Ahorro');

  const BankAccountType(this.code, this.label);

  final String code;
  final String label;
}

class BankCard {
  const BankCard({
    this.id,
    required this.bankCode,
    required this.documentType,
    required this.documentNumber,
    this.phone,
    this.accountNumber,
    this.accountType,
    this.holder,
    this.alias,
    this.createdAt,
    this.updatedAt,
    this.categoryId,
    this.isFavorite = false,
  });

  final int? id;
  final String bankCode;
  final DocumentType documentType;
  final String documentNumber;
  final String? phone;
  final String? accountNumber;
  final BankAccountType? accountType;
  final String? holder;
  final String? alias;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final int? categoryId;
  final bool isFavorite;

  String get bankName =>
      VenezuelanBank.fromCode(bankCode)?.displayName ?? 'Banco $bankCode';

  String get title =>
      alias ?? (holder == null ? bankName : '$bankName · $holder');

  String get paymentMethods => switch ((phone, accountNumber)) {
    (null, _) => 'Transferencia',
    (_, null) => 'Pago Móvil',
    _ => 'Pago Móvil y transferencia',
  };
}
