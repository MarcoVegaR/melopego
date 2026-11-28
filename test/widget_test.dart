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
    expect(find.text('Todavía no hay información registrada.'), findsOneWidget);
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
    expect(find.text('Todavía no hay información registrada.'), findsOneWidget);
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
    expect(find.text('Todavía no hay información registrada.'), findsOneWidget);
  });
}
