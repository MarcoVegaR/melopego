import 'package:flutter/foundation.dart';
import 'package:sqflite/sqflite.dart';

import '../../../core/database/app_database.dart';
import '../../records/domain/saved_record.dart';
import '../domain/category.dart';

class DuplicateCategoryName implements Exception {
  const DuplicateCategoryName();
}

class OrganizationStore extends ChangeNotifier {
  OrganizationStore({Future<Database> Function()? openDatabase})
    : _openDatabase = openDatabase ?? openAppDatabase;

  final Future<Database> Function() _openDatabase;
  Future<List<RecordCategory>>? _categories;

  Future<List<RecordCategory>> get categories =>
      _categories ??= _readCategories();

  Future<List<RecordCategory>> _readCategories() async {
    final db = await _openDatabase();
    final associations = recordTables
        .map(
          (table) =>
              'SELECT category_id FROM $table WHERE category_id IS NOT NULL',
        )
        .join(' UNION ALL ');
    final rows = await db.rawQuery('''
      SELECT c.id, c.name, COALESCE(r.total, 0) AS total
      FROM categories c LEFT JOIN (
        SELECT category_id, COUNT(*) AS total
        FROM ($associations) AS associations GROUP BY category_id
      ) r ON r.category_id = c.id
      ORDER BY c.normalized_name, c.id
    ''');
    return [
      for (final row in rows)
        RecordCategory(
          id: row['id'] as int,
          name: row['name'] as String,
          recordCount: row['total'] as int,
        ),
    ];
  }

  Future<int> saveCategory(String name, {int? id}) async {
    final error = validateCategoryName(name);
    if (error != null) throw ArgumentError(error);
    final db = await _openDatabase();
    final now = DateTime.now().millisecondsSinceEpoch;
    final values = {
      'name': name.trim(),
      'normalized_name': normalizeCategoryName(name),
      'updated_at': now,
    };
    final int savedId;
    try {
      if (id == null) {
        savedId = await db.insert('categories', {...values, 'created_at': now});
      } else {
        final count = await db.update(
          'categories',
          values,
          where: 'id = ?',
          whereArgs: [id],
        );
        if (count != 1) throw StateError('Category not found');
        savedId = id;
      }
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) throw const DuplicateCategoryName();
      rethrow;
    }
    refresh();
    return savedId;
  }

  Future<void> deleteCategory(int id) async {
    final db = await _openDatabase();
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
    refresh();
  }

  Future<void> setFavorite(RecordKind kind, int id, bool favorite) =>
      _updateRecord(kind, id, {'is_favorite': favorite ? 1 : 0});

  Future<void> setCategory(RecordKind kind, int id, int? categoryId) =>
      _updateRecord(kind, id, {'category_id': categoryId});

  Future<void> _updateRecord(
    RecordKind kind,
    int id,
    Map<String, Object?> values,
  ) async {
    final db = await _openDatabase();
    final table = switch (kind) {
      RecordKind.bank => 'bank_cards',
      RecordKind.address => 'address_cards',
      RecordKind.billing => 'billing_cards',
      RecordKind.text => 'text_cards',
      RecordKind.payment => 'payment_cards',
      RecordKind.document => 'documents',
    };
    final count = await db.update(
      table,
      values,
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count != 1) throw StateError('Record not found');
  }

  void refresh() {
    _categories = null;
    if (hasListeners) notifyListeners();
  }
}
