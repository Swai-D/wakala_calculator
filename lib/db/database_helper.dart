import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:uuid/uuid.dart';
import '../models/network.dart';
import '../models/daily_entry.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static Database? _database;
  final _uuid = const Uuid();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'wakala_calculator.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE networks (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        icon_key TEXT NOT NULL,
        color_value INTEGER NOT NULL,
        sort_order INTEGER NOT NULL,
        is_cash INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE daily_entries (
        id TEXT PRIMARY KEY,
        date TEXT NOT NULL,
        amounts_json TEXT NOT NULL,
        capital_at_entry REAL NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    await _seedDefaults(db);
  }

  Future<void> _seedDefaults(Database db) async {
    final defaults = [
      NetworkModel(id: _uuid.v4(), name: 'M-Pesa', iconKey: 'device-mobile', colorValue: 0xFF16A34A, sortOrder: 0),
      NetworkModel(id: _uuid.v4(), name: 'Tigo-Pesa', iconKey: 'device-mobile', colorValue: 0xFF2563EB, sortOrder: 1),
      NetworkModel(id: _uuid.v4(), name: 'Airtel money', iconKey: 'device-mobile', colorValue: 0xFFDC2626, sortOrder: 2),
      NetworkModel(id: _uuid.v4(), name: 'Halo-Pesa', iconKey: 'device-mobile', colorValue: 0xFFEA580C, sortOrder: 3),
      NetworkModel(id: _uuid.v4(), name: 'Cash mkononi', iconKey: 'cash', colorValue: 0xFF0F766E, sortOrder: 4, isCash: true),
      NetworkModel(id: _uuid.v4(), name: 'Pending', iconKey: 'clock', colorValue: 0xFFCA8A04, sortOrder: 5),
    ];

    for (final n in defaults) {
      await db.insert('networks', n.toMap());
    }

    await db.insert('settings', {'key': 'capital', 'value': '1650000'});
  }

  // ---------------- Networks ----------------

  Future<List<NetworkModel>> getNetworks() async {
    final db = await database;
    final maps = await db.query('networks', orderBy: 'sort_order ASC');
    return maps.map((m) => NetworkModel.fromMap(m)).toList();
  }

  Future<NetworkModel> addNetwork({
    required String name,
    required String iconKey,
    required int colorValue,
  }) async {
    final db = await database;
    final countResult = await db.rawQuery('SELECT COUNT(*) as c FROM networks');
    final count = Sqflite.firstIntValue(countResult) ?? 0;

    final network = NetworkModel(
      id: _uuid.v4(),
      name: name,
      iconKey: iconKey,
      colorValue: colorValue,
      sortOrder: count,
    );
    await db.insert('networks', network.toMap());
    return network;
  }

  Future<void> updateNetwork(NetworkModel network) async {
    final db = await database;
    await db.update(
      'networks',
      network.toMap(),
      where: 'id = ?',
      whereArgs: [network.id],
    );
  }

  Future<void> deleteNetwork(String id) async {
    final db = await database;
    await db.delete('networks', where: 'id = ?', whereArgs: [id]);
  }

  // ---------------- Settings (capital) ----------------

  Future<double> getCapital() async {
    final db = await database;
    final result = await db.query('settings', where: 'key = ?', whereArgs: ['capital']);
    if (result.isEmpty) return 0;
    return double.tryParse(result.first['value'] as String) ?? 0;
  }

  Future<void> setCapital(double value) async {
    final db = await database;
    await db.update(
      'settings',
      {'value': value.toString()},
      where: 'key = ?',
      whereArgs: ['capital'],
    );
  }

  // ---------------- Daily entries ----------------

  Future<DailyEntry?> getEntryForDate(DateTime date) async {
    final db = await database;
    final dateStr = _dateOnly(date);
    final result = await db.query(
      'daily_entries',
      where: "date(date) = date(?)",
      whereArgs: [dateStr],
      orderBy: 'date DESC',
      limit: 1,
    );
    if (result.isEmpty) return null;
    return DailyEntry.fromMap(result.first);
  }

  Future<DailyEntry?> getLatestEntry() async {
    final db = await database;
    final result = await db.query('daily_entries', orderBy: 'date DESC', limit: 1);
    if (result.isEmpty) return null;
    return DailyEntry.fromMap(result.first);
  }

  Future<List<DailyEntry>> getAllEntries({int? limit}) async {
    final db = await database;
    final result = await db.query('daily_entries', orderBy: 'date DESC', limit: limit);
    return result.map((m) => DailyEntry.fromMap(m)).toList();
  }

  Future<void> saveEntry(DailyEntry entry) async {
    final db = await database;
    final existing = await getEntryForDate(entry.date);
    if (existing != null) {
      await db.update(
        'daily_entries',
        entry.toMap(),
        where: 'id = ?',
        whereArgs: [existing.id],
      );
    } else {
      await db.insert('daily_entries', entry.toMap());
    }
  }

  String _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day).toIso8601String();
  }
}
