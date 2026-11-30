import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:archive/archive.dart';
import 'package:cryptography/cryptography.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/app_database.dart';

class SecureBackupStore {
  SecureBackupStore({Future<Database> Function()? openDatabase})
    : _openDatabase = openDatabase ?? openAppDatabase;

  static const _iterations = 600000;
  static const _maxArchiveBytes = 100 * 1024 * 1024;
  static const _maxManifestBytes = 8 * 1024 * 1024;
  static const _maxArchiveEntries = 4096;
  static const _maxBackupBytes = _maxArchiveBytes * 4 ~/ 3 + 4096;
  static const _maxCiphertextBase64Bytes = (_maxArchiveBytes + 2) ~/ 3 * 4;
  static const _maxBackupSizeMessage =
      'El respaldo supera el límite de 100 MB de contenido.';
  final Future<Database> Function() _openDatabase;

  Future<File> create(String password) async {
    _validatePassword(password);
    final db = await _openDatabase();
    final files = <String, List<int>>{};
    final tables = <String, List<Map<String, Object?>>>{};
    await db.transaction((txn) async {
      for (final table in ['categories', ...recordTables]) {
        tables[table] = await txn.query(table);
      }
      tables['document_files'] = await txn.query(
        'document_files',
        orderBy: 'document_id, position, id',
      );
    });

    final fileRows = tables['document_files']!;
    _validateAttachmentLimits(fileRows);
    if (fileRows.length + 1 > _maxArchiveEntries) {
      throw const FormatException(_maxBackupSizeMessage);
    }
    var totalFileBytes = 0;
    final fileDescriptors = <String, Object?>{};
    for (final row in fileRows) {
      final relative = row['file_path'] as String;
      _validateRelativePath(relative);
      final size = row['file_size'];
      if (size is! int ||
          size <= 0 ||
          size > _maxArchiveBytes - totalFileBytes) {
        throw const FormatException(_maxBackupSizeMessage);
      }
      totalFileBytes += size;
      fileDescriptors[relative] = {
        'archivePath': 'files/$relative',
        'size': size,
      };
    }
    final manifestBytes = utf8.encode(
      jsonEncode({
        'format': 'melopego-backup',
        'version': 1,
        'tables': tables,
        'files': fileDescriptors,
      }),
    );
    if (manifestBytes.length > _maxManifestBytes ||
        totalFileBytes > _maxArchiveBytes - manifestBytes.length) {
      throw const FormatException(_maxBackupSizeMessage);
    }

    final support = await getApplicationSupportDirectory();
    for (final row in fileRows) {
      final relative = row['file_path'] as String;
      final file = File(path.join(support.path, relative));
      if (!await file.exists()) {
        throw const FormatException(
          'Falta un archivo asociado a un documento.',
        );
      }
      if (await file.length() != row['file_size']) {
        throw const FormatException(
          'El tamaño de un archivo asociado no coincide.',
        );
      }
      files[relative] = await file.readAsBytes();
    }

    final archive = Archive();
    archive.addFile(ArchiveFile.bytes('manifest.json', manifestBytes));
    for (final entry in files.entries) {
      archive.addFile(ArchiveFile.bytes('files/${entry.key}', entry.value));
    }
    final plaintext = ZipEncoder().encodeBytes(archive);
    if (plaintext.length > _maxArchiveBytes) {
      throw const FormatException(_maxBackupSizeMessage);
    }

    final random = Random.secure();
    final salt = List<int>.generate(16, (_) => random.nextInt(256));
    final key = await _deriveKey(password, salt);
    final secretBox = await AesGcm.with256bits().encrypt(
      plaintext,
      secretKey: key,
      aad: utf8.encode('MeloPego backup v1'),
    );
    final envelope = utf8.encode(
      jsonEncode({
        'format': 'melopego-encrypted-backup',
        'version': 1,
        'cipher': 'AES-256-GCM',
        'kdf': 'PBKDF2-HMAC-SHA256',
        'iterations': _iterations,
        'salt': base64Encode(salt),
        'nonce': base64Encode(secretBox.nonce),
        'mac': base64Encode(secretBox.mac.bytes),
        'ciphertext': base64Encode(secretBox.cipherText),
      }),
    );
    if (envelope.length > _maxBackupBytes) {
      throw const FormatException(_maxBackupSizeMessage);
    }
    final temporary = await getTemporaryDirectory();
    final result = File(
      path.join(temporary.path, 'melopego-${const Uuid().v4()}.melopego'),
    );
    await result.writeAsBytes(envelope, flush: true);
    return result;
  }

