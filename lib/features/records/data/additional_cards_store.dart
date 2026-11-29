import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../billing/domain/billing_card.dart';
import '../../categories/domain/category.dart';
import '../../payments/domain/payment_card.dart';
import '../../texts/domain/text_card.dart';
import '../domain/additional_card.dart';

class AdditionalCardsStore extends ChangeNotifier {
  AdditionalCardsStore({Future<Database> Function()? openDatabase})
    : _openDatabase = openDatabase ?? openAppDatabase;

  final Future<Database> Function() _openDatabase;
  Future<List<AdditionalCard>>? _cards;

  Future<List<AdditionalCard>> get cards => _cards ??= _read();

  String _table(AdditionalCardKind kind) => '${kind.template}_cards';

  Future<List<AdditionalCard>> _read() async {
    final db = await _openDatabase();
    final groups = await Future.wait([
      for (final kind in AdditionalCardKind.values) db.query(_table(kind)),
    ]);
    return [
      for (final (index, rows) in groups.indexed)
        for (final row in rows)
          cardFromRow(AdditionalCardKind.values[index], row),
    ];
  }

  Future<int> save(AdditionalCard card, {CategoryChoice? category}) async {
    final db = await _openDatabase();
    final now = DateTime.now().millisecondsSinceEpoch;
    final table = _table(card.kind);
    final values = {
      ...cardColumns(card),
      if (category != null) 'category_id': category.id,
      'updated_at': now,
    };
    final int id;
    if (card.id case final existingId?) {
      final count = await db.update(
        table,
        values,
        where: 'id = ?',
        whereArgs: [existingId],
      );
      if (count == 0) throw StateError('Card not found');
      id = existingId;
    } else {
      id = await db.insert(table, {...values, 'created_at': now});
    }
    refresh();
    return id;
  }

  Future<void> delete(AdditionalCardKind kind, int id) async {
    final db = await _openDatabase();
    await db.delete(_table(kind), where: 'id = ?', whereArgs: [id]);
    refresh();
  }

  void refresh() {
    _cards = null;
    if (hasListeners) notifyListeners();
  }

  @visibleForTesting
  static Map<String, Object?> cardColumns(AdditionalCard card) => {
    'alias': card.alias,
    ...switch (card) {
      BillingCard() => {
        'name': card.name,
        'document_kind': card.documentKind.name,
        'document_number': card.documentNumber,
        'fiscal_address': card.fiscalAddress,
        'phone': card.phone,
        'email': card.email,
      },
      TextCard() => {'content': card.content},
      PaymentCard() => {
        'payment_method': card.method.name,
        'holder': card.holder,
        'email': card.email,
        'phone': card.phone,
        'binance_uid': card.binanceUid,
        'payment_url': card.paymentUrl,
        'custom_name': card.customName,
        'custom_details': card.customDetails,
      },
      _ => throw ArgumentError('Unsupported card type'),
    },
  };

  @visibleForTesting
  static AdditionalCard cardFromRow(
    AdditionalCardKind kind,
    Map<String, Object?> row,
  ) {
    final id = row['id'] as int;
    final alias = row['alias'] as String?;
    final categoryId = row['category_id'] as int?;
    final isFavorite = row['is_favorite'] == 1;
    final createdAt = DateTime.fromMillisecondsSinceEpoch(
      row['created_at'] as int,
    );
    final updatedAt = DateTime.fromMillisecondsSinceEpoch(
      row['updated_at'] as int,
    );
    return switch (kind) {
      AdditionalCardKind.billing => BillingCard(
        id: id,
        categoryId: categoryId,
        isFavorite: isFavorite,
        alias: alias,
        createdAt: createdAt,
        updatedAt: updatedAt,
        name: row['name'] as String,
        documentKind: BillingDocumentKind.values.byName(
          row['document_kind'] as String,
        ),
        documentNumber: row['document_number'] as String,
        fiscalAddress: row['fiscal_address'] as String?,
        phone: row['phone'] as String?,
        email: row['email'] as String?,
      ),
      AdditionalCardKind.text => TextCard(
        id: id,
        categoryId: categoryId,
        isFavorite: isFavorite,
        alias: alias,
        createdAt: createdAt,
        updatedAt: updatedAt,
        content: row['content'] as String,
      ),
      AdditionalCardKind.payment => PaymentCard(
        id: id,
        categoryId: categoryId,
        isFavorite: isFavorite,
        alias: alias,
        createdAt: createdAt,
        updatedAt: updatedAt,
        method: PaymentMethod.values.byName(row['payment_method'] as String),
        holder: row['holder'] as String?,
        email: row['email'] as String?,
        phone: row['phone'] as String?,
        binanceUid: row['binance_uid'] as String?,
        paymentUrl: row['payment_url'] as String?,
        customName: row['custom_name'] as String?,
        customDetails: row['custom_details'] as String?,
      ),
    };
  }
}
