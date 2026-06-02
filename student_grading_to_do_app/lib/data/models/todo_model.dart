// lib/data/models/todo_model.dart
import '../../domain/entities/todo.dart';

class TodoModel {
  final String id;
  final String taskName;
  final String description;
  final DateTime deadline;
  final String status;
  final DateTime createdAt;
  final int syncedToFirebase; // 0 = false, 1 = true (SQLite)

  const TodoModel({
    required this.id,
    required this.taskName,
    required this.description,
    required this.deadline,
    required this.status,
    required this.createdAt,
    this.syncedToFirebase = 0,
  });

  // From SQLite
  factory TodoModel.fromSqlite(Map<String, dynamic> map) {
    return TodoModel(
      id: map['id'] ?? '',
      taskName: map['task_name'] ?? '',
      description: map['description'] ?? '',
      deadline: DateTime.tryParse(
            map['deadline']?.toString() ?? '',
          ) ??
          DateTime.now(),
      status: map['status'] ?? 'pending',
      createdAt: DateTime.tryParse(
            map['created_at']?.toString() ?? '',
          ) ??
          DateTime.now(),
      syncedToFirebase: map['synced_to_firebase'] ?? 0,
    );
  }

  // To SQLite
  Map<String, dynamic> toSqlite() => {
        'id': id,
        'task_name': taskName,
        'description': description,
        'deadline': deadline.toIso8601String(),
        'status': status,
        'created_at': createdAt.toIso8601String(),
        'synced_to_firebase': syncedToFirebase,
      };

  // From Firestore
  factory TodoModel.fromFirestore(Map<String, dynamic> map, String docId) {
    DateTime parseDate(dynamic value) {
      if (value == null) return DateTime.now();

      if (value is String) {
        return DateTime.tryParse(value) ?? DateTime.now();
      }

      try {
        return value.toDate();
      } catch (_) {
        return DateTime.now();
      }
    }

    return TodoModel(
      id: docId,
      taskName: map['task_name'] ?? '',
      description: map['description'] ?? '',
      deadline: parseDate(map['deadline']),
      status: map['status'] ?? 'pending',
      createdAt: parseDate(map['created_at']),
      syncedToFirebase: 1,
    );
  }

  // To Firestore
  Map<String, dynamic> toFirestore() => {
        'task_name': taskName,
        'description': description,
        'deadline': deadline.toIso8601String(),
        'status': status,
        'created_at': createdAt.toIso8601String(),
      };

  // To domain entity
  Todo toEntity() => Todo(
        id: id,
        taskName: taskName,
        description: description,
        deadline: deadline,
        status: status,
        createdAt: createdAt,
        syncedToFirebase: syncedToFirebase == 1,
      );

  // From domain entity
  factory TodoModel.fromEntity(Todo todo) => TodoModel(
        id: todo.id,
        taskName: todo.taskName,
        description: todo.description,
        deadline: todo.deadline,
        status: todo.status,
        createdAt: todo.createdAt,
        syncedToFirebase: todo.syncedToFirebase ? 1 : 0,
      );
}