  Future<void> restore(File backup, String password) async {
    _validatePassword(password);
    if (await backup.length() > _maxBackupBytes) {
      throw const FormatException(
        'El archivo de respaldo supera el tamaño máximo admitido (100 MB de contenido).',
      );
    }
    final envelope = _decodeBackupJson(await backup.readAsBytes());
    if (envelope is! Map<String, dynamic> ||
        envelope['format'] != 'melopego-encrypted-backup' ||
        envelope['version'] != 1 ||
        envelope['cipher'] != 'AES-256-GCM' ||
        envelope['kdf'] != 'PBKDF2-HMAC-SHA256' ||
        envelope['iterations'] != _iterations) {
      throw const FormatException('El formato de respaldo no es compatible.');
    }

    final saltText = envelope['salt'];
    final nonceText = envelope['nonce'];
    final macText = envelope['mac'];
    final ciphertextText = envelope['ciphertext'];
    if (saltText is! String ||
        saltText.length != 24 ||
        nonceText is! String ||
        nonceText.length != 16 ||
        macText is! String ||
        macText.length != 24 ||
        ciphertextText is! String ||
        ciphertextText.length > _maxCiphertextBase64Bytes) {
      throw const FormatException('El formato de respaldo no es compatible.');
    }
    final salt = base64Decode(saltText);
    final nonce = base64Decode(nonceText);
    final mac = Mac(base64Decode(macText));
    final ciphertext = base64Decode(ciphertextText);
    final plaintext = await AesGcm.with256bits().decrypt(
      SecretBox(ciphertext, nonce: nonce, mac: mac),
      secretKey: await _deriveKey(password, salt),
      aad: utf8.encode('MeloPego backup v1'),
    );
    if (plaintext.length > _maxArchiveBytes) {
      throw const FormatException(_maxBackupSizeMessage);
    }
    final decoded = ZipDecoder().decodeBytes(plaintext);
    if (decoded.files.length > _maxArchiveEntries) {
      throw const FormatException(_maxBackupSizeMessage);
    }
    var expandedBytes = 0;
    for (final entry in decoded.files) {
      if (entry.size < 0 || entry.size > _maxArchiveBytes - expandedBytes) {
        throw const FormatException(_maxBackupSizeMessage);
      }
      expandedBytes += entry.size;
    }
    final archiveFiles = <String, ArchiveFile>{};
    for (final entry in decoded.files) {
      if (!entry.isFile ||
          entry.isSymbolicLink ||
          archiveFiles.containsKey(entry.name)) {
        throw const FormatException(
          'El archivo de respaldo contiene rutas no válidas.',
        );
      }
      archiveFiles[entry.name] = entry;
    }
    final manifestFile = archiveFiles.remove('manifest.json');
    if (manifestFile == null) {
      throw const FormatException('El respaldo no contiene un manifiesto.');
    }
    if (manifestFile.size > _maxManifestBytes) {
      throw const FormatException(_maxBackupSizeMessage);
    }
    final manifest = _decodeBackupJson(manifestFile.content);
    if (manifest is! Map<String, dynamic> ||
        manifest['format'] != 'melopego-backup' ||
        manifest['version'] != 1) {
      throw const FormatException(
        'El manifiesto de respaldo no es compatible.',
      );
    }

    final tables = _validateTables(manifest['tables']);
    _validateAttachmentLimits(tables['document_files']!);
    final fileDescriptors = manifest['files'];
    if (fileDescriptors is! Map<String, dynamic>) {
      throw const FormatException('El manifiesto de archivos no es válido.');
    }
    final support = await getApplicationSupportDirectory();
    final stagedFiles = <({String oldPath, String newPath, File file})>[];
    final expectedArchivePaths = <String>{};
    try {
      for (final row in tables['document_files']!) {
        final oldPath = row['file_path'] as String;
        _validateRelativePath(oldPath);
        final descriptor = fileDescriptors[oldPath];
        if (descriptor is! Map<String, dynamic>) {
          throw const FormatException('Falta un archivo en el respaldo.');
        }
        final archivePath = descriptor['archivePath'];
        final size = descriptor['size'];
        if (archivePath is! String ||
            size is! int ||
            archivePath != 'files/$oldPath' ||
            !expectedArchivePaths.add(archivePath)) {
          throw const FormatException('La ruta del respaldo no es válida.');
        }
        final archivedFile = archiveFiles.remove(archivePath);
        if (archivedFile == null ||
            archivedFile.size != size ||
            size <= 0 ||
            size > 25 * 1024 * 1024) {
          throw const FormatException(
            'El contenido de un archivo no es válido.',
          );
        }
        final mime = row['mime_type'] as String;
        if (!const [
              'image/jpeg',
              'image/png',
              'image/gif',
              'image/webp',
              'application/pdf',
            ].contains(mime) ||
            row['file_size'] != size) {
          throw const FormatException(
            'Los metadatos de un archivo no coinciden.',
          );
        }
        if (!_matchesMime(archivedFile.content, mime)) {
          throw const FormatException(
            'El contenido no coincide con su tipo de archivo.',
          );
        }
        final relative = path.join(
          'documents',
          'files',
          '${const Uuid().v4()}${path.extension(oldPath)}',
        );
        final target = File(path.join(support.path, relative));
        await target.parent.create(recursive: true);
        stagedFiles.add((oldPath: oldPath, newPath: relative, file: target));
        await target.writeAsBytes(archivedFile.content, flush: true);
      }
      if (archiveFiles.isNotEmpty ||
          expectedArchivePaths.length != fileDescriptors.length) {
        throw const FormatException(
          'El respaldo contiene archivos inesperados.',
        );
      }
      await _replaceData(tables, stagedFiles);
    } catch (_) {
      for (final file in stagedFiles) {
        try {
          if (await file.file.exists()) await file.file.delete();
        } on FileSystemException {
          // The database transaction has not committed; old data remains safe.
        }
      }
      rethrow;
    }
  }

