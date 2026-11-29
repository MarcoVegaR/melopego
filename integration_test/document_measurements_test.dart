import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:melopego/core/database/app_database.dart';
import 'package:melopego/features/documents/data/documents_store.dart';
import 'package:melopego/features/documents/domain/document_record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  if (!const bool.fromEnvironment('MELOPEGO_MEASURE_DOCUMENTS')) return;

  testWidgets('Mide guardado y lectura con 1, 10 y 100 documentos', (
    tester,
  ) async {
    final databasePath =
        'document_measure_${DateTime.now().microsecondsSinceEpoch}.db';
    Future<Database> open() => openAppDatabase(path: databasePath);
    final store = DocumentsStore(openDatabase: open);
    final directory = await getTemporaryDirectory();
    final image = File('${directory.path}/document-measurement.png');
    await image.writeAsBytes(
      base64Decode(
        'iVBORw0KGgoAAAANSUhEUgAAACAAAAAYCAIAAAAUMWhjAAAAJklEQVR4nGPM8t3HQEvARFPTRy0YtWDUglELRi0YtWDUglELqAYAIOQBpeGyerwAAAAASUVORK5CYII=',
      ),
    );
    addTearDown(() async {
      final remaining = await store.documents;
      for (final document in remaining) {
        await store.delete(document.id!);
      }
      store.dispose();
      final db = await open();
      await db.close();
      await deleteDatabase(databasePath);
      if (await image.exists()) await image.delete();
    });

    for (final count in [1, 10, 100]) {
      final saveWatch = Stopwatch()..start();
      for (var index = 0; index < count; index++) {
        await store.save(
          DocumentRecord(
            type: DocumentType.personal,
            alias: 'Documento ficticio ${index + 1}',
          ),
          newFiles: [image],
          removedPaths: const {},
        );
      }
      saveWatch.stop();
      store.refresh();
      final readWatch = Stopwatch()..start();
      final documents = await store.documents;
      readWatch.stop();
      expect(documents, hasLength(count));
      // Intentionally report timings rather than enforce device-specific limits.
      // ignore: avoid_print
      print(
        'DOCUMENTS_MEASUREMENT count=$count save_ms=${saveWatch.elapsedMilliseconds} read_ms=${readWatch.elapsedMilliseconds}',
      );
      for (final document in documents) {
        await store.delete(document.id!);
      }
    }
  });
}
