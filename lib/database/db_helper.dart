import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/booking.dart';
import '../models/category.dart';

class DBHelper {
  DBHelper._();
  static final DBHelper instance = DBHelper._();

  static const _databaseName = 'booking_app.db';
  static const _databaseVersion = 1;
  static const _table = 'bookings';

  Database? _db;

  Future<Database> get database async {
    _db ??= await _initDatabase();
    return _db!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _databaseName);
    return openDatabase(
      path,
      version: _databaseVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_table (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        category TEXT NOT NULL,
        customerName TEXT NOT NULL,
        phone TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        numberOfPeople INTEGER NOT NULL DEFAULT 1,
        price REAL NOT NULL DEFAULT 0,
        notes TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'pending',
        createdAt TEXT NOT NULL
      )
    ''');
  }

  // === CRUD ===
  Future<int> insert(Booking booking) async {
    final db = await database;
    return db.insert(_table, booking.toMap());
  }

  Future<int> update(Booking booking) async {
    final db = await database;
    return db.update(
      _table,
      booking.toMap(),
      where: 'id = ?',
      whereArgs: [booking.id],
    );
  }

  Future<int> delete(String id) async {
    final db = await database;
    return db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Booking>> getAll({BookingCategory? categoryFilter}) async {
    final db = await database;
    final rows = await db.query(
      _table,
      where: categoryFilter != null ? 'category = ?' : null,
      whereArgs: categoryFilter != null ? [categoryFilter.id] : null,
      orderBy: 'date ASC, time ASC',
    );
    return rows.map(Booking.fromMap).toList();
  }

  Future<Booking?> getById(String id) async {
    final db = await database;
    final rows = await db.query(_table, where: 'id = ?', whereArgs: [id]);
    if (rows.isEmpty) return null;
    return Booking.fromMap(rows.first);
  }

  Future<Map<String, int>> getStatsByCategory() async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT category, COUNT(*) AS count FROM $_table GROUP BY category',
    );
    final stats = <String, int>{};
    for (final row in result) {
      stats[row['category'] as String] = row['count'] as int;
    }
    return stats;
  }

  Future<int> getTotalCount() async {
    final db = await database;
    final result =
        await db.rawQuery('SELECT COUNT(*) AS count FROM $_table');
    return Sqflite.firstIntValue(result) ?? 0;
  }
}
