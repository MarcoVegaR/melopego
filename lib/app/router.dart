import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/addresses/data/address_cards_store.dart';
import '../features/addresses/presentation/address_card_form.dart';
import '../features/addresses/presentation/address_card_screen.dart';
import '../features/billing/presentation/billing_card_form.dart';
import '../features/cards/data/bank_cards_store.dart';
import '../features/cards/presentation/bank_card_form.dart';
import '../features/cards/presentation/bank_card_screen.dart';
import '../features/cards/presentation/cards_screen.dart';
import '../features/categories/presentation/categories_screen.dart';
import '../features/documents/data/documents_store.dart';
import '../features/documents/presentation/documents_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/payments/presentation/payment_card_form.dart';
import '../features/records/data/additional_cards_store.dart';
import '../features/records/domain/additional_card.dart';
import '../features/records/presentation/additional_card_screen.dart';
import '../features/records/presentation/searchable_records.dart';
import '../features/records/presentation/template_selection_screen.dart';
import '../features/settings/presentation/settings_screen.dart';
import '../features/settings/presentation/privacy_policy_screen.dart';
import '../features/texts/presentation/text_card_form.dart';

const _destinations = [
  (
    path: '/',
    label: 'Inicio',
    title: 'MeloPego',
    icon: Icons.home_outlined,
    selectedIcon: Icons.home_rounded,
  ),
  (
    path: '/cards',
    label: 'Tarjetas',
    title: 'Tarjetas',
    icon: Icons.credit_card_outlined,
    selectedIcon: Icons.credit_card_rounded,
  ),
  (
    path: '/documents',
    label: 'Documentos',
    title: 'Documentos',
    icon: Icons.description_outlined,
    selectedIcon: Icons.description_rounded,
  ),
  (
    path: '/settings',
    label: 'Ajustes',
    title: 'Ajustes',
    icon: Icons.settings_outlined,
    selectedIcon: Icons.settings_rounded,
  ),
];

GoRouter createRouter(
  BankCardsStore bankCards,
  AddressCardsStore addressCards,
  AdditionalCardsStore additionalCards, {
  required RecordSearchState homeSearch,
  required RecordSearchState cardsSearch,
  required DocumentsStore documents,
}) {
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
            appBar: index == 0
                ? null
                : AppBar(
                    automaticallyImplyLeading: false,
                    title: Text(_destinations[index].title),
                  ),
            body: child,
            bottomNavigationBar: DecoratedBox(
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: index,
                onDestinationSelected: (index) {
                  context.go(_destinations[index].path);
                },
                destinations: [
                  for (final destination in _destinations)
                    NavigationDestination(
                      icon: Icon(destination.icon),
                      selectedIcon: Icon(destination.selectedIcon),
                      label: destination.label,
                    ),
                ],
              ),
            ),
          );
        },
        routes: [
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => NoTransitionPage(
              key: state.pageKey,
              child: HomeScreen(
                search: homeSearch,
                bankCards: bankCards,
                addressCards: addressCards,
                additionalCards: additionalCards,
                documents: documents,
              ),
            ),
            // Inicio queda debajo del destino activo para el botón Atrás.
            routes: [
              GoRoute(
                path: 'records/new',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => TemplateSelectionScreen(
                  fromCards: state.uri.queryParameters['from'] == 'cards',
                ),
                routes: [
                  GoRoute(
                    path: 'bank-details',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => BankCardForm(
                      store: bankCards,
                      fromCards: state.uri.queryParameters['from'] == 'cards',
                      returnToSelector:
                          state.uri.queryParameters['return'] == 'selector',
                    ),
                  ),
                  GoRoute(
                    path: 'address',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => AddressCardForm(
                      store: addressCards,
                      returnToSelector:
                          state.uri.queryParameters['return'] == 'selector',
                    ),
                  ),
                  for (final kind in AdditionalCardKind.values)
                    GoRoute(
                      path: kind.template,
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (context, state) {
                        final returnToSelector =
                            state.uri.queryParameters['return'] == 'selector';
                        return switch (kind) {
                          AdditionalCardKind.billing => BillingCardForm(
                            store: additionalCards,
                            returnToSelector: returnToSelector,
                          ),
                          AdditionalCardKind.text => TextCardForm(
                            store: additionalCards,
                            returnToSelector: returnToSelector,
                          ),
                          AdditionalCardKind.payment => PaymentCardForm(
                            store: additionalCards,
                            returnToSelector: returnToSelector,
                          ),
                        };
                      },
                    ),
                ],
              ),
              GoRoute(
                path: 'cards',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: CardsScreen(
                    search: cardsSearch,
                    bankCards: bankCards,
                    addressCards: addressCards,
                    additionalCards: additionalCards,
                    documents: documents,
                  ),
                ),
              ),
              // From Inicio, the canonical detail sits above Inicio. Tarjetas
              // pushes the same detail above its current navigation stack.
              GoRoute(
                path: 'cards/:id',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => BankCardScreen(
                  store: bankCards,
                  id: int.tryParse(state.pathParameters['id']!),
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => BankCardScreen(
                      store: bankCards,
                      id: int.tryParse(state.pathParameters['id']!),
                      editing: true,
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'addresses/:id',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => AddressCardScreen(
                  store: addressCards,
                  id: int.tryParse(state.pathParameters['id']!),
                ),
                routes: [
                  GoRoute(
                    path: 'edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => AddressCardScreen(
                      store: addressCards,
                      id: int.tryParse(state.pathParameters['id']!),
                      editing: true,
                    ),
                  ),
                ],
              ),
              for (final kind in AdditionalCardKind.values)
                GoRoute(
                  path: '${kind.path.substring(1)}/:id',
                  parentNavigatorKey: rootNavigatorKey,
                  builder: (context, state) => AdditionalCardScreen(
                    store: additionalCards,
                    kind: kind,
                    id: int.tryParse(state.pathParameters['id']!),
                  ),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      parentNavigatorKey: rootNavigatorKey,
                      builder: (context, state) => AdditionalCardScreen(
                        store: additionalCards,
                        kind: kind,
                        id: int.tryParse(state.pathParameters['id']!),
                        editing: true,
                      ),
                    ),
                  ],
                ),
              GoRoute(
                path: 'documents',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: DocumentsScreen(store: documents),
                ),
                routes: [
                  GoRoute(
                    path: 'new',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => DocumentForm(
                      store: documents,
                      returnToSelector:
                          state.uri.queryParameters['return'] == 'selector',
                    ),
                  ),
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => DocumentScreen(
                      store: documents,
                      id: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                  GoRoute(
                    path: ':id/edit',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => DocumentForm(
                      store: documents,
                      id: int.parse(state.pathParameters['id']!),
                    ),
                  ),
                ],
              ),
              GoRoute(
                path: 'settings',
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const SettingsScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'categories',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const CategoriesScreen(),
                  ),
                  GoRoute(
                    path: 'privacy',
                    parentNavigatorKey: rootNavigatorKey,
                    builder: (context, state) => const PrivacyPolicyScreen(),
                  ),
                ],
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
