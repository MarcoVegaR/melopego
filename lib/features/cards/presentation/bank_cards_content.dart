import 'package:material_ui/material_ui.dart';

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
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) => FutureBuilder(
        future: store.cards,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: TextButton(
                onPressed: store.refresh,
                child: const Text('No se cargaron las tarjetas. Reintentar'),
              ),
            );
          }
          if (snapshot.data case final cards?) return builder(cards);
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
