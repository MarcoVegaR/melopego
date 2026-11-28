import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melopego/app/app.dart';
import 'package:melopego/features/cards/data/bank_cards_store.dart';
import 'package:melopego/features/cards/domain/bank_card.dart';

class _MemoryBankCards extends BankCardsStore {
  final _items = <BankCard>[];
  int _nextId = 1;

  @override
  Future<List<BankCard>> get cards async => List.of(_items);

  @override
  Future<int> save(BankCard card) async {
    final id = card.id ?? _nextId++;
    _items.removeWhere((item) => item.id == id);
    _items.add(
      BankCard(
        id: id,
        bankCode: card.bankCode,
        documentType: card.documentType,
        documentNumber: card.documentNumber,
        phone: card.phone,
        accountNumber: card.accountNumber,
        accountType: card.accountType,
        holder: card.holder,
        alias: card.alias,
      ),
    );
    notifyListeners();
    return id;
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}

Future<_MemoryBankCards> _pumpApp(WidgetTester tester) async {
  final store = _MemoryBankCards();
  addTearDown(store.dispose);
  await tester.pumpWidget(MeloPegoApp(bankCards: store));
  await tester.pumpAndSettle();
  return store;
}

Finder _field(String label) => find.byWidgetPredicate(
  (widget) => widget is TextField && widget.decoration?.labelText == label,
);

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = _field(label);
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _openForm(WidgetTester tester) async {
  await _tap(tester, find.text('Crear primer registro'));
  await _tap(tester, find.text('Datos bancarios'));
}

Future<void> _fillRequired(WidgetTester tester) async {
  await _tap(tester, find.text('Selecciona un banco'));
  await _enter(tester, 'Buscar banco', '0134');
  await _tap(tester, find.text('Banesco'));
  await _tap(tester, find.text('Tipo de documento'));
  await _tap(tester, find.text('V · Cédula venezolana').last);
  await _enter(tester, 'Número de documento', 'V-00123456');
}

void main() {
  testWidgets('Inicio muestra la identidad y los cuatro destinos', (
    tester,
  ) async {
    await _pumpApp(tester);

    expect(find.text('MeloPego'), findsOneWidget);
    final logo = tester.widget<Image>(
      find.descendant(of: find.byType(AppBar), matching: find.byType(Image)),
    );
    expect(logo.image, const AssetImage('assets/branding/melopego.png'));
    expect(find.text('Tus datos, siempre a mano'), findsOneWidget);
    expect(
      find.text('Guarda tu información frecuente y compártela en segundos.'),
      findsOneWidget,
    );
    expect(find.text('Crear primer registro'), findsOneWidget);
    final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
    expect(
      bar.destinations.map((widget) => (widget as NavigationDestination).label),
      ['Inicio', 'Tarjetas', 'Comprobantes', 'Ajustes'],
    );
    expect(bar.selectedIndex, 0);
  });

  testWidgets('Cambia de destino y Atrás vuelve al inicio', (tester) async {
    await _pumpApp(tester);

    final bar = find.byType(NavigationBar);
    for (final (index, label, text) in [
      (1, 'Tarjetas', 'Aún no hay tarjetas'),
      (2, 'Comprobantes', 'Aún no hay comprobantes'),
      (3, 'Ajustes', 'MeloPego'),
    ]) {
      await tester.tap(find.descendant(of: bar, matching: find.text(label)));
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(tester.widget<NavigationBar>(bar).selectedIndex, index);
    }

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsOneWidget);
    expect(tester.widget<NavigationBar>(bar).selectedIndex, 0);
  });

