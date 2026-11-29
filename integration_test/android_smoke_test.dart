import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melopego/app/app.dart';
import 'package:melopego/core/database/app_database.dart';
import 'package:melopego/features/addresses/data/address_cards_store.dart';
import 'package:melopego/features/cards/data/bank_cards_store.dart';
import 'package:sqflite/sqflite.dart';

Future<void> _pumpApp(
  WidgetTester tester,
  String path,
  BankCardsStore banks,
) async {
  final addresses = AddressCardsStore(
    openDatabase: () => openAppDatabase(path: path),
  );
  addTearDown(addresses.dispose);
  await tester.pumpWidget(
    MeloPegoApp(bankCards: banks, addressCards: addresses),
  );
}

String _testDatabase() {
  final path = 'smoke_${DateTime.now().microsecondsSinceEpoch}.db';
  addTearDown(() async {
    if (await databaseExists(path)) {
      final db = await openAppDatabase(path: path);
      await db.close();
    }
    await deleteDatabase(path);
    expect(await databaseExists(path), isFalse);
  });
  return path;
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _waitForText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  final clock = tester.binding.clock;
  final deadline = clock.fromNowBy(const Duration(seconds: 10));
  while (finder.evaluate().isEmpty && clock.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, findsOneWidget);
  await tester.pumpAndSettle();
}

Future<void> _enter(WidgetTester tester, String label, String value) async {
  final field = find.byWidgetPredicate(
    (widget) => widget is TextField && widget.decoration?.labelText == label,
  );
  await tester.ensureVisible(field);
  await tester.enterText(field, value);
  await tester.pumpAndSettle();
}

