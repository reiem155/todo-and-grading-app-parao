// lib/data/repositories/todo_repository_impl.dart
import 'package:uuid/uuid.dart';
import '../../domain/entities/todo.dart';
import '../datasources/local/database_helper.dart';
import '../datasources/remote/firestore_datasource.dart';
import '../models/todo_model.dart';

class TodoRepository {
  final DatabaseHelper _localDb;
  final FirestoreDataSource _remote;
  final _uuid = const Uuid();

  TodoRepository({
    DatabaseHelper? localDb,
    FirestoreDataSource? remote,
  })  : _localDb = localDb ?? DatabaseHelper(),
        _remote = remote ?? FirestoreDataSource();

  /// Create todo - saves locally first, then syncs to Firebase
  Future<Todo> createTodo({
    required String taskName,
    required String description,
    required DateTime deadline,
  }) async {
    final todo = Todo(
      id: _uuid.v4(),
      taskName: taskName,
      description: description,
      deadline: deadline,
      status: 'pending',
      createdAt: DateTime.now(),
      syncedToFirebase: false,
    );

    final model = TodoModel.fromEntity(todo);

    // Save to SQLite immediately (offline-first)
    await _localDb.insertTodo(model.toSqlite());

    // Try to sync to Firebase
    try {
      await _remote.createTodo(model);
      await _localDb.markAsSynced(todo.id);
      return todo.copyWith(syncedToFirebase: true);
    } catch (e) {
      // Will sync later when connection is restored
      print('[TodoRepository] createTodo sync failed (will retry): $e');
      return todo;
    }
  }

  /// Get all todos — SQLite is source of truth; remote syncs in without duplicates
  Future<List<Todo>> getAllTodos() async {
    // FIX: use INSERT OR REPLACE (upsert) via syncRemoteToLocal to avoid
    // duplicate rows when the same todo already exists in SQLite
    try {
      final remoteTodos = await _remote.getTodos();
      for (final model in remoteTodos) {
        // FIX: upsert instead of blind insert — prevents duplicate rows
        await _localDb.upsertTodo(
          model.copyWith(syncedToFirebase: 1).toSqlite(),
        );
      }
    } catch (e) {
      print('[TodoRepository] getAllTodos remote sync failed (offline?): $e');
    }

    final localData = await _localDb.getAllTodos();
    return localData.map((m) => TodoModel.fromSqlite(m).toEntity()).toList();
  }

  Future<List<Todo>> getTodosByStatus(String status) async {
    final localData = await _localDb.getTodosByStatus(status);
    return localData.map((m) => TodoModel.fromSqlite(m).toEntity()).toList();
  }

  Future<void> updateTodo(Todo todo) async {
    final model = TodoModel.fromEntity(todo);
    await _localDb.updateTodo(model.toSqlite());

    try {
      await _remote.updateTodo(model);
      await _localDb.markAsSynced(todo.id);
    } catch (e) {
      print('[TodoRepository] updateTodo sync failed (will retry): $e');
    }
  }

  Future<void> updateStatus(String id, String status) async {
    final localData = await _localDb.getTodoById(id);
    if (localData != null) {
      final updated = Map<String, dynamic>.from(localData);
      updated['status'] = status;
      updated['synced_to_firebase'] = 0;
      await _localDb.updateTodo(updated);
    }

    try {
      await _remote.updateTodoStatus(id, status);
      await _localDb.markAsSynced(id);
    } catch (e) {
      print('[TodoRepository] updateStatus sync failed (will retry): $e');
    }
  }

  Future<void> deleteTodo(String id) async {
    await _localDb.deleteTodo(id);
    try {
      await _remote.deleteTodo(id);
    } catch (e) {
      print('[TodoRepository] deleteTodo remote failed: $e');
    }
  }

  /// Sync all unsynced local todos to Firebase
  Future<void> syncPendingTodos() async {
    final unsynced = await _localDb.getUnsyncedTodos();
    for (final data in unsynced) {
      try {
        final model = TodoModel.fromSqlite(data);
        await _remote.createTodo(model);
        await _localDb.markAsSynced(model.id);
      } catch (e) {
        print('[TodoRepository] syncPendingTodos failed for ${data['id']}: $e');
      }
    }
  }
}

extension TodoModelExt on TodoModel {
  TodoModel copyWith({
    String? id,
    String? taskName,
    String? description,
    DateTime? deadline,
    String? status,
    DateTime? createdAt,
    int? syncedToFirebase,
  }) {
    return TodoModel(
      id: id ?? this.id,
      taskName: taskName ?? this.taskName,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      syncedToFirebase: syncedToFirebase ?? this.syncedToFirebase,
    );
  }
}
