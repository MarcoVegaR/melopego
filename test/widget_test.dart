import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:melopego/app/app.dart';

void main() {
  testWidgets('Inicio muestra la identidad y los cuatro destinos', (
    tester,
  ) async {
    await tester.pumpWidget(const MeloPegoApp());
    await tester.pumpAndSettle();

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
    await tester.pumpWidget(const MeloPegoApp());
    await tester.pumpAndSettle();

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
    await tester.pumpWidget(const MeloPegoApp());
    await tester.pumpAndSettle();

    GoRouter.of(tester.element(find.byType(NavigationBar))).go('/desconocida');
    await tester.pumpAndSettle();
    expect(find.text('Página no encontrada'), findsOneWidget);

    await tester.tap(find.text('Volver al inicio'));
    await tester.pumpAndSettle();
    expect(find.text('Crear primer registro'), findsOneWidget);
  });

  testWidgets('El selector lista seis plantillas pendientes y permite volver', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(420, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MeloPegoApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Crear primer registro'));
    await tester.pumpAndSettle();
    expect(find.text('Nuevo registro'), findsOneWidget);
    expect(find.text('¿Qué deseas guardar?'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.textContaining('Próximamente'), findsNWidgets(6));
    expect(find.text('Datos bancarios'), findsOneWidget);
    expect(find.text('Pago Móvil'), findsNothing);
    expect(find.text('Cuenta bancaria'), findsNothing);
    expect(
      find.textContaining('Transferencias bancarias y Pago Móvil.'),
      findsOneWidget,
    );
    expect(
      tester.widgetList<ListTile>(find.byType(ListTile)).map((tile) {
        expect(tile.enabled, isFalse);
        return (tile.title! as Text).data;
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
  });

  testWidgets('Inicio y el selector se desplazan con texto ampliado', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(320, 480));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(const MeloPegoApp());
    await tester.pumpAndSettle();

    final create = find.text('Crear primer registro');
    await tester.ensureVisible(create);
    await tester.pumpAndSettle();
    await tester.tap(create);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Comprobante'), 180);
    expect(find.text('Comprobante').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
