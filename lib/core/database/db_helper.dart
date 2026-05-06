import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../models/report.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get database async {
    _db ??= await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'wattiq.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE reports (
            id           INTEGER PRIMARY KEY AUTOINCREMENT,
            title        TEXT    NOT NULL,
            propertyType TEXT    NOT NULL,
            damageLevel  TEXT    NOT NULL,
            description  TEXT,
            latitude     REAL    NOT NULL,
            longitude    REAL    NOT NULL,
            address      TEXT,
            imagePaths   TEXT,
            status       TEXT    DEFAULT 'draft',
            createdAt    TEXT    NOT NULL,
            reportNumber TEXT    NOT NULL
          )
        ''');
      },
    );
  }

  static Future<int> insertReport(Report report) async {
    final db = await database;
    return db.insert('reports', report.toMap());
  }

  static Future<List<Report>> getAllReports() async {
    final db = await database;
    final maps = await db.query('reports', orderBy: 'createdAt DESC');
    return maps.map((m) => Report.fromMap(m)).toList();
  }

  static Future<void> updateStatus(int id, String status) async {
    final db = await database;
    await db.update('reports', {'status': status},
        where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteReport(int id) async {
    final db = await database;
    await db.delete('reports', where: 'id = ?', whereArgs: [id]);
  }

  static Future<void> deleteAll() async {
    final db = await database;
    await db.delete('reports');
  }
}
