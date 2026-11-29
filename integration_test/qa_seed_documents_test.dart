import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:melopego/app/app.dart';
import 'package:melopego/core/database/app_database.dart';
import 'package:melopego/features/documents/data/documents_store.dart';
import 'package:melopego/features/documents/domain/document_record.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  if (!const bool.fromEnvironment('MELOPEGO_QA_SEED')) return;

  testWidgets('Prepara cinco documentos ficticios sin alterar QA existente', (
    tester,
  ) async {
    final db = await openAppDatabase();
    final tables = [
      'bank_cards',
      'address_cards',
      'billing_cards',
      'text_cards',
      'payment_cards',
      'documents',
    ];
    Future<int> count(String table) async =>
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM $table'),
        ) ??
        0;
    final beforeCounts = {
      for (final table in tables) table: await count(table),
    };
    expect(beforeCounts.values.fold<int>(0, (sum, value) => sum + value), 8);
    expect(beforeCounts['documents'], 0);
    final beforeFavorites =
        Sqflite.firstIntValue(
          await db.rawQuery('''
            SELECT
              (SELECT COUNT(*) FROM bank_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM address_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM billing_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM text_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM payment_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM documents WHERE is_favorite = 1)
          '''),
        ) ??
        0;
    expect(beforeFavorites, 3);
    expect(
      (await db.query(
        'categories',
        columns: ['name'],
      )).map((row) => row['name']).toSet(),
      {'Personal', 'Trabajo', 'Familia'},
    );

    const png =
        'iVBORw0KGgoAAAANSUhEUgAAACAAAAAYCAIAAAAUMWhjAAAAJklEQVR4nGPM8t3HQEvARFPTRy0YtWDUglELRi0YtWDUglELqAYAIOQBpeGyerwAAAAASUVORK5CYII=';
    final directory = await Directory.systemTemp.createTemp('melopego-qa-');
    final sources = <File>[];
    final documents = DocumentsStore();
    addTearDown(documents.dispose);
    addTearDown(() async {
      for (final source in sources) {
        if (await source.exists()) await source.delete();
      }
      if (await directory.exists()) await directory.delete(recursive: true);
    });
    final categories = {
      for (final row in await db.query('categories', columns: ['id', 'name']))
        row['name'] as String: row['id'] as int,
    };
    final fixtures = [
      (
        type: DocumentType.receipt,
        alias: 'Comprobante QA · Compra ficticia',
        category: 'Familia',
        amount: '12.50',
        currency: DocumentCurrency.usd,
      ),
      (
        type: DocumentType.receipt,
        alias: 'Comprobante QA · Servicio ficticio',
        category: 'Trabajo',
        amount: '45.00',
        currency: DocumentCurrency.ves,
      ),
      (
        type: DocumentType.receipt,
        alias: 'Comprobante QA · Transporte ficticio',
        category: 'Personal',
        amount: null,
        currency: null,
      ),
      (
        type: DocumentType.personal,
        alias: 'Documento QA · Identificación ficticia',
        category: 'Personal',
        amount: null,
        currency: null,
      ),
      (
        type: DocumentType.personal,
        alias: 'Documento QA · Carnet ficticio',
        category: 'Familia',
        amount: null,
        currency: null,
      ),
    ];
    for (var index = 0; index < fixtures.length; index++) {
      final source = File('${directory.path}/documento-${index + 1}.png');
      await source.writeAsBytes(base64Decode(png));
      sources.add(source);
      final fixture = fixtures[index];
      final record = DocumentRecord(
        type: fixture.type,
        alias: fixture.alias,
        categoryId: categories[fixture.category],
        documentDate: fixture.type == DocumentType.receipt
            ? DateTime(2026, 11, 1 + index)
            : null,
        amount: fixture.amount,
        currency: fixture.currency,
        note: 'Dato ficticio de prueba.',
      );
      await documents.save(record, newFiles: [source], removedPaths: const {});
    }

    expect(await count('documents'), beforeCounts['documents']! + 5);
    final afterCounts = {for (final table in tables) table: await count(table)};
    expect(afterCounts.values.fold<int>(0, (sum, value) => sum + value), 13);
    for (final table in tables.where((table) => table != 'documents')) {
      expect(await count(table), beforeCounts[table]);
    }
    final afterFavorites =
        Sqflite.firstIntValue(
          await db.rawQuery('''
            SELECT
              (SELECT COUNT(*) FROM bank_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM address_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM billing_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM text_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM payment_cards WHERE is_favorite = 1) +
              (SELECT COUNT(*) FROM documents WHERE is_favorite = 1)
          '''),
        ) ??
        0;
    expect(afterFavorites, beforeFavorites);
    await tester.pumpWidget(const MeloPegoApp());
    await tester.pumpAndSettle();
    expect(find.text('Inicio'), findsWidgets);
  });
}
