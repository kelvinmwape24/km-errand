import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._();
  DatabaseHelper._();
  static Database? _db;
  Future<Database> get db async => _db ??= await _init();
  Future<Database> _init() async {
    final path = join(await getDatabasesPath(), 'kmerrand.db');
    return openDatabase(path, version: 4, onCreate: _create, onUpgrade: _upgrade);
  }
  Future<void> _upgrade(Database db, int oldV, int newV) async {
    if (oldV < 2) {
      await db.execute('ALTER TABLE errands ADD COLUMN route TEXT NOT NULL DEFAULT "campusToTown"');
      await db.execute('ALTER TABLE errands ADD COLUMN size TEXT NOT NULL DEFAULT "small"');
      await db.execute('ALTER TABLE errands ADD COLUMN budget_type TEXT NOT NULL DEFAULT "typed"');
      await db.execute('ALTER TABLE errands ADD COLUMN budget_photo_path TEXT');
      await db.execute('ALTER TABLE errands ADD COLUMN lat REAL');
      await db.execute('ALTER TABLE errands ADD COLUMN lng REAL');
    }
    if (oldV < 4) {
      await db.execute('ALTER TABLE users ADD COLUMN hostel TEXT NOT NULL DEFAULT \'\'');
    }
    if (oldV < 3) {
      await db.execute('CREATE TABLE IF NOT EXISTS prices(id INTEGER PRIMARY KEY AUTOINCREMENT, shop TEXT NOT NULL, name TEXT NOT NULL, unit TEXT NOT NULL, price REAL NOT NULL, available INTEGER NOT NULL DEFAULT 1)');
    }
  }
  Future<void> _create(Database db, int v) async {
    await db.execute('CREATE TABLE users(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, phone TEXT NOT NULL UNIQUE, role TEXT NOT NULL, hostel TEXT NOT NULL DEFAULT '', created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE errands(id INTEGER PRIMARY KEY AUTOINCREMENT, student_id INTEGER NOT NULL, rider_id INTEGER, title TEXT NOT NULL, description TEXT NOT NULL, pickup TEXT NOT NULL, dropoff TEXT NOT NULL, fee REAL NOT NULL, status TEXT NOT NULL, created_at TEXT NOT NULL, updated_at TEXT NOT NULL, route TEXT NOT NULL DEFAULT "campusToTown", size TEXT NOT NULL DEFAULT "small", budget_type TEXT NOT NULL DEFAULT "typed", budget_photo_path TEXT, lat REAL, lng REAL)');
    await db.execute('CREATE TABLE errand_events(id INTEGER PRIMARY KEY AUTOINCREMENT, errand_id INTEGER NOT NULL, event TEXT NOT NULL, actor_id INTEGER, created_at TEXT NOT NULL)');
    await db.execute('CREATE TABLE prices(id INTEGER PRIMARY KEY AUTOINCREMENT, shop TEXT NOT NULL, name TEXT NOT NULL, unit TEXT NOT NULL, price REAL NOT NULL, available INTEGER NOT NULL DEFAULT 1)');
    await db.execute('CREATE TABLE sync_queue(id INTEGER PRIMARY KEY AUTOINCREMENT, entity TEXT NOT NULL, payload TEXT NOT NULL, attempts INTEGER NOT NULL DEFAULT 0, last_error TEXT, created_at TEXT NOT NULL)');
  }
}
