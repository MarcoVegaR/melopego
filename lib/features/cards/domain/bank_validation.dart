import 'bank_card.dart';
import 'venezuelan_bank.dart';

final _separators = RegExp(r'[\s\-]');
final _documentSeparators = RegExp(r'[\s.\-]');
final _digits = RegExp(r'^[0-9]+$');
final _rif = RegExp(r'^[0-9]{9}$');
final _passport = RegExp(r'^[A-Z0-9]+(?:[ -][A-Z0-9]+)*$');
final _mobile = RegExp(r'^04[12][246][0-9]{7}$');
final _internationalMobile = RegExp(r'^(?:\+58|0058|58)(4[0-9]{9})$');
final _ccc = RegExp(r'^[0-9]{20}$');

String? optionalBankText(String value) {
  final trimmed = value.trim();
  return trimmed.isEmpty ? null : trimmed;
}

String normalizeDocument(DocumentType type, String value) {
  final text = value.trim().toUpperCase();
  if (type == DocumentType.passport) {
    // A leading letter or separator can be part of the passport number.
    return text;
  }
  final normalized = text.replaceAll(_documentSeparators, '');
  return normalized.startsWith(type.code)
      ? normalized.substring(1)
      : normalized;
}

String normalizePhone(String value) {
  final compact = value.replaceAll(RegExp(r'[\s()\-]'), '');
  final international = _internationalMobile.firstMatch(compact);
  return international == null ? compact : '0${international[1]}';
}

String normalizeAccount(String value) => value.replaceAll(_separators, '');

String? validateBank(String? code, {String? existingCode}) {
  if (code == null) return 'Selecciona un banco.';
  // Keep cards readable and editable if a later catalog retires their code.
  if (code == existingCode || VenezuelanBank.fromCode(code) != null) {
    return null;
  }
  return 'Selecciona un banco del catálogo.';
}

String? validateDocumentType(DocumentType? type) =>
    type == null ? 'Selecciona un tipo de documento.' : null;

String? validateDocument(DocumentType? type, String value) {
  if (value.trim().isEmpty) return 'Introduce el número de documento.';
  if (type == null) return null;
  final normalized = normalizeDocument(type, value);
  return switch (type) {
    DocumentType.venezuelan || DocumentType.foreign =>
      _digits.hasMatch(normalized) ? null : 'Introduce una cédula numérica.',
    DocumentType.company || DocumentType.government =>
      _rif.hasMatch(normalized) ? null : 'Introduce los 9 dígitos del RIF.',
    DocumentType.passport =>
      _passport.hasMatch(normalized) ? null : 'Introduce un pasaporte válido.',
  };
}

String? validatePhone(String phone, {required String account}) {
  if (phone.trim().isEmpty) {
    return account.trim().isEmpty
        ? 'Introduce un número de teléfono o un número de cuenta.'
        : null;
  }
  return _mobile.hasMatch(normalizePhone(phone))
      ? null
      : 'Introduce un número móvil venezolano válido.';
}

String? validateAccount(String value, {required String? bankCode}) {
  if (value.trim().isEmpty) return null;
  final account = normalizeAccount(value);
  if (!_ccc.hasMatch(account)) return 'Introduce los 20 dígitos de la cuenta.';
  if (bankCode != null && !account.startsWith(bankCode)) {
    return 'El número de cuenta no corresponde al banco seleccionado.';
  }
  return null;
}
