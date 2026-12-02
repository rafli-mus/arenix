import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart'
    show databaseFactoryFfiWebNoWebWorker;

/// Skema SQLite Patungan.
abstract final class AppDatabase {
  static const name = 'patungan.db';
  static const version = 1;

  static const schema = [
    '''
    CREATE TABLE groups (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      emoji TEXT NOT NULL,
      created_at INTEGER NOT NULL
    )''',
    '''
    CREATE TABLE members (
      id TEXT PRIMARY KEY,
      group_id TEXT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
      name TEXT NOT NULL,
      color INTEGER NOT NULL,
      position INTEGER NOT NULL DEFAULT 0
    )''',
    'CREATE INDEX idx_members_group ON members(group_id)',
    '''
    CREATE TABLE expenses (
      id TEXT PRIMARY KEY,
      group_id TEXT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
      title TEXT NOT NULL,
      amount INTEGER NOT NULL,
      payer_id TEXT NOT NULL,
      category TEXT NOT NULL,
      split_mode TEXT NOT NULL,
      date INTEGER NOT NULL,
      note TEXT
    )''',
    'CREATE INDEX idx_expenses_group ON expenses(group_id)',
    '''
    CREATE TABLE expense_shares (
      expense_id TEXT NOT NULL REFERENCES expenses(id) ON DELETE CASCADE,
      member_id TEXT NOT NULL,
      weight INTEGER NOT NULL,
      amount INTEGER NOT NULL,
      PRIMARY KEY (expense_id, member_id)
    )''',
    '''
    CREATE TABLE payments (
      id TEXT PRIMARY KEY,
      group_id TEXT NOT NULL REFERENCES groups(id) ON DELETE CASCADE,
      from_id TEXT NOT NULL,
      to_id TEXT NOT NULL,
      amount INTEGER NOT NULL,
      date INTEGER NOT NULL
    )''',
    'CREATE INDEX idx_payments_group ON payments(group_id)',
    '''
    CREATE TABLE settings (
      key TEXT PRIMARY KEY,
      value TEXT NOT NULL
    )''',
  ];

  /// Pilih implementasi SQLite sesuai platform:
  /// - Android/iOS/macOS: plugin sqflite bawaan.
  /// - Web: sqlite3.wasm (disimpan di IndexedDB).
  /// - Windows/Linux: sqlite3 lewat FFI.
  static DatabaseFactory platformFactory() {
    if (kIsWeb) return databaseFactoryFfiWebNoWebWorker;
    switch (defaultTargetPlatform) {
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        sqfliteFfiInit();
        return databaseFactoryFfi;
      default:
        return databaseFactory;
    }
  }

  static Future<Database> open({DatabaseFactory? factory, String? path}) async {
    final f = factory ?? platformFactory();
    final dbPath =
        path ?? (kIsWeb ? name : p.join(await f.getDatabasesPath(), name));
    return f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, _) async {
          final batch = db.batch();
          for (final sql in schema) {
            batch.execute(sql);
          }
          await batch.commit(noResult: true);
        },
      ),
    );
  }
}
