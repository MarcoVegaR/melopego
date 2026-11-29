import 'package:flutter_test/flutter_test.dart';
import 'package:melopego/features/cards/domain/bank_card.dart';
import 'package:melopego/features/cards/domain/bank_card_text.dart';

void main() {
  const mobile = BankCard(
    bankCode: '0134',
    documentType: DocumentType.venezuelan,
    documentNumber: '00123456',
    phone: '04120000000',
    holder: ' ',
    alias: 'Alias interno',
  );
  const transfer = BankCard(
    bankCode: '0134',
    documentType: DocumentType.passport,
    documentNumber: 'AB-00123',
    accountNumber: '01340000000000000000',
    accountType: BankAccountType.savings,
  );
  const both = BankCard(
    id: 99,
    bankCode: '0134',
    documentType: DocumentType.venezuelan,
    documentNumber: '00123456',
    phone: '04120000000',
    accountNumber: '01340000000000000000',
    accountType: BankAccountType.checking,
    holder: 'Persona de prueba',
    alias: 'Alias interno',
  );

  test('Pago Móvil omite campos ausentes, espacios y alias', () {
    expect(
      formatBankCardText(mobile),
      'Banco: Banesco (0134)\nCédula: V-00123456\n'
      'Teléfono: 04120000000',
    );
    expect(bankCardFields(mobile).map((field) => field.copy), [
      'Banesco',
      '0134',
      '00123456',
      '04120000000',
    ]);
    expect(bankCardFields(mobile).map((field) => field.label), [
      'Banco',
      'Código bancario',
      'Cédula',
      'Teléfono',
    ]);
  });

  test('Transferencia conserva ceros y pasaporte alfanumérico', () {
    expect(
      formatBankCardText(transfer),
      'Banco: Banesco (0134)\nPasaporte: P-AB-00123\n'
      'Cuenta: 01340000000000000000\nTipo de cuenta: Ahorro',
    );
    final fields = bankCardFields(transfer);
    expect(
      fields.singleWhere((field) => field.label == 'Pasaporte').copy,
      'AB-00123',
    );
    final account = fields.singleWhere((field) => field.label == 'Cuenta');
    expect(account.display, '0134 0000 0000 0000 0000');
    expect(account.copy, '01340000000000000000');
  });

  test(
    'Con ambas modalidades el texto completo prioriza los datos de pago',
    () {
      expect(
        formatBankCardText(both),
        'Banco: Banesco (0134)\nCédula: V-00123456\nTeléfono: 04120000000\n'
        'Cuenta: 01340000000000000000\nTitular: Persona de prueba\n'
        'Tipo de cuenta: Corriente',
      );
    },
  );

  test('RIF y pasaporte usan etiquetas y prefijos de documento correctos', () {
    const rif = BankCard(
      bankCode: '0134',
      documentType: DocumentType.company,
      documentNumber: '001234567',
      phone: '04120000000',
    );
    const governmentRif = BankCard(
      bankCode: '0134',
      documentType: DocumentType.government,
      documentNumber: '001234567',
      phone: '04120000000',
    );
    expect(
      formatBankCardText(rif),
      'Banco: Banesco (0134)\nRIF: J-001234567\nTeléfono: 04120000000',
    );
    expect(
      formatBankCardText(governmentRif),
      'Banco: Banesco (0134)\nRIF: G-001234567\nTeléfono: 04120000000',
    );
    expect(
      bankCardFields(rif).singleWhere((field) => field.label == 'RIF').copy,
      '001234567',
    );
  });
}
