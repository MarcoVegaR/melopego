import 'package:flutter_test/flutter_test.dart';
import 'package:melopego/features/addresses/domain/address_card.dart';
import 'package:melopego/features/addresses/domain/address_validation.dart';
import 'package:melopego/features/cards/domain/bank_card.dart';
import 'package:melopego/features/records/domain/saved_record.dart';

void main() {
  test(
    'Dirección, enlace o ambos; un enlace proporcionado siempre se valida',
    () {
      const link = 'https://maps.example.test/a%20b?q=1%2C2#ubicacion';
      expect(validateAddressLocation('Calle de prueba', ''), isNull);
      expect(validateAddressLocation('', ' $link '), isNull);
      expect(validateAddressLocation('Calle de prueba', link), isNull);
      expect(validateAddressLocation(' ', '\n'), isNotNull);
      for (final bad in [
        'https:///sin-host',
        'maps.example.test',
        'javascript:alert(1)',
        'https://-invalid.test',
        'https://bad..test',
        'https://example.test/a b',
        'https://example.test/%zz',
        'https://example.test:65536',
        'http://999.0.0.1',
      ]) {
        expect(
          validateAddressLocation('Calle de prueba', bad),
          isNotNull,
          reason: bad,
        );
      }
      expect(isWebLocation('http://[::1]:8080/map'), isTrue);
      expect(optionalAddressText(' $link '), link);
    },
  );

  test('Teléfonos fijos, móviles e internacionales conservan prefijos', () {
    expect(normalizeContactPhone(' 0212 (000)-0000 '), '02120000000');
    expect(normalizeContactPhone('+58 (412) 000-0000'), '+584120000000');
    expect(normalizeContactPhone('00 44-000'), '0044000');
    expect(validateContactPhone(''), isNull);
    expect(validateContactPhone('+44 (0)20 0000'), isNull);
    expect(validateContactPhone('020-ABC'), isNotNull);
    expect(validateContactPhone('(+)'), isNotNull);
  });

  test('Título y texto completo conservan datos y omiten alias y vacíos', () {
    const card = AddressCard(
      id: 3,
      alias: 'Mi casa',
      address: 'Calle de prueba\nSegundo piso',
      reference: '   ',
      locationUrl: 'https://maps.example.test/?q=1%2C2',
      contactName: 'Persona ficticia',
      contactPhone: '02120000000',
    );
    expect(card.title, 'Mi casa');
    expect(
      const AddressCard(address: 'Línea uno\nLínea dos').title,
      'Línea uno',
    );
    expect(
      const AddressCard(locationUrl: 'https://example.test').title,
      'Ubicación guardada',
    );
    expect(
      card.formattedText,
      'Dirección: Calle de prueba\nSegundo piso\n'
      'Ubicación: https://maps.example.test/?q=1%2C2\n'
      'Contacto: Persona ficticia\nTeléfono: 02120000000',
    );
  });

  test('El orden mixto desempata por tipo e ID sin colisiones', () {
    final older = DateTime.utc(2026);
    final newer = older.add(const Duration(days: 1));
    BankCard bank(int id) => BankCard(
      id: id,
      bankCode: '0134',
      documentType: DocumentType.venezuelan,
      documentNumber: '00123456',
      createdAt: older,
    );
    final records = SavedRecord.combine(
      [bank(1), bank(2)],
      [
        AddressCard(id: 1, createdAt: older),
        AddressCard(id: 2, createdAt: newer),
      ],
    );
    expect(records.map((record) => record.path), [
      '/addresses/2',
      '/cards/2',
      '/cards/1',
      '/addresses/1',
    ]);
    expect(records.map((record) => record.identity).toSet(), hasLength(4));
  });
}
