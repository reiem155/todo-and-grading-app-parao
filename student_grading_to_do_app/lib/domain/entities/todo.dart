// lib/domain/entities/todo.dart
class Todo {
  final String id;
  final String taskName;
  final String description;
  final DateTime deadline;
  final String status; // pending | in_progress | completed
  final DateTime createdAt;
  final bool syncedToFirebase;

  const Todo({
    required this.id,
    required this.taskName,
    required this.description,
    required this.deadline,
    required this.status,
    required this.createdAt,
    this.syncedToFirebase = false,
  });

  Todo copyWith({
    String? id,
    String? taskName,
    String? description,
    DateTime? deadline,
    String? status,
    DateTime? createdAt,
    bool? syncedToFirebase,
  }) {
    return Todo(
      id: id ?? this.id,
      taskName: taskName ?? this.taskName,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      syncedToFirebase: syncedToFirebase ?? this.syncedToFirebase,
    );
  }

  bool get isOverdue =>
      deadline.isBefore(DateTime.now()) && status != 'completed';

  bool get isDueToday {
    final now = DateTime.now();
    return deadline.year == now.year &&
        deadline.month == now.month &&
        deadline.day == now.day;
  }
}
