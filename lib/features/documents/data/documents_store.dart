import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';
import '../domain/document_record.dart';

class DocumentsStore extends ChangeNotifier {
  DocumentsStore({Future<Database> Function()? openDatabase})
    : _openDatabase = openDatabase ?? openAppDatabase;

  final Future<Database> Function() _openDatabase;
  Future<List<DocumentRecord>>? _documents;

  Future<Directory> get filesDirectory async {
    final support = await getApplicationSupportDirectory();
    final directory = Directory(path.join(support.path, 'documents', 'files'));
    await directory.create(recursive: true);
    return directory;
  }

  Future<File> resolveFile(DocumentFile file) async {
    if (path.isAbsolute(file.path) ||
        path.split(file.path).contains('..') ||
        !file.path.startsWith('documents/files/')) {
      throw ArgumentError('Ruta de documento no válida.');
    }
    final support = await getApplicationSupportDirectory();
    return File(path.join(support.path, file.path));
  }

  Future<List<DocumentRecord>> get documents => _documents ??= _read();

  Future<bool> filesAvailable(List<DocumentFile> files) async {
    for (final file in files) {
      if (!await (await resolveFile(file)).exists()) return false;
    }
    return files.isNotEmpty;
  }

  Future<List<DocumentRecord>> _read() async {
    final db = await _openDatabase();
    final rows = await db.query(
      'documents',
      orderBy: 'created_at DESC, id DESC',
    );
    final result = <DocumentRecord>[];
    for (final row in rows) {
      final files = await db.query(
        'document_files',
        where: 'document_id = ?',
        whereArgs: [row['id']],
        orderBy: 'position, id',
      );
      result.add(_fromRows(row, files));
    }
    return result;
  }

  Future<int> save(
    DocumentRecord record, {
    required List<File> newFiles,
    required Set<String> removedPaths,
  }) async {
    final combinedFiles = [
      ...record.files.where((file) => !removedPaths.contains(file.path)),
      ...newFiles.map(
        (file) => DocumentFile(
          path: file.path,
          mimeType: '',
          size: file.lengthSync(),
        ),
      ),
    ];
    final error = DocumentRecord(
      id: record.id,
      type: record.type,
      alias: record.alias,
      documentDate: record.documentDate,
      amount: record.amount,
      currency: record.currency,
      recipient: record.recipient,
      reference: record.reference,
      note: record.note,
      categoryId: record.categoryId,
      isFavorite: record.isFavorite,
      createdAt: record.createdAt,
      updatedAt: record.updatedAt,
      files: combinedFiles,
    ).metadataError;
    if (error != null) throw ArgumentError(error);
    if (combinedFiles.length > 10) {
      throw ArgumentError('Puedes agregar hasta 10 archivos.');
    }
    final total = newFiles.fold<int>(
      record.files
          .where((file) => !removedPaths.contains(file.path))
          .fold(0, (sum, file) => sum + file.size),
      (sum, file) => sum + file.lengthSync(),
    );
    if (total > 100 * 1024 * 1024) {
      throw ArgumentError('Los archivos pueden ocupar hasta 100 MB en total.');
    }
    final directory = await filesDirectory;
    final prepared =
        <({File file, String relative, String name, String mime})>[];
    final now = DateTime.now().millisecondsSinceEpoch;
    var committed = false;
    try {
      for (final source in newFiles) {
        final mime = await _validateFile(source);
        final extension = switch (mime) {
          'application/pdf' => '.pdf',
          'image/jpeg' => '.jpg',
          'image/png' => '.png',
          'image/gif' => '.gif',
          'image/webp' => '.webp',
          _ => throw ArgumentError('Tipo de archivo no compatible.'),
        };
        final target = File(
          path.join(directory.path, '${const Uuid().v4()}$extension'),
        );
        prepared.add((
          file: target,
          relative: path.join('documents', 'files', path.basename(target.path)),
          name: path.basename(source.path),
          mime: mime,
        ));
        await source.copy(target.path);
      }
      final db = await _openDatabase();
      final id = await db.transaction((txn) async {
        final existing = record.id == null
            ? <Map<String, Object?>>[]
            : await txn.query(
                'document_files',
                where: 'document_id = ?',
                whereArgs: [record.id],
              );
        final retained = existing
            .where((row) => !removedPaths.contains(row['file_path']))
            .toList();
        final values = <String, Object?>{
          'document_type': record.type.name,
          'alias': _clean(record.alias),
          'document_date': record.type == DocumentType.receipt
              ? record.documentDate?.millisecondsSinceEpoch
              : null,
          'amount': record.type == DocumentType.receipt ? record.amount : null,
          'currency': record.type == DocumentType.receipt
              ? record.currency?.code
              : null,
          'recipient': record.type == DocumentType.receipt
              ? _clean(record.recipient)
              : null,
          'reference': record.type == DocumentType.receipt
              ? _clean(record.reference)
              : null,
          'note': _clean(record.note),
          'category_id': record.categoryId,
          'updated_at': now,
        };
        final int id;
        if (record.id == null) {
          id = await txn.insert('documents', {
            ...values,
            'created_at': now,
            'is_favorite': 0,
          });
        } else {
          final changed = await txn.update(
            'documents',
            values,
            where: 'id = ?',
            whereArgs: [record.id],
          );
          if (changed != 1) throw StateError('Document not found');
          id = record.id!;
        }
        if (removedPaths.isNotEmpty) {
          await txn.delete(
            'document_files',
            where:
                'document_id = ? AND file_path IN (${List.filled(removedPaths.length, '?').join(',')})',
            whereArgs: [id, ...removedPaths],
          );
        }
        for (var index = 0; index < retained.length; index++) {
          await txn.update(
            'document_files',
            {'position': index},
            where: 'id = ?',
            whereArgs: [retained[index]['id']],
          );
        }
        var position = retained.length;
        for (final item in prepared) {
          await txn.insert('document_files', {
            'document_id': id,
            'file_path': item.relative,
            'file_name': item.name,
            'mime_type': item.mime,
            'file_size': await item.file.length(),
            'position': position++,
            'created_at': now,
          });
        }
        return id;
      });
      committed = true;
      for (final relative in removedPaths) {
        try {
          await _deleteIfUnreferenced(db, relative);
        } on FileSystemException {
          // A failed cleanup leaves an unreferenced private file for later cleanup.
        }
      }
      refresh();
      return id;
    } catch (_) {
      if (!committed) {
        for (final item in prepared) {
          if (await item.file.exists()) await item.file.delete();
        }
      }
      rethrow;
    }
  }

