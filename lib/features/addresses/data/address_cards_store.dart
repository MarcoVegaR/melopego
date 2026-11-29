import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../categories/domain/category.dart';
import '../domain/address_card.dart';

class AddressCardsStore extends ChangeNotifier {
  AddressCardsStore({Future<Database> Function()? openDatabase})
    : _openDatabase = openDatabase ?? openAppDatabase;

  static const _table = 'address_cards';
  final Future<Database> Function() _openDatabase;
  Future<List<AddressCard>>? _cards;

  Future<List<AddressCard>> get cards => _cards ??= _readCards();

  Future<List<AddressCard>> _readCards() async {
    final db = await _openDatabase();
    final rows = await db.query(_table, orderBy: 'created_at DESC, id DESC');
    return rows.map(_fromRow).toList(growable: false);
  }

  Future<int> save(AddressCard card, {CategoryChoice? category}) async {
    final db = await _openDatabase();
    final now = DateTime.now().millisecondsSinceEpoch;
    final values = <String, Object?>{
      'alias': card.alias,
      if (category != null) 'category_id': category.id,
      'address': card.address,
      'reference': card.reference,
      'location_url': card.locationUrl,
      'contact_name': card.contactName,
      'contact_phone': card.contactPhone,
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
      if (count == 0) throw StateError('Address card not found');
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

  AddressCard _fromRow(Map<String, Object?> row) => AddressCard(
    id: row['id'] as int,
    alias: row['alias'] as String?,
    address: row['address'] as String?,
    reference: row['reference'] as String?,
    locationUrl: row['location_url'] as String?,
    contactName: row['contact_name'] as String?,
    contactPhone: row['contact_phone'] as String?,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    categoryId: row['category_id'] as int?,
    isFavorite: row['is_favorite'] == 1,
  );
}
