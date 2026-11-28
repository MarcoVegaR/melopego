import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/cards/presentation/cards_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/receipts/presentation/receipts_screen.dart';
import '../features/records/presentation/template_selection_screen.dart';
import '../features/settings/presentation/settings_screen.dart';

const _destinations = [
  (path: '/', label: 'Inicio', title: 'MeloPego', icon: Icons.home_outlined),
  (
    path: '/cards',
    label: 'Tarjetas',
    title: 'Tarjetas',
    icon: Icons.credit_card,
  ),
  (
    path: '/receipts',
    label: 'Comprobantes',
    title: 'Comprobantes',
    icon: Icons.receipt_long_outlined,
  ),
  (
    path: '/settings',
    label: 'Ajustes',
    title: 'Ajustes',
    icon: Icons.settings_outlined,
  ),
];

GoRouter createRouter() {
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          final selectedIndex = _destinations.indexWhere(
            (destination) => destination.path == state.uri.path,
          );
          final index = selectedIndex < 0 ? 0 : selectedIndex;

          return Scaffold(
            appBar: AppBar(
              automaticallyImplyLeading: false,
              title: Row(
                children: [
                  if (index == 0) ...[
                    Image.asset(
                      'assets/branding/melopego.png',
                      width: 40,
                      height: 40,
                      excludeFromSemantics: true,
                    ),
                    const SizedBox(width: 8),
                  ],
                  Flexible(
                    child: Text(
                      _destinations[index].title,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
            body: child,
            bottomNavigationBar: NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (index) {
                context.go(_destinations[index].path);
              },
              destinations: [
                for (final destination in _destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    label: destination.label,
                  ),
              ],
            ),
          );
        },
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) =>
                NoTransitionPage(key: state.pageKey, child: const HomeScreen()),
            // Inicio queda debajo del destino activo para el botón Atrás.
            routes: [
              GoRoute(
                path: 'records/new',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const TemplateSelectionScreen(),
              ),
              GoRoute(
                path: 'cards',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const CardsScreen(),
                ),
              ),
              GoRoute(
                path: 'receipts',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const ReceiptsScreen(),
                ),
              ),
              GoRoute(
                path: 'settings',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const SettingsScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(title: const Text('Página no encontrada')),
      body: Center(
        child: FilledButton(
          onPressed: () => context.go('/'),
          child: const Text('Volver al inicio'),
        ),
      ),
    ),
  );
}
