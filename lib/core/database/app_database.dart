import 'package:sqflite/sqflite.dart';

const _schemaVersion = 6;

const recordTables = [
  'bank_cards',
  'address_cards',
  'billing_cards',
  'text_cards',
  'payment_cards',
  'documents',
];

const _categoryMigrationTables = [
  'bank_cards',
  'address_cards',
  'billing_cards',
  'text_cards',
  'payment_cards',
];

/// Relative names resolve inside the app's private database directory.
Future<Database> openAppDatabase({String path = 'melopego.db'}) {
  return openDatabase(
    path,
    version: _schemaVersion,
    onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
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
      if (oldVersion < 4) {
        await db.execute('''
          CREATE TABLE billing_cards (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            alias TEXT,
            name TEXT NOT NULL,
            document_kind TEXT NOT NULL,
            document_number TEXT NOT NULL,
            fiscal_address TEXT,
            phone TEXT,
            email TEXT,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE text_cards (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            alias TEXT,
            content TEXT NOT NULL,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE payment_cards (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            payment_method TEXT NOT NULL,
            alias TEXT,
            holder TEXT,
            email TEXT,
            phone TEXT,
            binance_uid TEXT,
            payment_url TEXT,
            custom_name TEXT,
            custom_details TEXT,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            CHECK (binance_uid IS NULL OR payment_method = 'binance'),
            CHECK (payment_url IS NULL OR payment_method = 'paypal'),
            CHECK (
              (payment_method = 'other' AND custom_name IS NOT NULL
                AND custom_details IS NOT NULL AND email IS NULL AND phone IS NULL)
              OR (payment_method IN ('zelle', 'binance', 'paypal')
                AND custom_name IS NULL AND custom_details IS NULL
                AND (email IS NOT NULL OR phone IS NOT NULL
                  OR binance_uid IS NOT NULL OR payment_url IS NOT NULL))
            )
          )
        ''');
      }
      if (oldVersion < 5) {
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            normalized_name TEXT NOT NULL UNIQUE,
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL
          )
        ''');
        for (final table in _categoryMigrationTables) {
          await db.execute(
            'ALTER TABLE $table ADD COLUMN category_id INTEGER '
            'REFERENCES categories(id) ON DELETE SET NULL',
          );
          await db.execute(
            'ALTER TABLE $table ADD COLUMN is_favorite INTEGER NOT NULL '
            'DEFAULT 0 CHECK (is_favorite IN (0, 1))',
          );
        }
      }
      if (oldVersion < 6) {
        await db.execute('''
          CREATE TABLE documents (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            document_type TEXT NOT NULL CHECK (document_type IN ('receipt', 'personal')),
            alias TEXT,
            document_date INTEGER,
            amount TEXT,
            currency TEXT CHECK (currency IN ('USD', 'VES')),
            recipient TEXT,
            reference TEXT,
            note TEXT,
            category_id INTEGER REFERENCES categories(id) ON DELETE SET NULL,
            is_favorite INTEGER NOT NULL DEFAULT 0 CHECK (is_favorite IN (0, 1)),
            created_at INTEGER NOT NULL,
            updated_at INTEGER NOT NULL,
            CHECK ((amount IS NULL AND currency IS NULL) OR
                   (amount IS NOT NULL AND currency IS NOT NULL)),
            CHECK (document_type = 'receipt' OR (document_date IS NULL AND amount IS NULL AND currency IS NULL))
          )
        ''');
        await db.execute('''
          CREATE TABLE document_files (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            document_id INTEGER NOT NULL REFERENCES documents(id) ON DELETE CASCADE,
            file_path TEXT NOT NULL UNIQUE,
            file_name TEXT NOT NULL,
            mime_type TEXT NOT NULL,
            file_size INTEGER NOT NULL CHECK (file_size > 0),
            position INTEGER NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
      }
    },
  );
}
