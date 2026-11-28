import 'package:flutter_test/flutter_test.dart';
import 'package:melopego/features/cards/domain/bank_card.dart';
import 'package:melopego/features/cards/domain/bank_validation.dart';
import 'package:melopego/features/cards/domain/venezuelan_bank.dart';

void main() {
  test('El catálogo conserva 27 códigos únicos de cuatro dígitos', () {
    final banks = VenezuelanBank.values;
    expect(banks, hasLength(27));
    expect(banks.map((bank) => bank.code).toSet(), hasLength(banks.length));
    for (final bank in banks) {
      expect(bank.code, matches(r'^0\d{3}$'));
      expect(bank.displayName.trim(), isNotEmpty);
      expect(VenezuelanBank.fromCode(bank.code), bank);
    }
    expect(VenezuelanBank.fromCode('116'), isNull);
    expect(VenezuelanBank.fromCode('0116'), isNull);
  });

  test('Búsqueda por nombre, código y alias, sin distinguir acentos', () {
    expect(VenezuelanBank.search('  BANESCO '), [VenezuelanBank.banesco]);
    expect(VenezuelanBank.search('0134'), [VenezuelanBank.banesco]);
    expect(VenezuelanBank.search('bdv'), [VenezuelanBank.venezuela]);
    expect(VenezuelanBank.search('caroni'), [VenezuelanBank.caroni]);
    expect(VenezuelanBank.search('BNC'), [VenezuelanBank.nacionalCredito]);
    expect(VenezuelanBank.search(''), hasLength(27));
    expect(VenezuelanBank.search('no existe'), isEmpty);
  });

  test('Banco obligatorio y códigos retirados conservados al editar', () {
    expect(validateBank(null), isNotNull);
    expect(validateBank('9999'), isNotNull);
    expect(validateBank('0134'), isNull);
    expect(validateBank('0116', existingCode: '0116'), isNull);
    const historical = BankCard(
      bankCode: '0116',
      documentType: DocumentType.venezuelan,
      documentNumber: '00123456',
    );
    expect(historical.title, 'Banco 0116');
  });

  test('Documentos: cédulas, RIF y pasaporte mantienen su significado', () {
    expect(validateDocumentType(null), isNotNull);
    expect(validateDocumentType(DocumentType.foreign), isNull);
    expect(validateDocument(DocumentType.foreign, ' '), isNotNull);
    expect(normalizeDocument(DocumentType.venezuelan, ' v-001.234 '), '001234');
    expect(validateDocument(DocumentType.venezuelan, '12'), isNull);
    expect(validateDocument(DocumentType.foreign, 'E-00123456'), isNull);
    expect(validateDocument(DocumentType.foreign, 'V-00123456'), isNotNull);
    expect(validateDocument(DocumentType.company, 'J-00012345-6'), isNull);
    expect(validateDocument(DocumentType.government, 'G-00012345-6'), isNull);
    expect(validateDocument(DocumentType.company, 'J-0123456'), isNotNull);
    expect(
      normalizeDocument(DocumentType.company, 'J-00012345-6'),
      '000123456',
    );
    expect(normalizeDocument(DocumentType.passport, ' P-ab001 '), 'P-AB001');
    expect(validateDocument(DocumentType.passport, 'AB001'), isNull);
    expect(validateDocument(DocumentType.passport, '??'), isNotNull);
  });

  test('Móviles nacionales e internacionales se guardan con cero inicial', () {
    for (final input in [
      '0412 0000000',
      '0412-0000000',
      '+58 (412) 0000000',
      '0058 412 0000000',
      '584120000000',
    ]) {
      expect(normalizePhone(input), '04120000000');
      expect(validatePhone(input, account: ''), isNull);
    }
    for (final prefix in ['0412', '0414', '0416', '0422', '0424', '0426']) {
      expect(validatePhone('${prefix}0000000', account: ''), isNull);
    }
    expect(validatePhone('0212-0000000', account: ''), isNotNull);
    expect(validatePhone('0428-0000000', account: ''), isNotNull);
    expect(validatePhone('+1 4120000000', account: ''), isNotNull);
  });

  test('La cuenta requiere 20 dígitos y el prefijo del banco', () {
    const input = '0134-0000 00-0000000000';
    expect(normalizeAccount(input), '01340000000000000000');
    expect(validateAccount(input, bankCode: '0134'), isNull);
    expect(validateAccount(input, bankCode: '0102'), isNotNull);
    expect(validateAccount('01340000', bankCode: '0134'), isNotNull);
    expect(
      validateAccount('01340000000000000ABC', bankCode: '0134'),
      isNotNull,
    );
  });

  test('Al menos una modalidad y cada campo ingresado válido', () {
    const phone = '04120000000';
    const account = '01340000000000000000';
    for (final (p, a, valid) in [
      (phone, '', true),
      ('', account, true),
      (phone, account, true),
      (' ', '', false),
      ('x', account, false),
      (phone, '0134', false),
    ]) {
      expect(
        validatePhone(p, account: a) == null &&
            validateAccount(a, bankCode: '0134') == null,
        valid,
      );
    }
    expect(optionalBankText('  '), isNull);
    expect(
      optionalBankText('  Razón social & hijos  '),
      'Razón social & hijos',
    );
  });
}
