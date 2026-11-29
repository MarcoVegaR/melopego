import 'package:flutter_test/flutter_test.dart';
import 'package:melopego/features/addresses/domain/address_card.dart';
import 'package:melopego/features/billing/domain/billing_card.dart';
import 'package:melopego/features/cards/domain/bank_card.dart';
import 'package:melopego/features/documents/domain/document_record.dart'
    as document;
import 'package:melopego/features/payments/domain/payment_card.dart';
import 'package:melopego/features/records/domain/record_search.dart';
import 'package:melopego/features/records/domain/saved_record.dart';
import 'package:melopego/features/texts/domain/text_card.dart';

void main() {
  const text = '  Primera línea ☀️\n\n  ¡Párrafo final! #turno-02  ';
  final records = SavedRecord.combine(
    [
      const BankCard(
        id: 1,
        bankCode: '0134',
        alias: 'Cuenta de mamá',
        holder: 'José Pérez',
        documentType: DocumentType.venezuelan,
        documentNumber: '00123456',
        phone: '+584120000000',
        accountNumber: '01340000000000012345',
        accountType: BankAccountType.checking,
        categoryId: 7,
        isFavorite: true,
      ),
      const BankCard(
        id: 2,
        bankCode: '0102',
        documentType: DocumentType.foreign,
        documentNumber: '000123',
      ),
    ],
    [
      const AddressCard(
        id: 1,
        address: 'Edificio Norte\nChacao',
        reference: 'Panadería',
        locationUrl: 'https://example.test/?x=1',
        contactName: 'Ana',
        contactPhone: '02120000001',
      ),
    ],
    [
      const BillingCard(
        id: 1,
        name: 'Empresa Comercial, C.A.',
        documentKind: BillingDocumentKind.rif,
        documentNumber: 'J-000123456',
        fiscalAddress: 'Calle Este',
        email: 'factura@example.test',
      ),
      const TextCard(id: 1, content: text),
      const PaymentCard(
        id: 1,
        method: PaymentMethod.binance,
        binanceUid: '00098765',
        email: 'pagos@example.test',
      ),
      const PaymentCard(
        id: 2,
        method: PaymentMethod.other,
        customName: 'Airtm',
        customDetails: 'Referencia: n.º 0004',
        email: 'inaplicable@example.test',
      ),
      const PaymentCard(
        id: 3,
        method: PaymentMethod.paypal,
        paymentUrl: 'https://paypal.me/demo',
        categoryId: 7,
      ),
    ],
    [
      const document.DocumentRecord(
        id: 1,
        type: document.DocumentType.receipt,
        alias: 'Recibo ficticio',
        recipient: 'Servicio de prueba',
        reference: 'REF-00042',
      ),
    ],
  );
  List<(RecordKind, int)> find(
    String query, [
    RecordFilters filters = noRecordFilters,
    Map<int, String> names = const {7: 'Trabajo'},
  ]) => findSavedRecords(
    records,
    query,
    filters,
    names,
  ).map((record) => record.identity).toList();

  test(
    'Normaliza vocales, mayúsculas y espacios sin quitar signos significativos',
    () {
      expect(
        normalizeRecordSearch('  JOSE\u0301 \n PÉREZ Ñ +@.☀️ '),
        'jose perez ñ +@.☀️',
      );
    },
  );

  test('Busca campos parciales y completos de todas las plantillas', () {
    final samples = <String, (RecordKind, int)>{
      for (final query in [
        'mama banesco',
        'BANESCO mamá',
        'josÉ   PÉREZ',
        'pago movil',
        'V00123456',
        'V-00.123.456',
        'banesco 00 123 456',
        '+58 (412) 000-0000',
        '4120000000',
        '0134 0000 0000 0001 2345',
        '2345 corriente',
        'banesco trabajo datos bancarios',
      ])
        query: (RecordKind.bank, 1),
      'panaderia chacao ana': (RecordKind.address, 1),
      '?x=1 0212-0000001': (RecordKind.address, 1),
      'facturacion comercial calle': (RecordKind.billing, 1),
      'J000123456': (RecordKind.billing, 1),
      'j 000123456 factura@': (RecordKind.billing, 1),
      'texto libre párrafo #turno-02 ☀️': (RecordKind.text, 1),
      'binance 00098 pagos@': (RecordKind.payment, 1),
      'airtm n.º 0004': (RecordKind.payment, 2),
      'trabajo paypal.me/demo': (RecordKind.payment, 3),
      'servicio prueba': (RecordKind.document, 1),
      'ref 00042': (RecordKind.document, 1),
    };
    for (final sample in samples.entries) {
      expect(find(sample.key), [sample.value], reason: sample.key);
    }
    for (final query in [
      'banesco trabajo oficina',
      'pagos@exampletest',
      '#turno02',
      'inaplicable',
      'paypalme/demo',
    ]) {
      expect(find(query), isEmpty, reason: query);
    }
    expect(
      (records
                  .whereType<SavedAdditional>()
                  .singleWhere((record) => record.kind == RecordKind.text)
                  .card
              as TextCard)
          .content,
      text,
    );
  });

  test(
    'Combina dimensiones sin alterar orden, identidad ni duplicar registros',
    () {
      final ordered = records.map((record) => record.identity).toList();
      expect(find('  '), ordered);
      expect(ordered.toSet().length, ordered.length);
      expect(ordered.take(3), [
        (RecordKind.bank, 2),
        (RecordKind.bank, 1),
        (RecordKind.address, 1),
      ]);
      for (final kind in RecordKind.values) {
        expect(
          find('', (kind: kind, category: null, favoritesOnly: false)),
          ordered.where((record) => record.$1 == kind).toList(),
        );
      }
      expect(find('', (kind: null, category: (id: 7), favoritesOnly: false)), [
        (RecordKind.bank, 1),
        (RecordKind.payment, 3),
      ]);
      expect(
        find('', (kind: null, category: (id: null), favoritesOnly: false)),
        ordered
            .where(
              (record) =>
                  record != (RecordKind.bank, 1) &&
                  record != (RecordKind.payment, 3),
            )
            .toList(),
      );
      expect(find('', (kind: null, category: null, favoritesOnly: true)), [
        (RecordKind.bank, 1),
      ]);
      const combined = (
        kind: RecordKind.bank,
        category: (id: 7),
        favoritesOnly: true,
      );
      expect(find('mama trabajo', combined), [(RecordKind.bank, 1)]);
      expect(find('mama trabajo', combined, {7: 'Oficina'}), isEmpty);
      expect(find('mama oficina', combined, {7: 'Oficina'}), [
        (RecordKind.bank, 1),
      ]);
    },
  );

  test('Conserva la fecha de creación antes del desempate por tipo e ID', () {
    final date = DateTime.utc(2026);
    final records = SavedRecord.combine(
      [
        BankCard(
          id: 1,
          bankCode: '0134',
          documentType: DocumentType.venezuelan,
          documentNumber: '00123456',
          createdAt: date,
        ),
      ],
      [
        AddressCard(
          id: 1,
          address: 'Av. de prueba',
          createdAt: date.add(const Duration(days: 1)),
        ),
      ],
    );
    expect(
      findSavedRecords(
        records,
        'a',
        noRecordFilters,
        {},
      ).map((record) => record.identity),
      [(RecordKind.address, 1), (RecordKind.bank, 1)],
    );
  });
}
