import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/empty_state.dart';
import '../../addresses/data/address_cards_store.dart';
import '../../documents/data/documents_store.dart';
import '../../records/data/additional_cards_store.dart';
import '../../records/presentation/saved_records_content.dart';
import '../../records/presentation/searchable_records.dart';
import '../data/bank_cards_store.dart';

class CardsScreen extends StatelessWidget {
  const CardsScreen({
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
    final add = FilledButton.icon(
      onPressed: () async {
        FocusManager.instance.primaryFocus?.unfocus();
        final detail = await context.push<String>('/records/new?from=cards');
        if (context.mounted && detail != null) context.push(detail);
      },
      icon: const Icon(Icons.add),
      label: const Text('Nuevo registro'),
    );
    return SavedRecordsContent(
      bankCards: bankCards,
      addressCards: addressCards,
      additionalCards: additionalCards,
      documents: documents,
      builder: (cards) => SearchableRecords(
        documents: documents,
        records: cards,
        search: search,
        createAction: add,
        empty: EmptyState(
          icon: Icons.credit_card,
          title: 'Aún no hay registros',
          description: 'Aquí verás las tarjetas y los documentos que guardes.',
          action: add,
        ),
      ),
    );
  }
}
