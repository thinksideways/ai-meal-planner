import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'meal_planner.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE settings (
        id INTEGER PRIMARY KEY,
        isVegan INTEGER,
        isVegetarian INTEGER,
        isKosher INTEGER,
        isHalal INTEGER,
        isKeto INTEGER,
        isGlutenFree INTEGER
      )
    ''');
    await db.execute('''
      CREATE TABLE allergies (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        allergy TEXT
      )
    ''');
    
    // Initialize default settings
    await db.insert('settings', {
      'id': 1,
      'isVegan': 0,
      'isVegetarian': 0,
      'isKosher': 0,
      'isHalal': 0,
      'isKeto': 0,
      'isGlutenFree': 0,
    });
  }

  Future<Map<String, dynamic>> getSettings() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('settings', where: 'id = ?', whereArgs: [1]);
    if (maps.isNotEmpty) {
      return maps.first;
    }
    return {};
  }

  Future<void> updateSetting(String column, bool value) async {
    Database db = await database;
    await db.update(
      'settings',
      {column: value ? 1 : 0},
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  Future<List<String>> getAllergies() async {
    Database db = await database;
    List<Map<String, dynamic>> maps = await db.query('allergies');
    return List.generate(maps.length, (i) => maps[i]['allergy'] as String);
  }

  Future<void> addAllergy(String allergy) async {
    Database db = await database;
    await db.insert('allergies', {'allergy': allergy});
  }

  Future<void> removeAllergy(String allergy) async {
    Database db = await database;
    await db.delete('allergies', where: 'allergy = ?', whereArgs: [allergy]);
  }
}
