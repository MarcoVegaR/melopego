import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/records_read.dart';
import '../data/bank_cards_store.dart';
import '../domain/bank_card.dart';

class BankCardsContent extends StatelessWidget {
  const BankCardsContent({
    super.key,
    required this.store,
    required this.builder,
  });

  final BankCardsStore store;
  final Widget Function(List<BankCard>) builder;

  @override
  Widget build(BuildContext context) {
    return RecordsRead<BankCard>(
      listenable: store,
      read: () => store.cards,
      builder: (context, snapshot) {
        final finished = readFinished(snapshot);
        if (snapshot.data case final cards? when finished || cards.isNotEmpty) {
          return builder(cards);
        }
        if (finished && snapshot.hasError) {
          return RecordReadFailure(retry: store.refresh);
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
