import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'acervo_habitus.db');
    _db = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE weapons (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            brand TEXT NOT NULL,
            model TEXT NOT NULL,
            type TEXT NOT NULL,
            caliber TEXT NOT NULL,
            serial_number TEXT NOT NULL,
            sigma_sinarm TEXT NOT NULL,
            collection_category TEXT NOT NULL,
            doc_status TEXT NOT NULL,
            is_club_weapon INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE documents (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            type TEXT NOT NULL,
            number TEXT NOT NULL,
            issue_date TEXT,
            expiration_date TEXT,
            notes TEXT NOT NULL DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE habitualities (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date_time TEXT NOT NULL,
            club_name TEXT NOT NULL,
            weapon_id INTEGER,
            weapon_name TEXT NOT NULL,
            caliber TEXT NOT NULL,
            ammo_count INTEGER NOT NULL,
            modality TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT ''
          )
        ''');
      },
    );
    return _db!;
  }

  // --- Weapons ---
  Future<List<Weapon>> getWeapons() async {
    final db = await database;
    final rows = await db.query('weapons', orderBy: 'id DESC');
    return rows.map(Weapon.fromMap).toList();
  }

  Future<int> insertWeapon(Weapon weapon) async {
    final db = await database;
    return db.insert('weapons', weapon.toMap());
  }

  Future<int> deleteWeapon(int id) async {
    final db = await database;
    return db.delete('weapons', where: 'id = ?', whereArgs: [id]);
  }

  // --- Documents ---
  Future<List<ShooterDocument>> getDocuments() async {
    final db = await database;
    final rows = await db.query('documents', orderBy: 'expiration_date ASC');
    return rows.map(ShooterDocument.fromMap).toList();
  }

  Future<int> insertDocument(ShooterDocument doc) async {
    final db = await database;
    return db.insert('documents', doc.toMap());
  }

  Future<int> deleteDocument(int id) async {
    final db = await database;
    return db.delete('documents', where: 'id = ?', whereArgs: [id]);
  }

  // --- Habitualities ---
  Future<List<HabitualityRecord>> getHabitualities() async {
    final db = await database;
    final rows = await db.query('habitualities', orderBy: 'date_time DESC');
    return rows.map(HabitualityRecord.fromMap).toList();
  }

  Future<int> insertHabituality(HabitualityRecord record) async {
    final db = await database;
    return db.insert('habitualities', record.toMap());
  }

  Future<int> deleteHabituality(int id) async {
    final db = await database;
    return db.delete('habitualities', where: 'id = ?', whereArgs: [id]);
  }
}