  static Object? _decodeBackupJson(List<int> bytes) {
    try {
      return jsonDecode(utf8.decode(bytes));
    } on FormatException {
      throw const FormatException('El archivo de respaldo está dañado.');
    }
  }

  Future<void> _replaceData(
    Map<String, List<Map<String, Object?>>> tables,
    List<({String oldPath, String newPath, File file})> files,
  ) async {
    final db = await _openDatabase();
    final oldFiles = await db.query('document_files', columns: ['file_path']);
    final remappedRows = [
      for (final row in tables['document_files']!)
        {
          ...row,
          'file_path': files
              .firstWhere((file) => file.oldPath == row['file_path'])
              .newPath,
        },
    ];
    await db.transaction((txn) async {
      await txn.delete('document_files');
      await txn.delete('documents');
      for (final table in recordTables.where((table) => table != 'documents')) {
        await txn.delete(table);
      }
      await txn.delete('categories');

      for (final row in tables['categories']!) {
        await txn.insert('categories', row);
      }
      for (final table in recordTables) {
        if (table == 'documents') continue;
        for (final row in tables[table]!) {
          await txn.insert(table, row);
        }
      }
      for (final row in tables['documents']!) {
        await txn.insert('documents', row);
      }
      for (final row in remappedRows) {
        await txn.insert('document_files', row);
      }
      final result = await txn.rawQuery('PRAGMA integrity_check');
      if (result.single.values.single != 'ok') {
        throw const FormatException(
          'La base restaurada no superó la validación.',
        );
      }
    });
    for (final row in oldFiles) {
      final relative = row['file_path'] as String;
      try {
        _validateRelativePath(relative);
        final references = await db.query(
          'document_files',
          columns: ['id'],
          where: 'file_path = ?',
          whereArgs: [relative],
          limit: 1,
        );
        if (references.isEmpty) {
          final file = File(
            path.join((await getApplicationSupportDirectory()).path, relative),
          );
          if (await file.exists()) await file.delete();
        }
      } on FileSystemException {
        // The database commit is authoritative; an orphan can be cleaned up later.
      } on FormatException {
        // Do not follow invalid paths from pre-existing database rows.
      } catch (_) {
        // Cleanup must not invalidate the committed restore.
      }
    }
  }

