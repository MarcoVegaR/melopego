import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melopego/core/widgets/brand_logo.dart';
import 'package:melopego/features/cards/domain/venezuelan_bank.dart';
import 'package:melopego/features/payments/domain/payment_card.dart';

void main() {
  test('Todos los bancos del catálogo tienen logo local', () {
    for (final bank in VenezuelanBank.values) {
      final file = File(bank.logoAsset);
      expect(file.existsSync(), isTrue, reason: bank.displayName);
      expect(file.lengthSync(), greaterThan(0), reason: bank.displayName);
      expect(bank.logoAsset, 'assets/logos/banks/${bank.code}.png');
    }
  });

  test('Los medios de pago tienen logo local excepto Otro', () {
    expect(PaymentMethod.other.logoAsset, isNull);
    for (final method in PaymentMethod.values) {
      if (method == PaymentMethod.other) continue;
      final file = File(method.logoAsset!);
      expect(file.existsSync(), isTrue, reason: method.label);
      expect(file.lengthSync(), greaterThan(0), reason: method.label);
    }
  });

  testWidgets('BrandLogo usa el logo local o el icono de respaldo', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Row(
            children: [
              BrandLogo(
                assetPath: 'assets/logos/banks/0134.png',
                fallbackIcon: Icons.account_balance_outlined,
              ),
              BrandLogo(fallbackIcon: Icons.account_balance_wallet_outlined),
            ],
          ),
        ),
      ),
    );
    expect(find.byType(Image), findsOneWidget);
    expect(find.byIcon(Icons.account_balance_wallet_outlined), findsOneWidget);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
