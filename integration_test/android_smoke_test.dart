import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melopego/core/database/app_database.dart';
import 'package:melopego/main.dart' as app;
import 'package:sqflite/sqflite.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('MeloPego inicia y navega en Android', (tester) async {
    app.main();
    await tester.pumpAndSettle();

    expect(find.text('MeloPego'), findsOneWidget);
    expect(find.text('Todavía no hay información registrada.'), findsOneWidget);
    final bar = find.byType(NavigationBar);
    for (final (index, label, text) in [
      (1, 'Tarjetas', 'Aún no hay tarjetas'),
      (2, 'Comprobantes', 'Aún no hay comprobantes'),
      (3, 'Ajustes', 'MeloPego'),
      (0, 'Inicio', 'Todavía no hay información registrada.'),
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
    final path = 'smoke_${DateTime.now().microsecondsSinceEpoch}.db';
    addTearDown(() async {
      await deleteDatabase(path);
      expect(await databaseExists(path), isFalse);
    });

    final db = await openAppDatabase(path: path);
    try {
      expect(await db.getVersion(), 1);
      await db.execute('CREATE TABLE probe (value TEXT NOT NULL)');
      await db.insert('probe', {'value': 'dato ficticio'});
    } finally {
      await db.close();
    }

    final reopened = await openAppDatabase(path: path);
    try {
      expect(await reopened.query('probe'), [
        {'value': 'dato ficticio'},
      ]);
    } finally {
      await reopened.close();
    }
  });
}