  Future<void> delete(int id) async {
    final db = await _openDatabase();
    final rows = await db.query(
      'document_files',
      columns: ['file_path'],
      where: 'document_id = ?',
      whereArgs: [id],
    );
    await db.transaction((txn) async {
      await txn.delete('documents', where: 'id = ?', whereArgs: [id]);
    });
    for (final row in rows) {
      await _deleteIfUnreferenced(db, row['file_path'] as String);
    }
    refresh();
  }

  Future<void> setFavorite(int id, bool favorite) async {
    final db = await _openDatabase();
    final count = await db.update(
      'documents',
      {'is_favorite': favorite ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count != 1) throw StateError('Document not found');
    refresh();
  }

  Future<void> setCategory(int id, int? categoryId) async {
    final db = await _openDatabase();
    final count = await db.update(
      'documents',
      {'category_id': categoryId},
      where: 'id = ?',
      whereArgs: [id],
    );
    if (count != 1) throw StateError('Document not found');
    refresh();
  }

  Future<void> _deleteIfUnreferenced(
    DatabaseExecutor db,
    String relative,
  ) async {
    if (path.isAbsolute(relative) ||
        path.split(relative).contains('..') ||
        !relative.startsWith('documents/files/')) {
      return;
    }
    final references = await db.query(
      'document_files',
      columns: ['id'],
      where: 'file_path = ?',
      whereArgs: [relative],
      limit: 1,
    );
    if (references.isNotEmpty) return;
    final support = await getApplicationSupportDirectory();
    final file = File(path.join(support.path, relative));
    if (await file.exists()) await file.delete();
  }

  static Future<String> _validateFile(File file) async {
    final length = await file.length();
    if (length == 0 || length > 25 * 1024 * 1024) {
      throw ArgumentError('Cada archivo debe ocupar entre 1 byte y 25 MB.');
    }
    final handle = await file.open();
    final bytes = await handle.read(12);
    await handle.close();
    final isPdf =
        bytes.length >= 5 && String.fromCharCodes(bytes.take(5)) == '%PDF-';
    final jpeg =
        bytes.length >= 3 &&
        bytes[0] == 0xff &&
        bytes[1] == 0xd8 &&
        bytes[2] == 0xff;
    final png =
        bytes.length >= 8 &&
        bytes.take(8).join(',') == '137,80,78,71,13,10,26,10';
    final gif =
        bytes.length >= 6 &&
        (String.fromCharCodes(bytes.take(6)) == 'GIF87a' ||
            String.fromCharCodes(bytes.take(6)) == 'GIF89a');
    final webp =
        bytes.length >= 12 &&
        String.fromCharCodes(bytes.take(4)) == 'RIFF' &&
        String.fromCharCodes(bytes.skip(8).take(4)) == 'WEBP';
    if (isPdf) return 'application/pdf';
    if (jpeg) return 'image/jpeg';
    if (png) return 'image/png';
    if (gif) return 'image/gif';
    if (webp) return 'image/webp';
    throw ArgumentError(
      'El archivo no es una imagen compatible ni un PDF válido.',
    );
  }

  static String? _clean(String? value) {
    final cleaned = value?.trim();
    return cleaned == null || cleaned.isEmpty ? null : cleaned;
  }

  static DocumentRecord _fromRows(
    Map<String, Object?> row,
    List<Map<String, Object?>> fileRows,
  ) => DocumentRecord(
    id: row['id'] as int,
    type: DocumentType.values.byName(row['document_type'] as String),
    alias: row['alias'] as String?,
    documentDate: row['document_date'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row['document_date'] as int),
    amount: row['amount'] as String?,
    currency: switch (row['currency']) {
      'USD' => DocumentCurrency.usd,
      'VES' => DocumentCurrency.ves,
      _ => null,
    },
    recipient: row['recipient'] as String?,
    reference: row['reference'] as String?,
    note: row['note'] as String?,
    categoryId: row['category_id'] as int?,
    isFavorite: row['is_favorite'] == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at'] as int),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row['updated_at'] as int),
    files: [
      for (final file in fileRows)
        DocumentFile(
          id: file['id'] as int,
          path: file['file_path'] as String,
          name: file['file_name'] as String,
          mimeType: file['mime_type'] as String,
          size: file['file_size'] as int,
          position: file['position'] as int,
        ),
    ],
  );

  void refresh() {
    _documents = null;
    if (hasListeners) notifyListeners();
  }
}
