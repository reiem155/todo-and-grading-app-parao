// lib/data/datasources/local/database_helper.dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../core/constants/app_constants.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, AppConstants.dbName);

    return await openDatabase(
      path,
      version: AppConstants.dbVersion,
      onCreate: _createTables,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.todosTable} (
        id TEXT PRIMARY KEY,
        task_name TEXT NOT NULL,
        description TEXT NOT NULL,
        deadline TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        created_at TEXT NOT NULL,
        synced_to_firebase INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle migrations here
  }

  // ─── TODOS CRUD ────────────────────────────────────────────────────────

  Future<void> insertTodo(Map<String, dynamic> todo) async {
    final db = await database;

    print('[DatabaseHelper] INSERTING TODO');
    print(todo);

    await db.insert(
      AppConstants.todosTable,
      todo,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Upsert a todo — inserts or replaces if the id already exists.
  /// Use this when syncing remote todos to avoid duplicate rows.
  Future<void> upsertTodo(Map<String, dynamic> todo) => insertTodo(todo);

  Future<List<Map<String, dynamic>>> getAllTodos() async {
    final db = await database;
    return await db.query(
      AppConstants.todosTable,
      orderBy: 'created_at DESC',
    );
  }

  Future<Map<String, dynamic>?> getTodoById(String id) async {
    final db = await database;
    final results = await db.query(
      AppConstants.todosTable,
      where: 'id = ?',
      whereArgs: [id],
    );
    return results.isNotEmpty ? results.first : null;
  }

  Future<void> updateTodo(Map<String, dynamic> todo) async {
    final db = await database;
    await db.update(
      AppConstants.todosTable,
      todo,
      where: 'id = ?',
      whereArgs: [todo['id']],
    );
  }

  Future<void> deleteTodo(String id) async {
    final db = await database;
    await db.delete(
      AppConstants.todosTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getUnsyncedTodos() async {
    final db = await database;
    return await db.query(
      AppConstants.todosTable,
      where: 'synced_to_firebase = 0',
    );
  }

  Future<void> markAsSynced(String id) async {
    final db = await database;
    await db.update(
      AppConstants.todosTable,
      {'synced_to_firebase': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> getTodosByStatus(String status) async {
    final db = await database;
    return await db.query(
      AppConstants.todosTable,
      where: 'status = ?',
      whereArgs: [status],
      orderBy: 'deadline ASC',
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}
