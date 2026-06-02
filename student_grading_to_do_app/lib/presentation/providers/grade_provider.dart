// lib/presentation/providers/grade_provider.dart
import 'package:flutter/foundation.dart';
import '../../domain/entities/student.dart';
import '../../data/repositories/grade_repository_impl.dart';
import '../../core/constants/app_constants.dart';

class GradeProvider extends ChangeNotifier {
  final GradeRepository _repository;

  GradeProvider({GradeRepository? repository})
      : _repository = repository ?? GradeRepository();

  List<SubjectGrade> _grades = [];
  bool _isLoading = false;
  String? _error;
  bool _seeded = false;

  List<SubjectGrade> get grades => _grades;
  bool get isLoading => _isLoading;
  String? get error => _error;

  double get overallGPA {
    if (_grades.isEmpty) return 0;
    final sum = _grades.fold(0.0, (s, g) => s + g.finalGrade);
    return sum / _grades.length;
  }

  String get overallLetter => SubjectGrade.computeLetter(overallGPA);

  SubjectGrade? getSubjectGrade(String subject) {
    try {
      return _grades.firstWhere((g) => g.subject == subject);
    } catch (_) {
      return null;
    }
  }

  Future<void> loadGrades() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _grades = await _repository.getStudentSubjectGrades(
        AppConstants.staticStudentId,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> seedData() async {
    if (_seeded) return;
    try {
      await _repository.seedData();
      _seeded = true;
      await loadGrades();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
