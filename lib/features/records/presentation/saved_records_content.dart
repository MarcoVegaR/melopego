import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/records_read.dart';
import '../../addresses/data/address_cards_store.dart';
import '../../addresses/domain/address_card.dart';
import '../../cards/data/bank_cards_store.dart';
import '../../cards/domain/bank_card.dart';
import '../../cards/presentation/bank_card_list_item.dart';
import '../../documents/data/documents_store.dart';
import '../../documents/domain/document_record.dart' as import_document;
import '../../documents/presentation/document_actions.dart';
import '../../payments/domain/payment_card.dart';
import '../../texts/domain/text_card.dart';
import '../data/additional_cards_store.dart';
import '../domain/additional_card.dart';
import '../domain/saved_record.dart';
import 'additional_card_screen.dart';
import 'record_list_tile.dart';

class SavedRecordsContent extends StatelessWidget {
  const SavedRecordsContent({
    super.key,
    required this.bankCards,
    required this.addressCards,
    required this.additionalCards,
    required this.documents,
    required this.builder,
    this.frame,
  });

  final BankCardsStore bankCards;
  final AddressCardsStore addressCards;
  final AdditionalCardsStore additionalCards;
  final DocumentsStore documents;
  final Widget Function(List<SavedRecord>) builder;
  final Widget Function(Widget body, bool hasRecords)? frame;

  Widget _frame(Widget body, {bool hasRecords = false}) =>
      frame?.call(body, hasRecords) ?? body;

  @override
  Widget build(BuildContext context) => RecordsRead<BankCard>(
    listenable: bankCards,
    read: () => bankCards.cards,
    builder: (context, banks) => RecordsRead<AddressCard>(
      listenable: addressCards,
      read: () => addressCards.cards,
      builder: (context, addresses) => RecordsRead<AdditionalCard>(
        listenable: additionalCards,
        read: () => additionalCards.cards,
        builder: (context, additional) => RecordsRead(
          listenable: documents,
          read: () => documents.documents,
          builder: (context, documentSnapshot) {
            final bankError = readFinished(banks) && banks.hasError;
            final addressError = readFinished(addresses) && addresses.hasError;
            final additionalError =
                readFinished(additional) && additional.hasError;
            final documentsError =
                readFinished(documentSnapshot) && documentSnapshot.hasError;
            if (bankError ||
                addressError ||
                additionalError ||
                documentsError) {
              return _frame(
                RecordReadFailure(
                  retry: () {
                    if (bankError) bankCards.refresh();
                    if (addressError) addressCards.refresh();
                    if (additionalError) additionalCards.refresh();
                    if (documentsError) documents.refresh();
                  },
                ),
              );
            }
            if ((
                  banks.data,
                  addresses.data,
                  additional.data,
                  documentSnapshot.data,
                )
                case (
                  final bankData?,
                  final addressData?,
                  final additionalData?,
                  final documentData?,
                )) {
              final records = SavedRecord.combine(
                bankData,
                addressData,
                additionalData,
                documentData,
              );
              if (records.isNotEmpty ||
                  (readFinished(banks) &&
                      readFinished(addresses) &&
                      readFinished(additional) &&
                      readFinished(documentSnapshot))) {
                return _frame(builder(records), hasRecords: records.isNotEmpty);
              }
            }
            return _frame(const Center(child: CircularProgressIndicator()));
          },
        ),
      ),
    ),
  );
}

class SavedRecordTile extends StatelessWidget {
  const SavedRecordTile({
    super.key,
    required this.record,
    required this.onTap,
    required this.documents,
  });

  final SavedRecord record;
  final VoidCallback onTap;
  final DocumentsStore documents;

