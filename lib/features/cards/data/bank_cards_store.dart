import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../categories/domain/category.dart';
import '../domain/bank_card.dart';

class BankCardsStore extends ChangeNotifier {
  BankCardsStore({Future<Database> Function()? openDatabase})
    : _openDatabase = openDatabase ?? openAppDatabase;

  static const _table = 'bank_cards';
  final Future<Database> Function() _openDatabase;
  Future<List<BankCard>>? _cards;

  Future<List<BankCard>> get cards => _cards ??= _readCards();

  Future<List<BankCard>> _readCards() async {
    final db = await _openDatabase();
    final rows = await db.query(_table, orderBy: 'created_at DESC, id DESC');
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<int> save(BankCard card, {CategoryChoice? category}) async {
    final db = await _openDatabase();
    final now = DateTime.now().millisecondsSinceEpoch;
    final values = <String, Object?>{
      'bank_code': card.bankCode,
      'document_type': card.documentType.code,
      'document_number': card.documentNumber,
      'phone': card.phone,
      'account_number': card.accountNumber,
      'account_type': card.accountType?.code,
      'holder': card.holder,
      'alias': card.alias,
      if (category != null) 'category_id': category.id,
      'updated_at': now,
    };
    final int id;
    if (card.id case final existingId?) {
      final count = await db.update(
        _table,
        values,
        where: 'id = ?',
        whereArgs: [existingId],
      );
      if (count == 0) throw StateError('Bank card not found');
      id = existingId;
    } else {
      id = await db.insert(_table, {...values, 'created_at': now});
    }
    refresh();
    return id;
  }

  Future<void> delete(int id) async {
    final db = await _openDatabase();
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
    refresh();
  }

  void refresh() {
    _cards = null;
    if (hasListeners) notifyListeners();
  }

  BankCard _fromRow(Map<String, Object?> row) => BankCard(
    id: row['id'] as int,
    bankCode: row['bank_code'] as String,
    documentType: DocumentType.values.firstWhere(
      (type) => type.code == row['document_type'],
    ),
    documentNumber: row['document_number'] as String,
    phone: row['phone'] as String?,
    accountNumber: row['account_number'] as String?,
    accountType: BankAccountType.values
        .where((type) => type.code == row['account_type'])
        .firstOrNull,
    holder: row['holder'] as String?,
    alias: row['alias'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    categoryId: row['category_id'] as int?,
    isFavorite: row['is_favorite'] == 1,
  );
}
