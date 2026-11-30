import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melopego/app/app.dart';
import 'package:melopego/core/database/app_database.dart';
import 'package:melopego/features/addresses/data/address_cards_store.dart';
import 'package:melopego/features/cards/data/bank_cards_store.dart';
import 'package:melopego/features/cards/domain/bank_card_text.dart';
import 'package:melopego/features/categories/data/organization_store.dart';
import 'package:melopego/features/documents/data/documents_store.dart';
import 'package:melopego/features/documents/domain/document_record.dart'
    as document;
import 'package:melopego/features/settings/data/secure_backup_store.dart';
import 'package:melopego/features/records/data/additional_cards_store.dart';
import 'package:melopego/features/records/domain/record_search.dart';
import 'package:melopego/features/records/domain/saved_record.dart';
import 'package:melopego/features/records/presentation/saved_records_content.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as path_util;
import 'package:path_provider/path_provider.dart';

import 'support/v4_database.dart';

Future<void> _pumpApp(
  WidgetTester tester,
  String path,
  BankCardsStore banks,
) async {
  final addresses = AddressCardsStore(
    openDatabase: () => openAppDatabase(path: path),
  );
  addTearDown(addresses.dispose);
  final additional = AdditionalCardsStore(
    openDatabase: () => openAppDatabase(path: path),
  );
  addTearDown(additional.dispose);
  final organization = OrganizationStore(
    openDatabase: () => openAppDatabase(path: path),
  );
  addTearDown(organization.dispose);
  final documents = DocumentsStore(
    openDatabase: () => openAppDatabase(path: path),
  );
  addTearDown(documents.dispose);
  await tester.pumpWidget(
    MeloPegoApp(
      bankCards: banks,
      addressCards: addresses,
      additionalCards: additional,
      organization: organization,
      documents: documents,
    ),
  );
}

Map<String, Object?> _unorganized(Map<String, Object?> row) => {
  ...row,
  'category_id': null,
  'is_favorite': 0,
};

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
  if (finder.hitTestable().evaluate().isEmpty) {
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
    await tester.pumpAndSettle();
  }
  expect(finder.hitTestable(), findsOneWidget);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _openVisible(WidgetTester tester, String title) async {
  await _showVisible(tester, title);
  await _tap(tester, find.text(title));
}

Finder get _verticalScroll => find
    .byWidgetPredicate(
      (widget) =>
          widget is Scrollable &&
          axisDirectionToAxis(widget.axisDirection) == Axis.vertical,
    )
    .first;

Future<void> _showVisible(WidgetTester tester, String title) async {
  final item = find.text(title);
  if (item.evaluate().isEmpty) {
    final scrollable = _verticalScroll;
    final position = tester.state<ScrollableState>(scrollable).position;
    position.jumpTo(position.minScrollExtent);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(item, 250, scrollable: scrollable);
  }
  await tester.ensureVisible(item);
  await tester.pumpAndSettle();
}

Future<void> _waitForText(WidgetTester tester, String text) async {
  await _waitFor(tester, find.text(text));
}

