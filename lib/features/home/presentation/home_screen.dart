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
      frame: (body, _) => Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              const ExcludeSemantics(child: _BrandMark()),
              const SizedBox(width: 10),
              const Flexible(
                child: Text('MeloPego', overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
        body: body,
      ),
      builder: (cards) => SearchableRecords(
        home: true,
        createAction: FilledButton.icon(
          onPressed: () => context.go('/records/new'),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Nuevo registro'),
        ),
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

    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 360),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const _EmptyCardsArt(),
                    const SizedBox(height: 28),
                    Text(
                      'Tus datos, siempre a mano',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Guarda datos de Pago Móvil, direcciones o textos para copiarlos y compartirlos cuando los necesites.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton.icon(
                        onPressed: () => context.go('/records/new'),
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Crear primer registro'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandMark extends StatelessWidget {
  const _BrandMark();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(
        Icons.snippet_folder_outlined,
        size: 20,
        color: colors.onPrimaryContainer,
      ),
    );
  }
}

class _EmptyCardsArt extends StatelessWidget {
  const _EmptyCardsArt();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final cardShape = BoxDecoration(
      color: colors.surface,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: colors.outlineVariant),
    );
    return ExcludeSemantics(
      child: SizedBox(
        width: 212,
        height: 156,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              left: 24,
              top: 18,
              child: Transform.rotate(angle: -0.12, child: _card(cardShape)),
            ),
            Positioned(
              right: 24,
              top: 18,
              child: Transform.rotate(angle: 0.12, child: _card(cardShape)),
            ),
            Container(
              width: 112,
              height: 112,
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                borderRadius: BorderRadius.circular(32),
              ),
              child: Icon(
                Icons.snippet_folder_outlined,
                size: 50,
                color: colors.onPrimaryContainer,
              ),
            ),
            Positioned(
              right: 28,
              bottom: 10,
              child: Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: colors.surface,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.outlineVariant),
                ),
                child: Icon(
                  Icons.content_copy_rounded,
                  size: 16,
                  color: colors.primary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BoxDecoration decoration) =>
      Container(width: 104, height: 104, decoration: decoration);
}
