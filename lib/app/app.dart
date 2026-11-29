import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../features/addresses/data/address_cards_store.dart';
import '../features/cards/data/bank_cards_store.dart';
import '../features/categories/data/organization_store.dart';
import '../features/categories/presentation/organization_scope.dart';
import '../features/documents/data/documents_store.dart';
import '../features/records/data/additional_cards_store.dart';
import '../features/records/domain/saved_record.dart';
import '../features/records/presentation/searchable_records.dart';
import 'router.dart';
import 'theme/app_theme.dart';

class MeloPegoApp extends StatefulWidget {
  const MeloPegoApp({
    super.key,
    this.bankCards,
    this.addressCards,
    this.additionalCards,
    this.organization,
    this.documents,
  });

  final BankCardsStore? bankCards;
  final AddressCardsStore? addressCards;
  final AdditionalCardsStore? additionalCards;
  final OrganizationStore? organization;
  final DocumentsStore? documents;

  @override
  State<MeloPegoApp> createState() => _MeloPegoAppState();
}

class _MeloPegoAppState extends State<MeloPegoApp> {
  late final _bankCards = widget.bankCards ?? BankCardsStore();
  late final _addressCards = widget.addressCards ?? AddressCardsStore();
  late final _additionalCards =
      widget.additionalCards ?? AdditionalCardsStore();
  late final _organization = widget.organization ?? OrganizationStore();
  late final _documents = widget.documents ?? DocumentsStore();
  final _homeSearch = RecordSearchState();
  final _cardsSearch = RecordSearchState();
  late final _recordStores = Listenable.merge([
    _bankCards,
    _addressCards,
    _additionalCards,
    _documents,
  ]);
  late final GoRouter _router = createRouter(
    _bankCards,
    _addressCards,
    _additionalCards,
    homeSearch: _homeSearch,
    cardsSearch: _cardsSearch,
    documents: _documents,
  );

  @override
  void initState() {
    super.initState();
    _recordStores.addListener(_organization.refresh);
  }

  void _refreshRecords(RecordKind? kind) {
    switch (kind) {
      case RecordKind.bank:
        _bankCards.refresh();
      case RecordKind.address:
        _addressCards.refresh();
      case RecordKind.billing || RecordKind.text || RecordKind.payment:
        _additionalCards.refresh();
      case RecordKind.document:
        _documents.refresh();
      case null:
        _bankCards.refresh();
        _addressCards.refresh();
        _additionalCards.refresh();
        _documents.refresh();
    }
  }

  @override
  void dispose() {
    _router.dispose();
    _homeSearch.dispose();
    _cardsSearch.dispose();
    if (widget.documents == null) _documents.dispose();
    _recordStores.removeListener(_organization.refresh);
    if (widget.organization == null) _organization.dispose();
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
      builder: (context, child) => OrganizationScope(
        store: _organization,
        refreshRecords: _refreshRecords,
        child: child!,
      ),
    );
  }
}
