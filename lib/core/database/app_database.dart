import 'package:sqflite/sqflite.dart';

const _schemaVersion = 1;

/// Relative names resolve inside the app's private database directory.
Future<Database> openAppDatabase({String path = 'melopego.db'}) {
  return openDatabase(path, version: _schemaVersion);
}
