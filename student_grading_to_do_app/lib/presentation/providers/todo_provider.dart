// lib/presentation/providers/todo_provider.dart
import 'package:flutter/foundation.dart';
import '../../domain/entities/todo.dart';
import '../../data/repositories/todo_repository_impl.dart';

enum TodoFilter { all, pending, inProgress, completed }

class TodoProvider extends ChangeNotifier {
  final TodoRepository _repository;

  TodoProvider({TodoRepository? repository})
      : _repository = repository ?? TodoRepository();

  List<Todo> _todos = [];
  bool _isLoading = false;
  String? _error;
  TodoFilter _filter = TodoFilter.all;

  List<Todo> get todos => _filteredTodos;
  bool get isLoading => _isLoading;
  String? get error => _error;
  TodoFilter get filter => _filter;

  List<Todo> get _filteredTodos {
    switch (_filter) {
      case TodoFilter.pending:
        return _todos.where((t) => t.status == 'pending').toList();
      case TodoFilter.inProgress:
        return _todos.where((t) => t.status == 'in_progress').toList();
      case TodoFilter.completed:
        return _todos.where((t) => t.status == 'completed').toList();
      case TodoFilter.all:
        return _todos;
    }
  }

  int get pendingCount => _todos.where((t) => t.status == 'pending').length;
  int get inProgressCount =>
      _todos.where((t) => t.status == 'in_progress').length;
  int get completedCount => _todos.where((t) => t.status == 'completed').length;
  int get overdueCount => _todos.where((t) => t.isOverdue).length;

  void setFilter(TodoFilter filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> loadTodos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _todos = await _repository.getAllTodos();
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTodo({
    required String taskName,
    required String description,
    required DateTime deadline,
  }) async {
    try {
      final todo = await _repository.createTodo(
        taskName: taskName,
        description: description,
        deadline: deadline,
      );
      _todos.insert(0, todo);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> updateStatus(String id, String status) async {
    final idx = _todos.indexWhere((t) => t.id == id);
    if (idx != -1) {
      _todos[idx] = _todos[idx].copyWith(status: status);
      notifyListeners();
    }
    await _repository.updateStatus(id, status);
  }

  Future<void> updateTodo(Todo todo) async {
    await _repository.updateTodo(todo);
    final idx = _todos.indexWhere((t) => t.id == todo.id);
    if (idx != -1) {
      _todos[idx] = todo;
      notifyListeners();
    }
  }

  Future<void> deleteTodo(String id) async {
    _todos.removeWhere((t) => t.id == id);
    notifyListeners();
    await _repository.deleteTodo(id);
  }

  Future<void> syncPending() => _repository.syncPendingTodos();
}
