import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class AppDatabase { 
  Future<Database>? _database;  //zereg duudahd db 2 udaa neegdehgui

  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final path = join(await getDatabasesPath(), 'cargo.db');
    return openDatabase(
      path,
      version: 1, 
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        for (final statement in schema) {
          await db.execute(statement);
        }
      },
    );
  }

  static const List<String> schema = [
    '''
    CREATE TABLE users (
      id TEXT PRIMARY KEY,
      name TEXT NOT NULL,
      phone TEXT NOT NULL UNIQUE,
      role TEXT NOT NULL CHECK (role IN ('customer', 'admin'))
    )
    ''',
    '''
    CREATE TABLE parcels (
      tracking_code TEXT PRIMARY KEY,
      owner_id TEXT NOT NULL REFERENCES users (id),
      description TEXT NOT NULL,
      status TEXT NOT NULL CHECK (status IN
        ('registered', 'atWarehouse', 'inTransit', 'arrived', 'delivered')),
      weight_grams INTEGER CHECK (weight_grams BETWEEN 1 AND 1000000),
      price INTEGER CHECK (price >= 3000),
      created_at INTEGER NOT NULL
    )
    ''',
    '''
    CREATE TABLE status_history (
      tracking_code TEXT NOT NULL REFERENCES parcels (tracking_code)
        ON DELETE CASCADE ON UPDATE CASCADE,
      status TEXT NOT NULL,
      changed_at INTEGER NOT NULL,
      PRIMARY KEY (tracking_code, status)
    )
    ''',
    'CREATE INDEX idx_parcels_owner ON parcels (owner_id)',
    'CREATE INDEX idx_parcels_status ON parcels (status)',
  ];
}