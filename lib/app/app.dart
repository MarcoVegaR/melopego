import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/addresses/data/address_cards_store.dart';
import '../features/cards/data/bank_cards_store.dart';
import '../features/records/data/additional_cards_store.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class MeloPegoApp extends StatefulWidget {
  const MeloPegoApp({
    super.key,
    this.bankCards,
    this.addressCards,
    this.additionalCards,
  });

  final BankCardsStore? bankCards;
  final AddressCardsStore? addressCards;
  final AdditionalCardsStore? additionalCards;

  @override
  State<MeloPegoApp> createState() => _MeloPegoAppState();
}

class _MeloPegoAppState extends State<MeloPegoApp> {
  late final _bankCards = widget.bankCards ?? BankCardsStore();
  late final _addressCards = widget.addressCards ?? AddressCardsStore();
  late final _additionalCards =
      widget.additionalCards ?? AdditionalCardsStore();
  late final GoRouter _router = createRouter(
    _bankCards,
    _addressCards,
    _additionalCards,
  );

  @override
  void dispose() {
    _router.dispose();
    if (widget.bankCards == null) _bankCards.dispose();
    if (widget.addressCards == null) _addressCards.dispose();
    if (widget.additionalCards == null) _additionalCards.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MeloPego',
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      supportedLocales: const [Locale('es')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      routerConfig: _router,
    );
  }
}
