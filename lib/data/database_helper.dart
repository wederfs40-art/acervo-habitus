import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/models.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  static final ValueNotifier<int> dataVersion = ValueNotifier<int>(0);
  void _notify() => dataVersion.value++;

  Database? _db;

  Future<void> closeDatabase() async {
    if (_db != null) {
      await _db!.close();
      _db = null;
    }
  }

  Future<Database> get database async {
    if (_db != null) return _db!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'acervo_habitus.db');
    _db = await openDatabase(
      fullPath,
      version: 8,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE shooter_profile (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            full_name TEXT NOT NULL,
            email TEXT NOT NULL DEFAULT '',
            cpf TEXT NOT NULL,
            birth_date TEXT NOT NULL,
            cr_number TEXT NOT NULL DEFAULT '',
            phone TEXT NOT NULL DEFAULT '',
            gender TEXT NOT NULL DEFAULT 'Masculino',
            photo_path TEXT NOT NULL DEFAULT '',
            biometric_enabled INTEGER NOT NULL DEFAULT 1,
            access_pin TEXT NOT NULL DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE clubs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            city_state TEXT NOT NULL,
            address TEXT NOT NULL DEFAULT '',
            cr_or_cnpj TEXT NOT NULL DEFAULT '',
            membership_number TEXT NOT NULL DEFAULT '',
            logo_path TEXT NOT NULL DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE weapons (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            brand TEXT NOT NULL,
            model TEXT NOT NULL,
            type TEXT NOT NULL,
            caliber TEXT NOT NULL,
            size_category TEXT NOT NULL DEFAULT 'Curta',
            bore_type TEXT NOT NULL DEFAULT 'Raiada',
            usage_control TEXT NOT NULL DEFAULT 'Permitido',
            serial_number TEXT NOT NULL,
            sigma_sinarm TEXT NOT NULL,
            collection_category TEXT NOT NULL,
            doc_status TEXT NOT NULL,
            is_club_weapon INTEGER NOT NULL DEFAULT 0,
            image_path TEXT NOT NULL DEFAULT '',
            craf_pdf_path TEXT NOT NULL DEFAULT ''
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
            notes TEXT NOT NULL DEFAULT '',
            pdf_path TEXT NOT NULL DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE habitualities (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            date_time TEXT NOT NULL,
            club_name TEXT NOT NULL,
            location_label TEXT NOT NULL DEFAULT '',
            weapon_id INTEGER,
            weapon_name TEXT NOT NULL,
            caliber TEXT NOT NULL,
            ammo_count INTEGER NOT NULL,
            modality TEXT NOT NULL,
            is_club_weapon INTEGER NOT NULL DEFAULT 0,
            notes TEXT NOT NULL DEFAULT '',
            anexo_path TEXT NOT NULL DEFAULT ''
          )
        ''');

        await db.execute('''
          CREATE TABLE tournaments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            date TEXT NOT NULL,
            club_name TEXT NOT NULL,
            weapon_caliber TEXT NOT NULL,
            score REAL NOT NULL,
            max_score REAL NOT NULL,
            placement INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE ammo_stock (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            caliber TEXT NOT NULL,
            brand_batch TEXT NOT NULL,
            quantity INTEGER NOT NULL,
            date TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT ''
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS shooter_profile (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              full_name TEXT NOT NULL,
              cpf TEXT NOT NULL,
              birth_date TEXT NOT NULL,
              cr_number TEXT NOT NULL DEFAULT ''
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS clubs (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              city_state TEXT NOT NULL,
              cr_or_cnpj TEXT NOT NULL DEFAULT '',
              membership_number TEXT NOT NULL DEFAULT ''
            )
          ''');
          await db.execute(
              "ALTER TABLE weapons ADD COLUMN size_category TEXT NOT NULL DEFAULT 'Curta'");
          await db.execute(
              "ALTER TABLE weapons ADD COLUMN bore_type TEXT NOT NULL DEFAULT 'Raiada'");
          await db.execute(
              "ALTER TABLE weapons ADD COLUMN usage_control TEXT NOT NULL DEFAULT 'Permitido'");
          await db.execute(
              "ALTER TABLE habitualities ADD COLUMN location_label TEXT NOT NULL DEFAULT ''");
          await db.execute(
              "ALTER TABLE habitualities ADD COLUMN is_club_weapon INTEGER NOT NULL DEFAULT 0");
        if (oldVersion < 8) {
          await db.execute(
              "ALTER TABLE clubs ADD COLUMN address TEXT NOT NULL DEFAULT ''");
        }
        if (oldVersion < 3) {
          await db.execute(
              "ALTER TABLE shooter_profile ADD COLUMN email TEXT NOT NULL DEFAULT ''");
          await db.execute(
              "ALTER TABLE shooter_profile ADD COLUMN phone TEXT NOT NULL DEFAULT ''");
          await db.execute(
              "ALTER TABLE shooter_profile ADD COLUMN gender TEXT NOT NULL DEFAULT 'Masculino'");
        if (oldVersion < 8) {
          await db.execute(
              "ALTER TABLE clubs ADD COLUMN address TEXT NOT NULL DEFAULT ''");
        }
        if (oldVersion < 4) {
          await db.execute(
              "ALTER TABLE shooter_profile ADD COLUMN photo_path TEXT NOT NULL DEFAULT ''");
          await db.execute(
              "ALTER TABLE clubs ADD COLUMN logo_path TEXT NOT NULL DEFAULT ''");
          await db.execute(
              "ALTER TABLE weapons ADD COLUMN image_path TEXT NOT NULL DEFAULT ''");
          await db.execute(
              "ALTER TABLE weapons ADD COLUMN craf_pdf_path TEXT NOT NULL DEFAULT ''");
          await db.execute(
              "ALTER TABLE documents ADD COLUMN pdf_path TEXT NOT NULL DEFAULT ''");
        if (oldVersion < 8) {
          await db.execute(
              "ALTER TABLE clubs ADD COLUMN address TEXT NOT NULL DEFAULT ''");
        }
        if (oldVersion < 5) {
          await db.execute(
              "ALTER TABLE habitualities ADD COLUMN anexo_path TEXT NOT NULL DEFAULT ''");
        if (oldVersion < 8) {
          await db.execute(
              "ALTER TABLE clubs ADD COLUMN address TEXT NOT NULL DEFAULT ''");
        }
        if (oldVersion < 6) {
          await db.execute(
              "ALTER TABLE shooter_profile ADD COLUMN biometric_enabled INTEGER NOT NULL DEFAULT 1");
          await db.execute(
              "ALTER TABLE shooter_profile ADD COLUMN access_pin TEXT NOT NULL DEFAULT ''");
        if (oldVersion < 8) {
          await db.execute(
              "ALTER TABLE clubs ADD COLUMN address TEXT NOT NULL DEFAULT ''");
        }
        if (oldVersion < 7) {
          await db.execute('''
            CREATE TABLE IF NOT EXISTS tournaments (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              date TEXT NOT NULL,
              club_name TEXT NOT NULL,
              weapon_caliber TEXT NOT NULL,
              score REAL NOT NULL,
              max_score REAL NOT NULL,
              placement INTEGER NOT NULL DEFAULT 0
            )
          ''');
          await db.execute('''
            CREATE TABLE IF NOT EXISTS ammo_stock (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              caliber TEXT NOT NULL,
              brand_batch TEXT NOT NULL,
              quantity INTEGER NOT NULL,
              date TEXT NOT NULL,
              notes TEXT NOT NULL DEFAULT ''
            )
          ''');
        if (oldVersion < 8) {
          await db.execute(
              "ALTER TABLE clubs ADD COLUMN address TEXT NOT NULL DEFAULT ''");
        }
      },
    );
    return _db!;
  }

  // --- Profile ---
  Future<ShooterProfile?> getProfile() async {
    final db = await database;
    final rows = await db.query('shooter_profile', limit: 1);
    if (rows.isEmpty) return null;
    return ShooterProfile.fromMap(rows.first);
  }

  Future<int> saveProfile(ShooterProfile profile) async {
    final db = await database;
    await db.delete('shooter_profile');
    return db.insert('shooter_profile', profile.toMap());
  }

  // --- Clubs ---
  Future<List<ClubEntity>> getClubs() async {
    final db = await database;
    final rows = await db.query('clubs', orderBy: 'name ASC');
    return rows.map(ClubEntity.fromMap).toList();
  }

  Future<int> insertClub(ClubEntity club) async {
    final db = await database;
    final id = await db.insert('clubs', club.toMap());
    _notify();
    return id;
  }

  Future<int> updateClub(ClubEntity club) async {
    final db = await database;
    final res = await db.update(
      'clubs',
      club.toMap(),
      where: 'id = ?',
      whereArgs: [club.id],
    );
    _notify();
    return res;
  }

  Future<int> deleteClub(int id) async {
    final db = await database;
    return db.delete('clubs', where: 'id = ?', whereArgs: [id]);
  }

  // --- Weapons ---
  Future<List<Weapon>> getWeapons() async {
    final db = await database;
    final rows = await db.query('weapons', orderBy: 'id DESC');
    return rows.map(Weapon.fromMap).toList();
  }

  Future<int> insertWeapon(Weapon weapon) async {
    final db = await database;
    final id = await db.insert('weapons', weapon.toMap());
    _notify();
    return id;
  }

  Future<int> updateWeapon(Weapon weapon) async {
    final db = await database;
    return db.update(
      'weapons',
      weapon.toMap(),
      where: 'id = ?',
      whereArgs: [weapon.id],
    );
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
    final id = await db.insert('documents', doc.toMap());
    _notify();
    return id;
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
    final id = await db.insert('habitualities', record.toMap());
    _notify();
    return id;
  }

  Future<int> deleteHabituality(int id) async {
    final db = await database;
    return db.delete('habitualities', where: 'id = ?', whereArgs: [id]);
  }
}

extension DatabaseHelperExtras on DatabaseHelper {
  Future<List<TournamentRecord>> getTournaments() async {
    final db = await database;
    final rows = await db.query('tournaments', orderBy: 'date DESC');
    return rows.map(TournamentRecord.fromMap).toList();
  }

  Future<int> insertTournament(TournamentRecord record) async {
    final db = await database;
    return db.insert('tournaments', record.toMap());
  }

  Future<int> deleteTournament(int id) async {
    final db = await database;
    return db.delete('tournaments', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<AmmoMovement>> getAmmoMovements() async {
    final db = await database;
    final rows = await db.query('ammo_stock', orderBy: 'date DESC');
    return rows.map(AmmoMovement.fromMap).toList();
  }

  Future<int> insertAmmoMovement(AmmoMovement m) async {
    final db = await database;
    return db.insert('ammo_stock', m.toMap());
  }

  Future<int> deleteAmmoMovement(int id) async {
    final db = await database;
    return db.delete('ammo_stock', where: 'id = ?', whereArgs: [id]);
  }
}
