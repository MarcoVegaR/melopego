import 'package:sqflite/sqflite.dart';

// Historic schema: keep it independent of openAppDatabase so the test
// exercises an actual upgrade from a database without organization columns.
Future<Database> openV4Fixture(String path) => openDatabase(
  path,
  version: 4,
  onCreate: (db, _) async {
    await db.execute('''
      CREATE TABLE bank_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT, bank_code TEXT NOT NULL,
        document_type TEXT NOT NULL, document_number TEXT NOT NULL,
        phone TEXT, account_number TEXT, account_type TEXT, holder TEXT, alias TEXT,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
        CHECK (phone IS NOT NULL OR account_number IS NOT NULL),
        CHECK (account_type IS NULL OR account_number IS NOT NULL)
      )
    ''');
    await db.execute('''
      CREATE TABLE address_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT, alias TEXT, address TEXT,
        reference TEXT, location_url TEXT, contact_name TEXT, contact_phone TEXT,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
        CHECK (address IS NOT NULL OR location_url IS NOT NULL)
      )
    ''');
    await db.execute('''
      CREATE TABLE billing_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT, alias TEXT, name TEXT NOT NULL,
        document_kind TEXT NOT NULL, document_number TEXT NOT NULL,
        fiscal_address TEXT, phone TEXT, email TEXT,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE text_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT, alias TEXT, content TEXT NOT NULL,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE payment_cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT, payment_method TEXT NOT NULL,
        alias TEXT, holder TEXT, email TEXT, phone TEXT, binance_uid TEXT,
        payment_url TEXT, custom_name TEXT, custom_details TEXT,
        created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL,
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
  },
);
