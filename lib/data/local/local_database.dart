import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import '../../domain/models/acta.dart';

class LocalDatabase {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'trep.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE actas (
            id TEXT PRIMARY KEY,
            jrvId TEXT NOT NULL,
            veedorId TEXT NOT NULL,
            votosJson TEXT,
            nulos INTEGER DEFAULT 0,
            blanco INTEGER DEFAULT 0,
            fotoPath TEXT,
            firmaHash TEXT,
            deviceHash TEXT,
            status TEXT DEFAULT 'borrador',
            createdAt TEXT NOT NULL,
            syncedAt TEXT
          )
        ''');
      },
    );
  }

  static Future<void> insertActa(Acta acta) async {
    final db = await database;
    await db.insert('actas', acta.toLocalMap(),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<void> updateActa(Acta acta) async {
    final db = await database;
    await db.update('actas', acta.toLocalMap(),
        where: 'id = ?', whereArgs: [acta.id]);
  }

  static Future<List<Acta>> getActasByStatus(ActaStatus status) async {
    final db = await database;
    final maps = await db.query('actas',
        where: 'status = ?', whereArgs: [status.name]);
    return maps.map((m) => Acta.fromLocalMap(m)).toList();
  }

  static Future<List<Acta>> getAllActas() async {
    final db = await database;
    final maps = await db.query('actas', orderBy: 'createdAt DESC');
    return maps.map((m) => Acta.fromLocalMap(m)).toList();
  }

  static Future<Acta?> getActaById(String id) async {
    final db = await database;
    final maps =
        await db.query('actas', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Acta.fromLocalMap(maps.first);
  }

  static Future<void> deleteActa(String id) async {
    final db = await database;
    await db.delete('actas', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> markAsSynced(String id) async {
    final db = await database;
    await db.update(
      'actas',
      {
        'status': ActaStatus.sincronizada.name,
        'syncedAt': DateTime.now().toIso8601String(),
      },
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