Future<void> _createCard(
  WidgetTester tester, {
  required String action,
  required String alias,
  required String document,
}) async {
  await _tap(tester, find.text(action));
  await _tap(tester, find.text('Datos bancarios'));
  await _tap(tester, find.text('Selecciona un banco'));
  await _enter(tester, 'Buscar banco', '0134');
  await _tap(tester, find.text('Banesco'));
  await _tap(tester, find.text('Tipo de documento'));
  await _tap(tester, find.text('V · Cédula venezolana').last);
  await _enter(tester, 'Número de documento', document);
  await _enter(tester, 'Teléfono de Pago Móvil', '04120000000');
  await _enter(tester, 'Alias de la tarjeta (opcional)', alias);
  await _tap(tester, find.text('Guardar tarjeta'));
  await _waitForText(tester, alias);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MeloPego inicia y navega en Android', (tester) async {
    final path = _testDatabase();
    final store = BankCardsStore(
      openDatabase: () => openAppDatabase(path: path),
    );
    addTearDown(store.dispose);
    await _pumpApp(tester, path, store);
    await tester.pumpAndSettle();

    expect(find.text('MeloPego'), findsOneWidget);
    expect(find.text('Tus datos, siempre a mano'), findsOneWidget);
    await _tap(tester, find.text('Crear primer registro'));
    expect(find.text('Nuevo registro'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    for (final label in [
      'Datos bancarios',
      'Otros medios de pago',
      'Dirección',
      'Datos de facturación',
      'Texto libre',
      'Comprobante',
    ]) {
      final option = find.text(label);
      await tester.scrollUntilVisible(option, 160);
      expect(option.hitTestable(), findsOneWidget);
    }
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsOneWidget);
    final bar = find.byType(NavigationBar);
    for (final (index, label, text) in [
      (1, 'Tarjetas', 'Aún no hay tarjetas'),
      (2, 'Comprobantes', 'Aún no hay comprobantes'),
      (3, 'Ajustes', 'MeloPego'),
      (0, 'Inicio', 'Tus datos, siempre a mano'),
    ]) {
      await tester.tap(find.descendant(of: bar, matching: find.text(label)));
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(tester.widget<NavigationBar>(bar).selectedIndex, index);
    }
  });

  testWidgets('SQLite conserva datos al cerrar y reabrir en Android', (
    tester,
  ) async {
    final path = _testDatabase();

    final db = await openDatabase(path, version: 1);
    try {
      expect(await db.getVersion(), 1);
      await db.execute('CREATE TABLE probe (value TEXT NOT NULL)');
      await db.insert('probe', {'value': 'dato ficticio'});
    } finally {
      await db.close();
    }

    final reopened = await openAppDatabase(path: path);
    try {
      expect(await reopened.getVersion(), 3);
      expect(await reopened.query('bank_cards'), isEmpty);
      expect(await reopened.query('address_cards'), isEmpty);
      expect(await reopened.query('probe'), [
        {'value': 'dato ficticio'},
      ]);
    } finally {
      await reopened.close();
    }
  });

  testWidgets('Datos bancarios: crea, reabre SQLite, edita y elimina', (
    tester,
  ) async {
    final path = _testDatabase();
    final first = BankCardsStore(
      openDatabase: () => openAppDatabase(path: path),
    );
    addTearDown(first.dispose);
    await _pumpApp(tester, path, first);
    await tester.pumpAndSettle();

    await _tap(tester, find.text('Crear primer registro'));
    await _tap(tester, find.text('Datos bancarios'));
    await _tap(tester, find.text('Selecciona un banco'));
    await _enter(tester, 'Buscar banco', '0134');
    await _tap(tester, find.text('Banesco'));
    await _tap(tester, find.text('Tipo de documento'));
    await _tap(tester, find.text('V · Cédula venezolana').last);
    await _enter(tester, 'Número de documento', 'V-00123456');
    await _enter(tester, 'Teléfono de Pago Móvil', '+58 412-0000000');
    await _enter(tester, 'Número de cuenta', '0134-0000-00-0000000000');
    await _enter(tester, 'Alias de la tarjeta (opcional)', 'Tarjeta de prueba');
    await _tap(tester, find.text('Guardar tarjeta'));
    await _waitForText(tester, 'Datos bancarios');
    expect(find.text('Pago Móvil y transferencia'), findsOneWidget);
    expect(find.text('0412-0000000'), findsOneWidget);
    await _tap(tester, find.byTooltip('Copiar teléfono'));
    expect(
      (await Clipboard.getData(Clipboard.kTextPlain))?.text,
      '04120000000',
    );
    await _tap(tester, find.text('Copiar todo'));
    expect(
      (await Clipboard.getData(Clipboard.kTextPlain))?.text,
      'Banco: Banesco (0134)\nCédula: V-00123456\n'
      'Teléfono: 04120000000\nCuenta: 01340000000000000000',
    );
    final original = (await first.cards).single;

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await (await openAppDatabase(path: path)).close();
    final reopened = BankCardsStore(
      openDatabase: () => openAppDatabase(path: path),
    );
    addTearDown(reopened.dispose);
    await _pumpApp(tester, path, reopened);
    await tester.pumpAndSettle();

    expect(find.text('Mis registros'), findsOneWidget);
    await _tap(tester, find.text('Tarjetas'));
    await _tap(tester, find.text('Tarjeta de prueba'));
    expect(find.text('V-00.123.456'), findsOneWidget);
    expect(find.text('0134 0000 0000 0000 0000'), findsOneWidget);
    await _tap(tester, find.byTooltip('Acciones de tarjeta'));
    await _tap(tester, find.text('Editar tarjeta'));
    expect(find.text('Tarjeta de prueba'), findsOneWidget);
    await _enter(tester, 'Alias de la tarjeta (opcional)', 'Tarjeta editada');
    await _tap(tester, find.text('Guardar tarjeta'));
    await _waitForText(tester, 'Tarjeta editada');
    final edited = (await reopened.cards).single;
    expect(edited.id, original.id);
    expect(edited.createdAt, original.createdAt);
    expect(edited.updatedAt!.isAfter(original.updatedAt!), isTrue);

    await _tap(tester, find.byTooltip('Acciones de tarjeta'));
    await _tap(tester, find.text('Eliminar tarjeta'));
    await _tap(tester, find.text('Eliminar'));
    await _waitForText(tester, 'Aún no hay tarjetas');
    await _tap(tester, find.text('Inicio'));
    expect(find.text('Crear primer registro'), findsOneWidget);
    expect(await reopened.cards, isEmpty);
  });

  testWidgets('Inicio: crea, ordena, copia, edita y elimina dos registros', (
    tester,
  ) async {
    final path = _testDatabase();
    final store = BankCardsStore(
      openDatabase: () => openAppDatabase(path: path),
    );
    addTearDown(store.dispose);
    await _pumpApp(tester, path, store);
    await _waitForText(tester, 'Crear primer registro');

    const first = 'Registro ficticio uno';
    const second = 'Registro ficticio dos';
    await _createCard(
      tester,
      action: 'Crear primer registro',
      alias: first,
      document: '00123456',
    );
    await _tap(tester, find.byType(BackButton));
    await _waitForText(tester, first);
    await _createCard(
      tester,
      action: 'Nuevo registro',
      alias: second,
      document: '00123457',
    );
    await _tap(tester, find.byType(BackButton));
    await _waitForText(tester, second);

    void expectNewestFirst(String oldest) {
      expect(
        tester.getTopLeft(find.text(second)).dy,
        lessThan(tester.getTopLeft(find.text(oldest)).dy),
      );
    }

    expectNewestFirst(first);
    final cards = await store.cards;
    expect(cards.map((card) => card.alias), [second, first]);
    final db = await openAppDatabase(path: path);
    await db.update(
      'bank_cards',
      {'created_at': cards.last.createdAt!.millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [cards.first.id],
    );
    store.refresh();
    await tester.pumpAndSettle();
    expectNewestFirst(first);

    await _tap(tester, find.byTooltip('Copiar todo').first);
    expect(
      (await Clipboard.getData(Clipboard.kTextPlain))?.text,
      'Banco: Banesco (0134)\nCédula: V-00123457\nTeléfono: 04120000000',
    );
    expect(find.text('Mis registros'), findsOneWidget);

    await _tap(tester, find.text(first));
    expect(find.text('V-00.123.456'), findsOneWidget);
    await _tap(tester, find.byTooltip('Acciones de tarjeta'));
    await _tap(tester, find.text('Editar tarjeta'));
    const edited = 'Primer registro ficticio editado';
    await _enter(tester, 'Alias de la tarjeta (opcional)', edited);
    await _tap(tester, find.text('Guardar tarjeta'));
    await _waitForText(tester, edited);
    await _tap(tester, find.byType(BackButton));
    await _waitForText(tester, edited);
    expectNewestFirst(edited);

    for (final alias in [edited, second]) {
      await _tap(tester, find.text(alias));
      await _tap(tester, find.byTooltip('Acciones de tarjeta'));
      await _tap(tester, find.text('Eliminar tarjeta'));
      await _tap(tester, find.text('Eliminar'));
      expect(find.text(alias), findsNothing);
    }
    await _waitForText(tester, 'Crear primer registro');
    expect(await store.cards, isEmpty);
  });

  testWidgets(
    'Dirección migra SQLite v2 sin afectar una tarjeta del mismo ID',
    (tester) async {
      final path = _testDatabase();
      final legacy = await openDatabase(
        path,
        version: 2,
        onCreate: (db, _) => db.execute('''
        CREATE TABLE bank_cards (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          bank_code TEXT NOT NULL,
          document_type TEXT NOT NULL,
          document_number TEXT NOT NULL,
          phone TEXT, account_number TEXT, account_type TEXT, holder TEXT,
          alias TEXT, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
          CHECK (phone IS NOT NULL OR account_number IS NOT NULL),
          CHECK (account_type IS NULL OR account_number IS NOT NULL)
        )
      '''),
      );
      final seed = <String, Object?>{
        'bank_code': '0134',
        'document_type': 'V',
        'document_number': '00123456',
        'phone': '04120000000',
        'alias': 'Banco legado ficticio',
        'created_at': 1600000000000,
        'updated_at': 1600000000000,
      };
      final legacyId = await legacy.insert('bank_cards', seed);
      final original = (await legacy.query('bank_cards')).single;
      await legacy.close();

      final banks = BankCardsStore(
        openDatabase: () => openAppDatabase(path: path),
      );
      final addresses = AddressCardsStore(
        openDatabase: () => openAppDatabase(path: path),
      );
      addTearDown(banks.dispose);
      addTearDown(addresses.dispose);
      await tester.pumpWidget(
        MeloPegoApp(bankCards: banks, addressCards: addresses),
      );
      await _waitForText(tester, 'Banco legado ficticio');
      final db = await openAppDatabase(path: path);
      expect(await db.getVersion(), 3);
      expect((await db.query('bank_cards')).single, original);

      await _tap(tester, find.text('Nuevo registro'));
      await _tap(tester, find.text('Dirección'));
      await _enter(tester, 'Alias (opcional)', 'Dirección ficticia');
      await _enter(tester, 'Dirección completa', 'Calle de prueba\nPiso dos');
      await _enter(
        tester,
        'Enlace de ubicación',
        'https://maps.example.test/?q=prueba',
      );
      await _enter(
        tester,
        'Teléfono de contacto (opcional)',
        '0212 (000)-0000',
      );
      await _tap(tester, find.text('Guardar dirección'));
      await _waitForText(tester, 'Dirección ficticia');
      await _tap(tester, find.byType(BackButton));
      await _waitForText(tester, 'Dirección ficticia');
      expect(find.text('Banco legado ficticio'), findsOneWidget);
      await _tap(tester, find.text('Dirección ficticia'));
      await _waitForText(tester, 'Dirección ficticia');
      final saved = (await addresses.cards).single;
      expect(saved.id, legacyId);
      await _tap(tester, find.byTooltip('Copiar teléfono'));
      expect(
        (await Clipboard.getData(Clipboard.kTextPlain))?.text,
        '02120000000',
      );
      await _tap(tester, find.text('Copiar todo'));
      expect(
        (await Clipboard.getData(Clipboard.kTextPlain))?.text,
        'Dirección: Calle de prueba\nPiso dos\n'
        'Ubicación: https://maps.example.test/?q=prueba\nTeléfono: 02120000000',
      );
      await _tap(tester, find.byTooltip('Acciones de dirección'));
      await _tap(tester, find.text('Editar dirección'));
      await _enter(tester, 'Alias (opcional)', 'Dirección editada');
      await _tap(tester, find.text('Guardar dirección'));
      await _waitForText(tester, 'Dirección editada');

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
      final reopened = BankCardsStore(
        openDatabase: () => openAppDatabase(path: path),
      );
      addTearDown(reopened.dispose);
      await _pumpApp(tester, path, reopened);
      await _waitForText(tester, 'Dirección editada');
      final reopenedDb = await openAppDatabase(path: path);
      final edited = (await reopenedDb.query('address_cards')).single;
      expect(edited['id'], saved.id);
      expect(edited['created_at'], saved.createdAt!.millisecondsSinceEpoch);
      expect(
        edited['updated_at'] as int,
        greaterThan(saved.updatedAt!.millisecondsSinceEpoch),
      );
      expect(edited['contact_phone'], '02120000000');
      await _tap(tester, find.text('Dirección editada'));
      await _tap(tester, find.byTooltip('Acciones de dirección'));
      await _tap(tester, find.text('Eliminar dirección'));
      await _tap(tester, find.text('Eliminar'));
      await _waitForText(tester, 'Banco legado ficticio');
      expect(await reopenedDb.query('address_cards'), isEmpty);
      expect((await reopenedDb.query('bank_cards')).single, original);
      await reopened.delete(legacyId);
      await _waitForText(tester, 'Crear primer registro');
    },
  );
}
