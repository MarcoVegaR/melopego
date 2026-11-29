import 'package:flutter_test/flutter_test.dart';
import 'package:melopego/core/validation/contact_validation.dart';
import 'package:melopego/features/addresses/domain/address_card.dart';
import 'package:melopego/features/billing/domain/billing_card.dart';
import 'package:melopego/features/cards/domain/bank_card.dart';
import 'package:melopego/features/payments/domain/payment_card.dart';
import 'package:melopego/features/records/domain/saved_record.dart';
import 'package:melopego/features/texts/domain/text_card.dart';

void main() {
  test('Facturación distingue cédula y RIF con el mismo prefijo', () {
    const identity = BillingDocumentKind.identity;
    const rif = BillingDocumentKind.rif;
    expect(identity.validate(''), isNotNull);
    expect(identity.validate('v-00.123'), isNull);
    expect(identity.normalize('v-00.123'), 'V-00123');
    expect(identity.validate('J00123'), isNotNull);
    expect(rif.validate('V00123'), isNull);
    expect(rif.validate('00123'), isNotNull);
    expect(rif.normalize('v 00123'), 'V-00123');
    expect(BillingDocumentKind.passport.normalize('  aB-001  '), 'aB-001');
    expect(BillingDocumentKind.other.validate('Ñ-0001/QA'), isNull);
    expect(BillingDocumentKind.other.validate('---'), isNotNull);
    const card = BillingCard(
      name: 'Empresa Ficticia, C.A.',
      documentKind: rif,
      documentNumber: 'V-00123',
      fiscalAddress: 'Av. Ficticia\nPiso 2',
    );
    expect(card.fields[1], (label: 'RIF', value: 'V-00123'));
    expect(card.title, 'Empresa Ficticia, C.A.');
    expect(
      card.formattedText,
      'Nombre o razón social: Empresa Ficticia, C.A.\n'
      'RIF: V-00123\nDirección fiscal: Av. Ficticia\nPiso 2',
    );
    const passport = BillingCard(
      alias: 'Interno',
      name: 'Persona ficticia',
      documentKind: BillingDocumentKind.passport,
      documentNumber: 'A-001',
    );
    expect(passport.title, 'Interno');
    expect(
      passport.formattedText,
      'Nombre o razón social: Persona ficticia\nPasaporte: A-001',
    );
  });

  test(
    'Teléfono y correo opcionales preservan prefijos, ceros y mayúsculas',
    () {
      expect(validateContactPhone('   '), isNull);
      expect(validateContactPhone('0212 (000)-0000'), isNull);
      expect(normalizedOptionalPhone('0212 (000)-0000'), '02120000000');
      expect(normalizedOptionalPhone('+58 (212) 000-0000'), '+582120000000');
      expect(validateContactPhone('0212 ext. 1'), isNotNull);
      expect(validateEmail('  Usuario@Example.com '), isNull);
      expect(optionalText('  Usuario@Example.com '), 'Usuario@Example.com');
      expect(validateEmail('usuario @example.com'), isNotNull);
      expect(validateEmail('usuario@example..com'), isNotNull);
    },
  );

  test('Texto libre conserva formato, símbolos y título por grafemas', () {
    const content = '  \r\n  Horario 🧑🏽‍💻  \n\n  Lunes a viernes.\t  ';
    const card = TextCard(content: content);
    expect(validateTextContent(' \n\t '), isNotNull);
    expect(validateTextContent(content), isNull);
    expect(card.title, 'Horario 🧑🏽‍💻');
    expect(card.formattedText, content);
    expect(card.fields, isEmpty);
    expect(
      TextCard(content: '${'x' * 47}🧑🏽‍💻z').title,
      '${'x' * 47}🧑🏽‍💻…',
    );
  });

  test(
    'Zelle acepta correo, móvil de diez dígitos o +1, sin otros prefijos',
    () {
      expect(normalizeZellePhone('(202) 555-0100'), '+12025550100');
      expect(normalizeZellePhone('+1 202 555 0100'), '+12025550100');
      expect(validateZellePhone('+1 202 555 0100'), isNull);
      expect(validateZellePhone('+58 412 0000000'), isNotNull);
      expect(validateZellePhone('12025550100'), isNotNull);
      expect(
        const PaymentCard(method: PaymentMethod.zelle).identifierError,
        isNotNull,
      );
      const card = PaymentCard(
        alias: 'Interno',
        method: PaymentMethod.zelle,
        holder: 'Persona ficticia',
        email: 'pagos@example.com',
        phone: '+12025550100',
        binanceUid: '000001',
      );
      expect(card.identifierError, isNull);
      expect(card.binanceUid, isNull);
      expect(
        card.formattedText,
        'Medio de pago: Zelle\nTitular: Persona ficticia\n'
        'Correo: pagos@example.com\nTeléfono: +12025550100',
      );
    },
  );

  test(
    'Binance conserva el UID textual y valida identificadores alternativos',
    () {
      expect(validateBinanceUid(' 000001 '), isNull);
      expect(validateBinanceUid('ID-001'), isNotNull);
      const card = PaymentCard(
        method: PaymentMethod.binance,
        binanceUid: '000001',
      );
      expect(
        card.formattedText,
        'Medio de pago: Binance Pay\nBinance ID: 000001',
      );
      expect(card.title, 'Binance Pay · ••••0001');
      expect(
        const PaymentCard(
          method: PaymentMethod.binance,
          email: 'demo@example.com',
        ).identifierError,
        isNull,
      );
      expect(
        const PaymentCard(
          method: PaymentMethod.binance,
          phone: '02120000000',
        ).identifierError,
        isNull,
      );
      expect(
        const PaymentCard(method: PaymentMethod.binance).identifierError,
        isNotNull,
      );
    },
  );

  test('PayPal.Me acepta solo HTTPS y el host exacto, conservando el URL', () {
    const link = 'https://paypal.me/ejemploQA/25?ref=a%2Bb';
    expect(isPayPalMeLink(link), isTrue);
    for (final invalid in [
      'http://paypal.me/ejemplo',
      'https://paypal.me',
      'https://paypal.me/',
      'https://paypal.me.ejemplo.test/usuario',
      'https://evilpaypal.me/usuario',
      'https://paypal.me@ejemplo.test/usuario',
      'https://ejemplo.test@paypal.me/usuario',
      'https://paypal.me:444/usuario',
      'https://paypal.me/usuario?q=%ZZ',
    ]) {
      expect(isPayPalMeLink(invalid), isFalse, reason: invalid);
    }
    const card = PaymentCard(method: PaymentMethod.paypal, paymentUrl: link);
    expect(card.identifierError, isNull);
    expect(card.formattedText, 'Medio de pago: PayPal\nEnlace: $link');
    expect(
      const PaymentCard(
        method: PaymentMethod.paypal,
        phone: '+584120000000',
      ).identifierError,
      isNull,
    );
    expect(
      const PaymentCard(method: PaymentMethod.paypal).identifierError,
      isNotNull,
    );
  });

  test(
    'Otro preserva múltiples líneas y descarta campos de medios específicos',
    () {
      const card = PaymentCard(
        method: PaymentMethod.other,
        customName: 'Plataforma ficticia',
        holder: 'Persona ficticia',
        customDetails: 'Usuario: demo\n Correo: pagos@example.com',
        email: 'no-compartir@example.com',
        phone: '+584120000000',
        paymentUrl: 'https://paypal.me/ejemploQA',
      );
      expect(card.email, isNull);
      expect(card.phone, isNull);
      expect(card.paymentUrl, isNull);
      expect(card.title, 'Plataforma ficticia · Persona ficticia');
      expect(
        card.formattedText,
        'Medio de pago: Plataforma ficticia\n'
        'Titular: Persona ficticia\nDatos de pago:\n'
        'Usuario: demo\n Correo: pagos@example.com',
      );
    },
  );

  test('Cinco tipos comparten el ID sin colisión ni desempate ambiguo', () {
    final date = DateTime(2026, 11, 24);
    final records = SavedRecord.combine(
      [
        BankCard(
          id: 1,
          bankCode: '0134',
          documentType: DocumentType.venezuelan,
          documentNumber: '00123456',
          phone: '04120000000',
          createdAt: date,
        ),
      ],
      [AddressCard(id: 1, address: 'Calle ficticia', createdAt: date)],
      [
        PaymentCard(
          id: 1,
          method: PaymentMethod.zelle,
          email: 'qa@example.com',
          createdAt: date,
        ),
        TextCard(id: 1, content: 'Texto ficticio', createdAt: date),
        TextCard(
          id: 2,
          content: 'Más reciente',
          createdAt: date.add(const Duration(seconds: 1)),
        ),
        BillingCard(
          id: 1,
          name: 'QA',
          documentKind: BillingDocumentKind.rif,
          documentNumber: 'J-000000001',
          createdAt: date,
        ),
      ],
    );
    expect(records.map((r) => r.path), [
      '/texts/2',
      '/cards/1',
      '/addresses/1',
      '/billing/1',
      '/texts/1',
      '/payments/1',
    ]);
    expect(records.map((r) => r.identity).toSet().length, 6);
  });
}