  @override
  Widget build(BuildContext context) => switch (record) {
    SavedBank(:final card) => BankCardListItem(card: card, onTap: onTap),
    SavedAddress(:final card) => RecordListTile(
      record: record,
      icon: Icons.place_outlined,
      title: card.title,
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (card.alias != null && card.address != null)
            Text(card.address!, maxLines: 2, overflow: TextOverflow.ellipsis),
          Text(
            card.locationUrl == null ? 'Dirección' : 'Dirección · Con enlace',
          ),
        ],
      ),
      fullText: () => card.formattedText,
      onTap: onTap,
    ),
    SavedAdditional(:final card) => RecordListTile(
      record: record,
      icon: additionalCardIcon(card),
      logoAsset: card is PaymentCard ? card.method.logoAsset : null,
      title: card.title,
      subtitle: card is TextCard
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Texto libre'),
                if (card.listExcerpt case final excerpt?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border(
                          left: BorderSide(
                            color: Theme.of(context).colorScheme.primary,
                            width: 2,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: Text(
                          excerpt,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ),
              ],
            )
          : Text(
              switch (card) {
                PaymentCard(:final methodName, :final holder) =>
                  holder != null && card.alias != null
                      ? '$methodName · $holder'
                      : methodName,
                _ => card.kind.label,
              },
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
      fullText: () => card.formattedText,
      onTap: onTap,
      isFreeText: card is TextCard,
    ),
    SavedDocument(:final document) => DocumentListTile(
      store: documents,
      document: document,
      onTap: onTap,
    ),
  };
}

class DocumentListTile extends StatefulWidget {
  const DocumentListTile({
    super.key,
    required this.document,
    required this.store,
    required this.onTap,
  });

  final import_document.DocumentRecord document;
  final DocumentsStore store;
  final VoidCallback onTap;

  @override
  State<DocumentListTile> createState() => _DocumentListTileState();
}

class _DocumentListTileState extends State<DocumentListTile> {
  late Future<bool> _available = widget.store.filesAvailable(
    widget.document.files,
  );

  @override
  void didUpdateWidget(DocumentListTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.document != oldWidget.document ||
        widget.store != oldWidget.store) {
      _available = widget.store.filesAvailable(widget.document.files);
    }
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<bool>(
    future: _available,
    builder: (context, snapshot) {
      final document = widget.document;
      final missing =
          snapshot.connectionState == ConnectionState.done &&
          snapshot.data != true;
      final localizations = MaterialLocalizations.of(context);
      final amountParts = document.amount?.split('.');
      final whole = amountParts == null
          ? null
          : int.tryParse(amountParts.first);
      final amount = whole == null
          ? document.amount
          : [
              localizations.formatDecimal(whole),
              if (amountParts!.length == 2) amountParts.last,
            ].join(',');
      final contextLine = [
        if (document.alias != null)
          document.type == import_document.DocumentType.receipt
              ? 'Comprobante de pago'
              : 'Documento personal',
        if (document.documentDate case final date?)
          localizations.formatCompactDate(date),
      ].join(' · ');
      return RecordListTile(
        record: SavedDocument(document),
        icon: document.type == import_document.DocumentType.receipt
            ? Icons.receipt_long_outlined
            : Icons.badge_outlined,
        title: document.title,
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (contextLine.isNotEmpty) Text(contextLine),
            Text(
              [
                if (amount != null)
                  '$amount ${document.currency?.code ?? ''}'.trimRight(),
                if (missing)
                  document.files.length > 1
                      ? 'Faltan archivos'
                      : 'Archivo no disponible'
                else
                  '${document.files.length} ${document.files.length == 1 ? 'archivo' : 'archivos'}',
              ].join(' · '),
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: missing
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        fileActions: snapshot.connectionState != ConnectionState.done || missing
            ? null
            : Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context)
                        .colorScheme
                        .onSurfaceVariant,
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  onPressed: () =>
                      shareDocumentFiles(context, widget.store, document.files),
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: Text(
                    document.files.length == 1
                        ? 'Compartir archivo'
                        : 'Compartir archivos',
                  ),
                ),
              ),
        onTap: widget.onTap,
      );
    },
  );
}
