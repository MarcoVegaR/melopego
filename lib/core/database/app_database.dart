import 'package:sqflite/sqflite.dart';

const _schemaVersion = 3;

/// Relative names resolve inside the app's private database directory.
Future<Database> openAppDatabase({String path = 'melopego.db'}) {
  return openDatabase(
    path,
    version: _schemaVersion,
    onUpgrade: (db, oldVersion, newVersion) async {
      if (oldVersion < 2) {
        await db.execute('''
          CREATE TABLE bank_cards (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            bank_code TEXT NOT NULL,
            document_type TEXT NOT NULL,
            document_number TEXT NOT NULL,
            phone TEXT,
            account_number TEXT,
            account_type TEXT,
            holder TEXT,
            alias TEXT,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            CHECK (phone IS NOT NULL OR account_number IS NOT NULL),
            CHECK (account_type IS NULL OR account_number IS NOT NULL)
          )
        ''');
      }
      if (oldVersion < 3) {
        await db.execute('''
          CREATE TABLE address_cards (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            alias TEXT,
            address TEXT,
            reference TEXT,
            location_url TEXT,
            contact_name TEXT,
            contact_phone TEXT,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            CHECK (address IS NOT NULL OR location_url IS NOT NULL)
          )
        ''');
      }
    },
  );
}