  testWidgets('Una ruta desconocida ofrece volver al inicio', (tester) async {
    await _pumpApp(tester);

    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/desconocida');
    await tester.pumpAndSettle();
    expect(find.text('Página no encontrada'), findsOneWidget);

    await tester.tap(find.text('Volver al inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsOneWidget);
  });

  testWidgets(
    'El selector habilita únicamente Datos bancarios y permite volver',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(420, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await _pumpApp(tester);

      await tester.tap(find.text('Crear primer registro'));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo registro'), findsOneWidget);
      expect(find.text('¿Qué deseas guardar?'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(find.textContaining('Próximamente'), findsNWidgets(5));
      expect(find.textContaining('Disponible'), findsOneWidget);
      expect(find.text('Datos bancarios'), findsOneWidget);
      expect(find.text('Pago Móvil'), findsNothing);
      expect(find.text('Cuenta bancaria'), findsNothing);
      expect(
        find.textContaining('Transferencias bancarias y Pago Móvil.'),
        findsOneWidget,
      );
      expect(
        tester.widgetList<ListTile>(find.byType(ListTile)).map((tile) {
          final label = (tile.title! as Text).data;
          expect(tile.enabled, label == 'Datos bancarios');
          return label;
        }),
        [
          'Datos bancarios',
          'Otros medios de pago',
          'Dirección',
          'Datos de facturación',
          'Texto libre',
          'Comprobante',
        ],
      );

      await tester.tap(find.text('Datos bancarios'));
      await tester.pumpAndSettle();
      expect(find.text('Datos generales'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Nuevo registro'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.text('Crear primer registro'), findsOneWidget);

      await tester.tap(find.text('Crear primer registro'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Crear primer registro'), findsOneWidget);
      expect(
        tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
        0,
      );
    },
  );

  testWidgets('Inicio y el selector se desplazan con texto ampliado', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpApp(tester);

    final create = find.text('Crear primer registro');
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Comprobante'), 180);
    expect(find.text('Comprobante').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Busca bancos por alias y conserva el seleccionado', (
    tester,
  ) async {
    await _pumpApp(tester);
    await _openForm(tester);
    await _tap(tester, find.text('Selecciona un banco'));
    await _enter(tester, 'Buscar banco', 'ninguno-999');
    expect(find.text('No encontramos bancos.'), findsOneWidget);
    await _enter(tester, 'Buscar banco', 'bdv');
    expect(find.text('0102'), findsOneWidget);
    await _tap(tester, find.text('Banco de Venezuela'));
    expect(find.text('Banco de Venezuela · 0102'), findsOneWidget);
    await _tap(tester, find.text('Banco de Venezuela · 0102'));
    await _enter(tester, 'Buscar banco', '0102');
    final tile = tester.widget<ListTile>(
      find.widgetWithText(ListTile, 'Banco de Venezuela'),
    );
    expect(tile.selected, isTrue);
    await _tap(tester, find.byTooltip('Cerrar selector de bancos'));
    expect(find.text('Banco de Venezuela · 0102'), findsOneWidget);
  });

  testWidgets('Rechaza campos omitidos y una cuenta de otro banco', (
    tester,
  ) async {
    final store = await _pumpApp(tester);
    await _openForm(tester);
    expect(find.text('Selecciona un banco.'), findsNothing);
    await _tap(tester, find.text('Guardar tarjeta'));
    expect(find.text('Selecciona un banco.'), findsOneWidget);
    expect(find.text('Selecciona un tipo de documento.'), findsOneWidget);
    expect(find.text('Introduce el número de documento.'), findsOneWidget);
    await _fillRequired(tester);
    await _tap(tester, find.text('Guardar tarjeta'));
    expect(
      find.text('Introduce un número de teléfono o un número de cuenta.'),
      findsOneWidget,
    );
    await _enter(tester, 'Número de cuenta', '01020000000000000000');
    await _enter(tester, 'Teléfono de Pago Móvil', '04120000000');
    await _tap(tester, find.text('Guardar tarjeta'));
    expect(
      find.text('El número de cuenta no corresponde al banco seleccionado.'),
      findsOneWidget,
    );
    expect(await store.cards, isEmpty);
  });

  for (final (phone, account, methods) in [
    ('+58 412-0000000', '', 'Pago Móvil'),
    ('', '0134-0000-00-0000000000', 'Transferencia'),
    (
      '+58 412-0000000',
      '0134-0000-00-0000000000',
      'Pago Móvil y transferencia',
    ),
  ]) {
    testWidgets('Permite guardar $methods', (tester) async {
      final store = await _pumpApp(tester);
      await _openForm(tester);
      await _fillRequired(tester);
      if (phone.isNotEmpty) {
        await _enter(tester, 'Teléfono de Pago Móvil', phone);
      }
      if (account.isNotEmpty) await _enter(tester, 'Número de cuenta', account);
      await _tap(tester, find.text('Guardar tarjeta'));
      expect(find.text('Detalle de tarjeta'), findsOneWidget);
      expect(find.text(methods), findsOneWidget);
      final card = (await store.cards).single;
      expect(card.phone, phone.isEmpty ? null : '04120000000');
      expect(
        card.accountNumber,
        account.isEmpty ? null : '01340000000000000000',
      );
      expect(card.documentNumber, '00123456');
      expect(card.title, 'Banesco');
    });
  }

  testWidgets('Edición precargada, descarte y eliminación confirmada', (
    tester,
  ) async {
    final store = await _pumpApp(tester);
    final id = await store.save(
      const BankCard(
        bankCode: '0134',
        documentType: DocumentType.venezuelan,
        documentNumber: '00123456',
        phone: '04120000000',
        accountNumber: '01340000000000000000',
        accountType: BankAccountType.savings,
        holder: 'Persona de prueba',
      ),
    );
    await tester.pumpAndSettle();
    await _tap(tester, find.text('Ver tarjetas'));
    await _tap(tester, find.text('Banesco · Persona de prueba'));
    await _tap(tester, find.byTooltip('Editar tarjeta'));
    expect(
      tester.widget<TextField>(_field('Número de documento')).controller!.text,
      '00123456',
    );
    expect(find.text('Ahorro'), findsOneWidget);
    await _enter(tester, 'Alias de la tarjeta (opcional)', 'No guardar');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('¿Descartar los cambios?'), findsOneWidget);
    await _tap(tester, find.text('Seguir editando'));
    await _enter(
      tester,
      'Alias de la tarjeta (opcional)',
      'Mi tarjeta de prueba',
    );
    await _enter(tester, 'Número de cuenta', '');
    expect(find.text('Tipo de cuenta (opcional)'), findsNothing);
    await _tap(tester, find.text('Guardar tarjeta'));
    expect(find.text('Mi tarjeta de prueba'), findsOneWidget);
    expect((await store.cards).single.id, id);
    expect((await store.cards).single.accountType, isNull);
    await _tap(tester, find.text('Eliminar tarjeta'));
    expect(find.text('¿Eliminar esta tarjeta?'), findsOneWidget);
    await _tap(tester, find.text('Cancelar'));
    expect(find.text('Mi tarjeta de prueba'), findsOneWidget);
    await _tap(tester, find.text('Eliminar tarjeta'));
    await _tap(tester, find.text('Eliminar'));
    expect(find.text('Aún no hay tarjetas'), findsOneWidget);
    await _tap(tester, find.text('Inicio'));
    expect(find.text('Crear primer registro'), findsOneWidget);
  });
}
