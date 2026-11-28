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
    expect(find.text('Tus datos, siempre a mano'), findsOneWidget);
    await tester.tap(find.text('Crear primer registro'));
    await tester.pumpAndSettle();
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