Future<void> _waitFor(
  WidgetTester tester,
  Finder finder, {
  bool present = true,
}) async {
  final clock = tester.binding.clock;
  final deadline = clock.fromNowBy(const Duration(seconds: 10));
  while (finder.evaluate().isNotEmpty != present &&
      clock.now().isBefore(deadline)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(finder, present ? findsOneWidget : findsNothing);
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

// Uses the same isolated v5 database as the app, with only fictitious values.
Future<void> _seedSearch(Database db, int count, int category) async {
  final batch = db.batch();
  for (var i = 0; i < count; i++) {
    final code = i.toString().padLeft(6, '0');
    final (table, alias, fields) = switch (i % 5) {
      0 => (
        'bank_cards',
        'Banco de muestra',
        {
          'bank_code': '0134',
          'document_type': 'V',
          'document_number': '77$code',
          'phone': '04120$code',
          'holder': 'José ficticio',
        },
      ),
      1 => (
        'address_cards',
        'Dirección de muestra',
        {
          'address': 'Avenida de prueba\nEdificio Norte $code',
          'reference': 'Panadería',
        },
      ),
      2 => (
        'billing_cards',
        'Facturación de muestra',
        {
          'name': 'Empresa de ejemplo',
          'document_kind': 'rif',
          'document_number': 'J-80$code',
        },
      ),
      3 => (
        'text_cards',
        'Nota de muestra',
        {
          'content':
              '${'Primer párrafo ficticio. ' * 48}\n\nÚltimo párrafo con luciérnaga $code ☀️',
        },
      ),
      _ => (
        'payment_cards',
        'Binance de muestra',
        {
          'payment_method': 'binance',
          'binance_uid': '009$code',
          'email': 'pagos$code@example.test',
        },
      ),
    };
    batch.insert(table, {
      ...fields,
      'alias': count == 5 ? alias : '$alias $code',
      'created_at': 1700000000000 - i,
      'updated_at': 1700000000000 - i,
      'category_id': i % 2 == 0 ? category : null,
      'is_favorite': i % 2 == 0 ? 1 : 0,
    });
  }
  await batch.commit(noResult: true);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Búsqueda offline y filtros en los listados de Android', (
    tester,
  ) async {
    final path = _testDatabase();
    Future<Database> open() => openAppDatabase(path: path);
    final db = await open();
    final organization = OrganizationStore(openDatabase: open);
    final work = await organization.saveCategory('Trabajo');
    await organization.saveCategory('Personal');
    await _seedSearch(db, 5, work);
    addTearDown(organization.dispose);

    Future<void> launch() async {
      final banks = BankCardsStore(openDatabase: open);
      addTearDown(banks.dispose);
      await _pumpApp(tester, path, banks);
    }

    await launch();
    await _waitForText(tester, 'Favoritos');
    for (final (query, result) in [
      ('banco de muestra', 'Banco de muestra'),
      ('banesco', 'Banco de muestra'),
      ('V77000000', 'Banco de muestra'),
      ('0412-0000000', 'Banco de muestra'),
      ('pagos000004@', 'Binance de muestra'),
      ('009000004', 'Binance de muestra'),
      ('ultimo luciernaga', 'Nota de muestra'),
      ('jose banesco trabajo', 'Banco de muestra'),
    ]) {
      await _enter(tester, 'Buscar registros', query);
      await _waitForText(tester, '1 resultado');
      await _waitForText(tester, result);
    }

    Future<void> choose(String current, String value) async {
      await _tap(tester, find.text(current).last);
      await _tap(tester, find.text(value).last);
    }

    await _tap(tester, find.byTooltip('Filtros'));
    await choose('Todas', 'Datos bancarios');
    await choose('Todas las categorías', 'Trabajo');
    await _tap(tester, find.text('Solo favoritos'));
    await _tap(tester, find.text('Aplicar filtros'));
    await _waitForText(tester, '1 resultado');
    await _openVisible(tester, 'Banco de muestra');
    await _tap(tester, find.text('Copiar todo'));
    expect(
      (await Clipboard.getData(Clipboard.kTextPlain))?.text,
      'Banco: Banesco (0134)\nCédula: V-77000000\nTeléfono: 04120000000\nTitular: José ficticio',
    );
    await _tap(tester, find.byType(BackButton));
    expect(find.byTooltip('Filtros (3 activos)'), findsOneWidget);
    await _openVisible(tester, 'Banco de muestra');
    await _tap(tester, find.byTooltip('Acciones de tarjeta'));
    await _tap(tester, find.text('Editar tarjeta'));
    await _enter(tester, 'Nombre del titular (opcional)', 'Ana ficticia');
    await _tap(tester, find.text('Guardar tarjeta'));
    await _waitFor(tester, find.byTooltip('Acciones de tarjeta'));
    await _tap(tester, find.byType(BackButton));
    await _waitForText(tester, 'No encontramos registros');
    await _enter(tester, 'Buscar registros', 'ana banesco');
    await _waitForText(tester, '1 resultado');
    await _tap(tester, find.byTooltip('Quitar de favoritos'));
    await _waitForText(tester, 'No encontramos registros');

    await _tap(tester, find.text('Ajustes'));
    await _tap(tester, find.text('Categorías'));
    await _waitForText(tester, 'Trabajo');
    await _tap(tester, find.byTooltip('Eliminar Trabajo'));
    await _tap(tester, find.text('Eliminar'));
    await _waitFor(tester, find.text('Trabajo'), present: false);
    await _tap(tester, find.byType(BackButton));
    await _tap(tester, find.text('Inicio'));
    await _waitFor(tester, find.byTooltip('Filtros (2 activos)'));
    await _tap(tester, find.text('Limpiar búsqueda y filtros'));
    await _waitForText(tester, 'Favoritos');
    await _showVisible(tester, 'Mis registros');
    await _enter(tester, 'Buscar registros', 'banesco');
    await _tap(tester, find.text('Tarjetas'));
    await _waitFor(tester, find.byTooltip('Filtros'));
    expect(find.text('Resultados'), findsNothing);
    await _enter(tester, 'Buscar registros', 'luciernaga');
    await _waitForText(tester, 'Nota de muestra');
    await _tap(tester, find.text('Inicio'));
    await _waitForText(tester, 'Banco de muestra');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
    await launch();
    await _waitForText(tester, 'Favoritos');
    expect(find.text('Resultados'), findsNothing);
    expect(find.byTooltip('Filtros'), findsOneWidget);
    expect(await (await open()).getVersion(), 6);
  });

  testWidgets('Mide búsqueda y actualización visual hasta 1000 registros', (
    tester,
  ) async {
    for (final count in [10, 100, 500, 1000]) {
      final path = _testDatabase();
      Future<Database> open() => openAppDatabase(path: path);
      final db = await open();
      final organization = OrganizationStore(openDatabase: open);
      addTearDown(organization.dispose);
      final category = await organization.saveCategory('Trabajo');
      await _seedSearch(db, count, category);
      final banks = BankCardsStore(openDatabase: open);
      final addresses = AddressCardsStore(openDatabase: open);
      final additional = AdditionalCardsStore(openDatabase: open);
      addTearDown(banks.dispose);
      addTearDown(addresses.dispose);
      addTearDown(additional.dispose);
      final records = SavedRecord.combine(
        await banks.cards,
        await addresses.cards,
        await additional.cards,
      );
      expect(records.length, count);
      final calculations = <int>[];
      for (var trial = 0; trial < 9; trial++) {
        final watch = Stopwatch()..start();
        final matches = findSavedRecords(
          records,
          'parrafo luciernaga',
          noRecordFilters,
          {category: 'Trabajo'},
        );
        calculations.add(watch.elapsedMicroseconds);
        expect(matches.length, count ~/ 5);
        expect(
          findSavedRecords(records, 'sin coincidencia', noRecordFilters, {}),
          isEmpty,
        );
        expect(
          findSavedRecords(
            records,
            'trabajo banesco',
            (
              kind: RecordKind.bank,
              category: (id: category),
              favoritesOnly: true,
            ),
            {category: 'Trabajo'},
          ).length,
          count ~/ 10,
        );
      }
      await _pumpApp(tester, path, banks);
      await _waitForText(tester, 'Favoritos');
      final field = find.byWidgetPredicate(
        (widget) =>
            widget is TextField &&
            widget.decoration?.labelText == 'Buscar registros',
      );
      final visual = <int>[];
      for (final term in [
        'parrafo luc',
        'parrafo luci',
        'parrafo lucier',
        'parrafo luciernaga',
        'sin coincidencia',
      ]) {
        final watch = Stopwatch()..start();
        await tester.enterText(field, term);
        await tester.pump();
        visual.add(watch.elapsedMicroseconds);
      }
      expect(find.text('No encontramos registros'), findsOneWidget);
      await _enter(tester, 'Buscar registros', 'muestra');
      final scroll = tester.state<ScrollableState>(_verticalScroll).position;
      if (scroll.maxScrollExtent > 0) {
        await tester.drag(_verticalScroll, const Offset(0, -460));
        await tester.pumpAndSettle();
        expect(scroll.pixels, greaterThan(0));
      } else {
        expect(scroll.pixels, 0);
      }
      calculations.sort();
      visual.sort();
      debugPrint(
        'PERF count=$count calculation_us=${calculations[4]} visual_us=${visual[2]}',
      );
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
    }
  });

  testWidgets(
    'SQLite v4 migra las cinco tablas hasta v6 y conserva la organización',
    (tester) async {
      final path = _testDatabase();
      Future<Database> open() => openAppDatabase(path: path);
      final legacy = await openV4Fixture(path);
      const note = '  Texto ficticio\n\n  ¡Hola! 🌿  ';
      const fixtures = [
        (
          'bank_cards',
          'Banco de prueba',
          {
            'bank_code': '0134',
            'document_type': 'V',
            'document_number': '00123456',
            'phone': '04120000000',
            'holder': 'Persona ficticia',
          },
        ),
        (
          'address_cards',
          'Dirección de prueba',
          {
            'address': 'Calle ficticia\nPiso 2',
            'reference': 'Junto al parque',
            'location_url': 'https://example.test/?q=demo',
            'contact_name': 'Persona ficticia',
            'contact_phone': '02120000000',
          },
        ),
        (
          'billing_cards',
          'Facturación de prueba',
          {
            'name': 'Empresa ficticia, C.A.',
            'document_kind': 'rif',
            'document_number': 'J-000000001',
            'fiscal_address': 'Calle ficticia',
            'phone': '02120000000',
            'email': 'qa@example.com',
          },
        ),
        ('text_cards', 'Texto de prueba', {'content': note}),
        (
          'payment_cards',
          'Pago de prueba',
          {
            'payment_method': 'binance',
            'holder': 'Persona ficticia',
            'email': 'qa@example.com',
            'binance_uid': '00012345',
          },
        ),
      ];
      final originals = <String, Map<String, Object?>>{};
      for (final (index, (table, alias, values)) in fixtures.indexed) {
        await legacy.insert(table, {
          ...values,
          'alias': alias,
          'created_at': 1600000000000 - index,
          'updated_at': 1600000000010 - index,
        });
        originals[table] = (await legacy.query(table)).single;
      }
      await legacy.close();
      final db = await open();
      expect(await db.getVersion(), 6);
      expect(
        (await db.rawQuery('PRAGMA foreign_keys')).single.values.single,
        1,
      );
      expect(await db.query('categories'), isEmpty);
      Future<Map<String, Object?>> row(String table) async =>
          (await (await open()).query(table)).single;
      for (final (table, _, _) in fixtures) {
        expect(await row(table), _unorganized(originals[table]!));
      }
      await expectLater(
        db.update('bank_cards', {'category_id': 999}),
        throwsA(isA<DatabaseException>()),
      );
      await expectLater(
        db.update('bank_cards', {'is_favorite': 2}),
        throwsA(isA<DatabaseException>()),
      );
      final organization = OrganizationStore(openDatabase: open);
      addTearDown(organization.dispose);
      final area = await organization.saveCategory('  Área  ');
      await expectLater(
        organization.saveCategory('ÁREA'),
        throwsA(isA<DuplicateCategoryName>()),
      );
      expect(await organization.saveCategory('ÁREA', id: area), area);
      await organization.deleteCategory(area);

      final banks = BankCardsStore(openDatabase: open);
      addTearDown(banks.dispose);
      await _pumpApp(tester, path, banks);
      await _waitForText(tester, 'Banco de prueba');
      expect(find.text('Favoritos'), findsNothing);
      final oldShare = formatBankCardText((await banks.cards).single);
      Future<void> categories() async {
        await _tap(tester, find.text('Ajustes'));
        await _tap(tester, find.text('Categorías'));
      }

      await categories();
      for (final name in ['Personal', 'Trabajo', 'Familia']) {
        await _tap(
          tester,
          find.widgetWithText(FilledButton, 'Nueva categoría'),
        );
        await _enter(tester, 'Nombre', name);
        await _tap(tester, find.text('Crear'));
        await _waitForText(tester, name);
      }
      final ids = {
        for (final r in await db.query('categories')) r['name']: r['id'],
      };
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.text('Inicio'));
      Future<void> favoriteOnList(String title, String table) async {
        await _showVisible(tester, title);
        final tile = find.ancestor(
          of: find.text(title),
          matching: find.byType(SavedRecordTile),
        );
        final button = find.descendant(
          of: tile,
          matching: find.byTooltip('Agregar a favoritos'),
        );
        await Scrollable.ensureVisible(tester.element(button), alignment: .25);
        await tester.pumpAndSettle();
        expect(button.hitTestable(), findsOneWidget);
        await tester.tap(button);
        await tester.pumpAndSettle();
        expect((await row(table))['is_favorite'], 1);
        final scrollable = _verticalScroll;
        final position = tester.state<ScrollableState>(scrollable).position;
        position.jumpTo(position.minScrollExtent);
        await tester.pumpAndSettle();
        await _waitFor(
          tester,
          find.descendant(
            of: tile,
            matching: find.byTooltip('Quitar de favoritos'),
          ),
        );
      }

      await favoriteOnList('Dirección de prueba', 'address_cards');
      expect(find.text('Favoritos'), findsOneWidget);
      expect(find.text('Dirección de prueba'), findsOneWidget);
      expect((await row('address_cards'))['is_favorite'], 1);
      expect((await row('bank_cards'))['is_favorite'], 0);

      await _tap(tester, find.text('Tarjetas'));
      await favoriteOnList('Banco de prueba', 'bank_cards');
      expect(find.text('Favoritos'), findsNothing);
      expect(
        tester.getTopLeft(find.text('Banco de prueba')).dy,
        lessThan(tester.getTopLeft(find.text('Dirección de prueba')).dy),
      );
      await _openVisible(tester, 'Facturación de prueba');
      await _tap(tester, find.byTooltip('Agregar a favoritos'));
      await _waitFor(tester, find.byTooltip('Quitar de favoritos'));

      Future<void> assign(String menu, String name) async {
        await _tap(tester, find.byTooltip(menu));
        await _tap(tester, find.text('Cambiar categoría'));
        await _tap(tester, find.text(name).last);
      }

      await assign('Acciones del registro', 'Trabajo');
      await _showVisible(tester, 'Trabajo');
      expect((await row('billing_cards'))['category_id'], ids['Trabajo']);
      await _tap(tester, find.byType(BackButton));
      await _openVisible(tester, 'Dirección de prueba');
      await assign('Acciones de dirección', 'Familia');
      await _tap(tester, find.byType(BackButton));
      await _openVisible(tester, 'Pago de prueba');
      await assign('Acciones del registro', 'Trabajo');
      await _tap(tester, find.byType(BackButton));
      await _openVisible(tester, 'Banco de prueba');
      await assign('Acciones de tarjeta', 'Personal');
      await _tap(tester, find.text('Copiar todo'));
      expect((await Clipboard.getData(Clipboard.kTextPlain))?.text, oldShare);
      await _tap(tester, find.byType(BackButton));

      expect((await row('bank_cards'))['category_id'], ids['Personal']);
      expect((await row('address_cards'))['category_id'], ids['Familia']);
      expect((await row('billing_cards'))['category_id'], ids['Trabajo']);
      expect((await row('text_cards'))['category_id'], isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpAndSettle();
      await db.close();
      final reopenedBanks = BankCardsStore(openDatabase: open);
      addTearDown(reopenedBanks.dispose);
      await _pumpApp(tester, path, reopenedBanks);
      await _waitForText(tester, 'Favoritos');
      await _showVisible(tester, 'Mis registros');
      expect((await row('payment_cards'))['category_id'], ids['Trabajo']);
      expect((await row('billing_cards'))['is_favorite'], 1);

      await _openVisible(tester, 'Facturación de prueba');
      await _tap(tester, find.byTooltip('Acciones del registro'));
      await _tap(tester, find.text('Editar'));
      await _enter(tester, 'Alias (opcional)', 'Facturación editada');
      await _tap(tester, find.text('Guardar datos de facturación'));
      await _waitForText(tester, 'Facturación editada');
      expect((await row('billing_cards'))['category_id'], ids['Trabajo']);
      expect((await row('billing_cards'))['is_favorite'], 1);
      await _tap(tester, find.byType(BackButton));

      await categories();
      await _waitForText(tester, '2 registros');
      await _tap(tester, find.byTooltip('Editar Trabajo'));
      await _enter(tester, 'Nombre', 'Negocio');
      await _tap(tester, find.text('Guardar'));
      await _waitForText(tester, 'Negocio');
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.text('Inicio'));
      await _openVisible(tester, 'Facturación editada');
      await _waitForText(tester, 'Negocio');
      await assign('Acciones del registro', 'Personal');
      await _waitForText(tester, 'Personal');
      await _tap(tester, find.byType(BackButton));
      await categories();
      await _waitForText(tester, '2 registros');
      await _tap(tester, find.byTooltip('Eliminar Personal'));
      expect(
        find.textContaining('Los registros se conservarán'),
        findsOneWidget,
      );
      await _tap(tester, find.text('Eliminar'));
      await _waitFor(tester, find.text('Personal'), present: false);
      expect((await row('bank_cards')), {
        ..._unorganized(originals['bank_cards']!),
        'is_favorite': 1,
      });
      expect((await row('billing_cards'))['category_id'], isNull);
      expect((await row('billing_cards'))['is_favorite'], 1);
      expect((await row('text_cards'))['content'], note);
      await _tap(tester, find.byType(BackButton));
      await _tap(tester, find.text('Inicio'));
      await _openVisible(tester, 'Dirección de prueba');
      await _tap(tester, find.byTooltip('Quitar de favoritos'));
      await _waitFor(tester, find.byTooltip('Agregar a favoritos'));
      expect((await row('address_cards'))['is_favorite'], 0);
      await _tap(tester, find.byTooltip('Acciones de dirección'));
      await _tap(tester, find.text('Eliminar dirección'));
      await _tap(tester, find.text('Eliminar'));
      await categories();
      await _waitForText(tester, '0 registros');
      expect((await organization.categories).map((c) => c.name), [
        'Familia',
        'Negocio',
      ]);
      expect(
        (await (await open()).rawQuery('PRAGMA foreign_key_check')),
        isEmpty,
      );
    },
  );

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
      'Documentos',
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
      (1, 'Tarjetas', 'Aún no hay registros'),
      (2, 'Documentos', 'Aún no hay documentos'),
      (3, 'Ajustes', 'Categorías'),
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
      expect(await reopened.getVersion(), 6);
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
    await _waitForText(tester, 'Aún no hay registros');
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
    await _showVisible(tester, 'Mis registros');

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
      addTearDown(banks.dispose);
      await _pumpApp(tester, path, banks);
      await _waitForText(tester, 'Banco legado ficticio');
      final db = await openAppDatabase(path: path);
      expect(await db.getVersion(), 6);
      expect((await db.query('bank_cards')).single, _unorganized(original));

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
      final saved = (await db.query('address_cards')).single;
      expect(saved['id'], legacyId);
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
      await _waitFor(tester, find.byTooltip('Acciones de dirección'));
      await _showVisible(tester, 'Dirección editada');
      expect(
        (await db.query('address_cards')).single['alias'],
        'Dirección editada',
      );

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
      expect(edited['id'], saved['id']);
      expect(edited['created_at'], saved['created_at']);
      expect(
        edited['updated_at'] as int,
        greaterThan(saved['updated_at'] as int),
      );
      expect(edited['contact_phone'], '02120000000');
      await _tap(tester, find.text('Dirección editada'));
      await _tap(tester, find.byTooltip('Acciones de dirección'));
      await _tap(tester, find.text('Eliminar dirección'));
      await _tap(tester, find.text('Eliminar'));
      await _waitForText(tester, 'Banco legado ficticio');
      expect(await reopenedDb.query('address_cards'), isEmpty);
      expect(
        (await reopenedDb.query('bank_cards')).single,
        _unorganized(original),
      );
      await reopened.delete(legacyId);
      await _waitForText(tester, 'Crear primer registro');
    },
  );

  testWidgets('SQLite migra v3 hasta v6 y conserva el CRUD de las plantillas', (
    tester,
  ) async {
    final path = _testDatabase();
    Future<Database> open() => openAppDatabase(path: path);
    final legacy = await openDatabase(
      path,
      version: 3,
      onCreate: (db, _) async {
        await db.execute('''
        CREATE TABLE bank_cards (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          bank_code TEXT NOT NULL, document_type TEXT NOT NULL,
          document_number TEXT NOT NULL, phone TEXT, account_number TEXT,
          account_type TEXT, holder TEXT, alias TEXT,
          created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
          CHECK (phone IS NOT NULL OR account_number IS NOT NULL),
          CHECK (account_type IS NULL OR account_number IS NOT NULL)
        )
      ''');
        await db.execute('''
        CREATE TABLE address_cards (
          id INTEGER PRIMARY KEY AUTOINCREMENT, alias TEXT, address TEXT,
          reference TEXT, location_url TEXT, contact_name TEXT, contact_phone TEXT,
          created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
          CHECK (address IS NOT NULL OR location_url IS NOT NULL)
        )
      ''');
      },
    );
    final oldStamp = {'created_at': 1600000000000, 'updated_at': 1600000000010};
    await legacy.insert('bank_cards', {
      ...oldStamp,
      'alias': 'Banco v3 ficticio',
      'bank_code': '0134',
      'document_type': 'V',
      'document_number': '00123456',
      'phone': '04120000000',
    });
    await legacy.insert('address_cards', {
      ...oldStamp,
      'alias': 'Dirección v3 ficticia',
      'address': 'Calle de prueba\nPiso 2',
      'location_url': 'https://maps.example.test/?q=qa%2B1',
      'contact_phone': '02120000000',
    });
    final oldBanks = await legacy.query('bank_cards');
    final oldAddresses = await legacy.query('address_cards');
    await legacy.close();

    final banks = BankCardsStore(openDatabase: open);
    addTearDown(banks.dispose);
    await _pumpApp(tester, path, banks);
    await _waitForText(tester, 'Dirección v3 ficticia');
    final db = await open();
    expect(await db.getVersion(), 6);
    expect(await db.query('bank_cards'), oldBanks.map(_unorganized).toList());
    expect(
      await db.query('address_cards'),
      oldAddresses.map(_unorganized).toList(),
    );
    const addedTables = [
      'billing_cards',
      'text_cards',
      'payment_cards',
      'documents',
      'document_files',
    ];
    for (final table in addedTables) {
      expect(await db.query(table), isEmpty);
    }

    Future<void> create(String template) async {
      await _tap(tester, find.text('Nuevo registro'));
      await _openVisible(tester, template);
    }

    Future<void> closeDetail(String title) async {
      await _waitForText(tester, title);
      await _tap(tester, find.byType(BackButton));
    }

    await create('Datos de facturación');
    await _enter(tester, 'Nombre o razón social', 'Empresa ficticia, C.A.');
    await _enter(tester, 'Alias (opcional)', 'Facturación ficticia');
    await _tap(tester, find.text('Tipo de documento'));
    await _tap(tester, find.text('RIF').last);
    await _enter(tester, 'Número de documento', 'j-000000001');
    await _tap(tester, find.text('Guardar datos de facturación'));
    await _waitForText(tester, 'Facturación ficticia');
    await _tap(tester, find.byTooltip('Copiar rif'));
    expect(
      (await Clipboard.getData(Clipboard.kTextPlain))?.text,
      'J-000000001',
    );
    await closeDetail('Facturación ficticia');

    const note = '  Horario de prueba\n\n  Lunes a viernes.  ';
    await create('Texto libre');
    await _enter(tester, 'Alias o título (opcional)', 'Texto ficticio');
    await _enter(tester, 'Contenido', note);
    await _tap(tester, find.text('Guardar texto'));
    await _waitForText(tester, 'Texto ficticio');
    await _tap(tester, find.text('Copiar'));
    expect((await Clipboard.getData(Clipboard.kTextPlain))?.text, note);
    await closeDetail('Texto ficticio');

    const payments = [
      (
        method: 'Zelle',
        alias: 'QA Zelle',
        inputs: {'Móvil estadounidense': '(202) 555-0100'},
      ),
      (
        method: 'Binance Pay',
        alias: 'QA Binance',
        inputs: {'Binance ID (UID)': '00000123'},
      ),
      (
        method: 'PayPal',
        alias: 'QA PayPal',
        inputs: {'Enlace PayPal.Me': 'https://paypal.me/usuarioEjemplo?ref=qa'},
      ),
      (
        method: 'Otro',
        alias: 'QA Otro',
        inputs: {
          'Nombre del medio de pago': 'Plataforma ficticia',
          'Información para recibir el pago':
              'Usuario: ejemplo\nCorreo: qa@example.com',
        },
      ),
    ];
    for (final payment in payments) {
      await create('Otros medios de pago');
      await _tap(tester, find.text('Seleccionar medio de pago'));
      await _tap(tester, find.text(payment.method));
      for (final field in payment.inputs.entries) {
        await _enter(tester, field.key, field.value);
      }
      await _enter(tester, 'Alias (opcional)', payment.alias);
      await _tap(tester, find.text('Guardar medio de pago'));
      await closeDetail(payment.alias);
    }

    final paymentRows = await db.query('payment_cards', orderBy: 'id');
    expect(paymentRows.map((row) => row['payment_method']), [
      'zelle',
      'binance',
      'paypal',
      'other',
    ]);
    expect(paymentRows[0]['phone'], '+12025550100');
    expect(paymentRows[1]['binance_uid'], '00000123');
    expect(paymentRows[2]['payment_url'], payments[2].inputs.values.single);
    expect(paymentRows[3]['custom_details'], payments[3].inputs.values.last);
    final before = [
      (await db.query('billing_cards')).single,
      (await db.query('text_cards')).single,
      ...paymentRows,
    ];
    const titles = [
      'Facturación ficticia',
      'Texto ficticio',
      'QA Zelle',
      'QA Binance',
      'QA PayPal',
      'QA Otro',
    ];
    for (final (index, title) in titles.indexed) {
      await _openVisible(tester, title);
      await _tap(tester, find.byTooltip('Acciones del registro'));
      await _tap(tester, find.text('Editar'));
      await _enter(
        tester,
        index == 1 ? 'Alias o título (opcional)' : 'Alias (opcional)',
        '$title editado',
      );
      final save = switch (index) {
        0 => 'Guardar datos de facturación',
        1 => 'Guardar texto',
        _ => 'Guardar medio de pago',
      };
      await _tap(tester, find.text(save));
      await closeDetail('$title editado');
    }

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
    await db.close();
    final reopenedBanks = BankCardsStore(openDatabase: open);
    addTearDown(reopenedBanks.dispose);
    await _pumpApp(tester, path, reopenedBanks);
    await _waitForText(tester, 'QA Otro editado');
    final reopened = await open();
    final after = [
      (await reopened.query('billing_cards')).single,
      (await reopened.query('text_cards')).single,
      ...await reopened.query('payment_cards', orderBy: 'id'),
    ];
    expect(after[1]['content'], note);
    for (final (index, row) in after.indexed) {
      expect(row['id'], before[index]['id']);
      expect(row['created_at'], before[index]['created_at']);
      expect(
        row['updated_at'] as int,
        greaterThan(before[index]['updated_at'] as int),
      );
    }
    expect(after.take(3).map((row) => row['id']), [1, 1, 1]);
    for (final title in titles) {
      await _openVisible(tester, '$title editado');
      await _tap(tester, find.byTooltip('Acciones del registro'));
      await _tap(tester, find.text('Eliminar'));
      expect(find.text('¿Eliminar este registro?'), findsOneWidget);
      await _tap(tester, find.text('Eliminar').last);
      await _waitFor(tester, find.text('Nuevo registro'));
      expect(find.text('$title editado'), findsNothing);
    }
    for (final table in addedTables) {
      expect(await reopened.query(table), isEmpty);
    }
    expect(
      await reopened.query('bank_cards'),
      oldBanks.map(_unorganized).toList(),
    );
    expect(
      await reopened.query('address_cards'),
      oldAddresses.map(_unorganized).toList(),
    );
    await _openVisible(tester, 'Dirección v3 ficticia');
    await _tap(tester, find.byTooltip('Acciones de dirección'));
    await _tap(tester, find.text('Eliminar dirección'));
    await _tap(tester, find.text('Eliminar'));
    await _waitForText(tester, 'Banco v3 ficticio');
    await reopenedBanks.delete(1);
    await _waitForText(tester, 'Crear primer registro');
  });

  testWidgets(
    'El respaldo autenticado restaura la base sin contraseña guardada',
    (tester) async {
      final path = _testDatabase();
      Future<Database> open() => openAppDatabase(path: path);
      final organization = OrganizationStore(openDatabase: open);
      addTearDown(organization.dispose);
      await organization.saveCategory('Familia');

      final backups = SecureBackupStore(openDatabase: open);
      final file = await backups.create('una frase segura de prueba');
      addTearDown(() async {
        if (await file.exists()) await file.delete();
      });
      await organization.saveCategory('Temporal');

      final truncated = File('${file.path}.truncated');
      addTearDown(() async {
        if (await truncated.exists()) await truncated.delete();
      });
      await truncated.writeAsString('{"format":"melopego-encrypted-backup');
      await expectLater(
        backups.restore(truncated, 'una frase segura de prueba'),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'mensaje',
            'El archivo de respaldo está dañado.',
          ),
        ),
      );
      await expectLater(
        backups.restore(file, 'contraseña equivocada'),
        throwsA(anything),
      );
      expect((await organization.categories).map((category) => category.name), [
        'Familia',
        'Temporal',
      ]);
      await backups.restore(file, 'una frase segura de prueba');
      final categories = await (await open()).query('categories');
      expect(categories.map((category) => category['name']), ['Familia']);

      final oversized = File('${file.path}.oversized');
      addTearDown(() async {
        if (await oversized.exists()) await oversized.delete();
      });
      final oversizedHandle = await oversized.open(mode: FileMode.write);
      await oversizedHandle.setPosition(134 * 1024 * 1024 - 1);
      await oversizedHandle.writeByte(0);
      await oversizedHandle.close();
      await expectLater(
        backups.restore(oversized, 'una frase segura de prueba'),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'mensaje',
            'El archivo de respaldo supera el tamaño máximo admitido '
                '(100 MB de contenido).',
          ),
        ),
      );
      expect(
        (await (await open()).query('categories')).map((row) => row['name']),
        ['Familia'],
      );

      final db = await open();
      final now = DateTime.now().millisecondsSinceEpoch;
      for (var index = 0; index < 5; index++) {
        final documentId = await db.insert('documents', {
          'document_type': 'personal',
          'created_at': now,
          'updated_at': now,
        });
        await db.insert('document_files', {
          'document_id': documentId,
          'file_path': 'documents/files/size-limit-$index.png',
          'file_name': 'ficticio.png',
          'mime_type': 'image/png',
          'file_size': 25 * 1024 * 1024,
          'position': 0,
          'created_at': now,
        });
      }
      await expectLater(
        backups.create('una frase segura de prueba'),
        throwsA(
          isA<FormatException>().having(
            (error) => error.message,
            'mensaje',
            'El respaldo supera el límite de 100 MB de contenido.',
          ),
        ),
      );
      expect((await db.query('categories')).map((row) => row['name']), [
        'Familia',
      ]);
      await db.close();
    },
  );

  testWidgets('Documentos se copian al almacenamiento privado y se eliminan', (
    tester,
  ) async {
    final path = _testDatabase();
    Future<Database> open() => openAppDatabase(path: path);
    final documents = DocumentsStore(openDatabase: open);
    addTearDown(documents.dispose);
    final temporary = await getTemporaryDirectory();
    final source = File(
      path_util.join(
        temporary.path,
        'fake-document-${DateTime.now().microsecondsSinceEpoch}.png',
      ),
    );
    await source.writeAsBytes([137, 80, 78, 71, 13, 10, 26, 10, 0]);
    addTearDown(() async {
      if (await source.exists()) await source.delete();
    });

    final id = await documents.save(
      const document.DocumentRecord(type: document.DocumentType.personal),
      newFiles: [source],
      removedPaths: const {},
    );
    final saved = (await documents.documents).single;
    expect(saved.id, id);
    expect(saved.files.single.path, startsWith('documents/files/'));
    expect(
      await (await documents.resolveFile(saved.files.single)).exists(),
      isTrue,
    );
    await documents.setFavorite(id, true);
    expect((await documents.documents).single.isFavorite, isTrue);
    await documents.delete(id);
    expect(await documents.documents, isEmpty);
    expect(
      await (await documents.resolveFile(saved.files.single)).exists(),
      isFalse,
    );
    expect(await source.exists(), isTrue);
  });
}
