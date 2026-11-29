import '../../records/domain/additional_card.dart';

enum BillingDocumentKind {
  identity('Cédula', 'Cédula de identidad'),
  rif('RIF', 'RIF'),
  passport('Pasaporte', 'Pasaporte'),
  other('Documento', 'Otro documento');

  const BillingDocumentKind(this.label, this.option);

  final String label;
  final String option;

  String normalize(String input) {
    final number = input.trim();
    if (this != identity && this != rif) return number;
    final compact = number.toUpperCase().replaceAll(RegExp(r'[\s.-]'), '');
    if (compact.isEmpty) return compact;
    if (RegExp(r'^[A-Z][0-9]+$').hasMatch(compact)) {
      return '${compact[0]}-${compact.substring(1)}';
    }
    return compact;
  }

  String? validate(String? input) {
    final value = normalize(input ?? '');
    if (value.isEmpty) return 'Introduce el número de documento.';
    return switch (this) {
      identity when !RegExp(r'^(?:[VE]-)?[0-9]+$').hasMatch(value) =>
        'Introduce una cédula numérica, con prefijo V o E si corresponde.',
      rif when !RegExp(r'^[A-Z]-[0-9]+$').hasMatch(value) =>
        'Introduce el RIF con su letra y número.',
      passport || other
          when !RegExp(r'[\p{L}\p{N}]', unicode: true).hasMatch(value) =>
        'Introduce un número de documento válido.',
      _ => null,
    };
  }
}

class BillingCard extends AdditionalCard {
  const BillingCard({
    super.id,
    super.alias,
    super.createdAt,
    super.updatedAt,
    super.categoryId,
    super.isFavorite,
    required this.name,
    required this.documentKind,
    required this.documentNumber,
    this.fiscalAddress,
    this.phone,
    this.email,
  }) : super(kind: AdditionalCardKind.billing);

  final String name;
  final BillingDocumentKind documentKind;
  final String documentNumber;
  final String? fiscalAddress;
  final String? phone;
  final String? email;

  @override
  String get title => alias ?? name;

  @override
  List<({String label, String value})> get fields => [
    (label: 'Nombre o razón social', value: name),
    (label: documentKind.label, value: documentNumber),
    if (fiscalAddress case final value?)
      (label: 'Dirección fiscal', value: value),
    if (phone case final value?) (label: 'Teléfono', value: value),
    if (email case final value?) (label: 'Correo', value: value),
  ];
}
