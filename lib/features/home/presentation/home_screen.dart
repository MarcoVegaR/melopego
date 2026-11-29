import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../addresses/data/address_cards_store.dart';
import '../../cards/data/bank_cards_store.dart';
import '../../records/data/additional_cards_store.dart';
import '../../records/domain/saved_record.dart';
import '../../records/presentation/saved_records_content.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.bankCards,
    required this.addressCards,
    required this.additionalCards,
  });

  final BankCardsStore bankCards;
  final AddressCardsStore addressCards;
  final AdditionalCardsStore additionalCards;

  @override
  Widget build(BuildContext context) {
    return SavedRecordsContent(
      bankCards: bankCards,
      addressCards: addressCards,
      additionalCards: additionalCards,
      builder: (cards) =>
          cards.isEmpty ? _buildEmpty(context) : _HomeWithCards(cards: cards),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 360),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const _OrganizedCards(),
                      const SizedBox(height: 28),
                      Text(
                        'Tus datos, siempre a mano',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Guarda tu información frecuente y compártela en segundos.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        onPressed: () => context.go('/records/new'),
                        icon: const Icon(Icons.add),
                        label: const Text('Crear primer registro'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HomeWithCards extends StatelessWidget {
  const _HomeWithCards({required this.cards});

  final List<SavedRecord> cards;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final favorites = cards.where((card) => card.isFavorite).toList();
    final otherCards = cards.where((card) => !card.isFavorite).toList();
    final items = <Object>[
      if (favorites.isNotEmpty) ...['Favoritos', ...favorites],
      if (otherCards.isNotEmpty) ...['Mis registros', ...otherCards],
    ];
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/records/new'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Nuevo registro'),
      ),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          itemCount: items.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final item = items[index];
            if (item is String) {
              return Semantics(
                header: true,
                child: Text(item, style: theme.textTheme.headlineSmall),
              );
            }
            final card = item as SavedRecord;
            return SavedRecordTile(
              key: ValueKey(card.identity),
              record: card,
              onTap: () => context.go(card.path),
            );
          },
        ),
      ),
    );
  }
}

class _OrganizedCards extends StatelessWidget {
  const _OrganizedCards();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    const radius = BorderRadius.all(Radius.circular(16));

    return SizedBox(
      width: 132,
      height: 100,
      child: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 16,
            bottom: 16,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: radius,
                border: Border.all(color: colors.outlineVariant),
              ),
            ),
          ),
          Positioned(
            top: 16,
            left: 16,
            right: 0,
            bottom: 0,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: radius,
              ),
              child: Icon(
                Icons.snippet_folder_outlined,
                size: 36,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
