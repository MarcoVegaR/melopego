import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../addresses/data/address_cards_store.dart';
import '../../cards/data/bank_cards_store.dart';
import '../../documents/data/documents_store.dart';
import '../../records/data/additional_cards_store.dart';
import '../../records/presentation/saved_records_content.dart';
import '../../records/presentation/searchable_records.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.bankCards,
    required this.addressCards,
    required this.additionalCards,
    required this.search,
    required this.documents,
  });

  final BankCardsStore bankCards;
  final AddressCardsStore addressCards;
  final AdditionalCardsStore additionalCards;
  final RecordSearchState search;
  final DocumentsStore documents;

  @override
  Widget build(BuildContext context) {
    return SavedRecordsContent(
      bankCards: bankCards,
      addressCards: addressCards,
      additionalCards: additionalCards,
      documents: documents,
      frame: (body, hasRecords) => LayoutBuilder(
        builder: (context, _) => Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: false,
            title: Row(
              children: [
                Image.asset(
                  'assets/branding/melopego.png',
                  width: 36,
                  height: 36,
                  excludeFromSemantics: true,
                ),
                const SizedBox(width: 8),
                const Flexible(
                  child: Text('MeloPego', overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
            actions: [
              if (hasRecords && View.of(context).viewInsets.bottom == 0)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 8),
                  child: Tooltip(
                    message: 'Nuevo registro',
                    child: TextButton.icon(
                      onPressed: () => context.go('/records/new'),
                      icon: const Icon(Icons.add, size: 18),
                      label: const Text('Nuevo'),
                    ),
                  ),
                ),
            ],
          ),
          body: body,
        ),
      ),
      builder: (cards) => SearchableRecords(
        documents: documents,
        records: cards,
        search: search,
        empty: _buildEmpty(context),
      ),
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