  Map<String, List<Map<String, Object?>>> _validateTables(Object? value) {
    if (value is! Map<String, dynamic>) {
      throw const FormatException('Las tablas del respaldo no son válidas.');
    }
    final expected = {'categories', ...recordTables, 'document_files'};
    if (value.keys.toSet().difference(expected).isNotEmpty ||
        expected.difference(value.keys.toSet()).isNotEmpty) {
      throw const FormatException('Faltan tablas en el respaldo.');
    }
    return {
      for (final table in expected)
        table: [
          for (final row in (value[table] as List))
            if (row is Map<String, dynamic>)
              Map<String, Object?>.from(row)
            else
              throw const FormatException(
                'Una fila del respaldo no es válida.',
              ),
        ],
    };
  }

  static void _validateAttachmentLimits(List<Map<String, Object?>> files) {
    final counts = <int, int>{};
    final totals = <int, int>{};
    for (final row in files) {
      final documentId = row['document_id'];
      final size = row['file_size'];
      if (documentId is! int ||
          size is! int ||
          size <= 0 ||
          size > 25 * 1024 * 1024) {
        throw const FormatException('El tamaño de un archivo no es válido.');
      }
      counts.update(documentId, (count) => count + 1, ifAbsent: () => 1);
      totals.update(documentId, (total) => total + size, ifAbsent: () => size);
      if (counts[documentId]! > 10 || totals[documentId]! > 100 * 1024 * 1024) {
        throw const FormatException(
          'Un documento supera los límites permitidos.',
        );
      }
    }
  }

  static bool _matchesMime(List<int> bytes, String mime) {
    if (mime == 'application/pdf') {
      return bytes.length >= 5 &&
          String.fromCharCodes(bytes.take(5)) == '%PDF-';
    }
    if (mime == 'image/jpeg') {
      return bytes.length >= 3 &&
          bytes[0] == 0xff &&
          bytes[1] == 0xd8 &&
          bytes[2] == 0xff;
    }
    if (mime == 'image/png') {
      return bytes.length >= 8 &&
          bytes.take(8).join(',') == '137,80,78,71,13,10,26,10';
    }
    if (mime == 'image/gif') {
      final signature = String.fromCharCodes(bytes.take(6));
      return signature == 'GIF87a' || signature == 'GIF89a';
    }
    return mime == 'image/webp' &&
        bytes.length >= 12 &&
        String.fromCharCodes(bytes.take(4)) == 'RIFF' &&
        String.fromCharCodes(bytes.skip(8).take(4)) == 'WEBP';
  }

  static void _validateRelativePath(String value) {
    if (path.isAbsolute(value) ||
        path.split(value).contains('..') ||
        !value.startsWith('documents/files/')) {
      throw const FormatException('Una ruta del respaldo no es válida.');
    }
  }

  static void _validatePassword(String password) {
    if (password.length < 12) {
      throw const FormatException(
        'Usa una contraseña de al menos 12 caracteres.',
      );
    }
  }

  static Future<SecretKey> _deriveKey(String password, List<int> salt) =>
      Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: _iterations,
        bits: 256,
      ).deriveKeyFromPassword(password: password, nonce: salt);
}
