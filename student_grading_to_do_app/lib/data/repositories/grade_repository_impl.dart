// lib/data/repositories/grade_repository_impl.dart
import '../../domain/entities/student.dart';
import '../datasources/remote/firestore_datasource.dart';

class GradeRepository {
  final FirestoreDataSource _remote;

  GradeRepository({FirestoreDataSource? remote})
      : _remote = remote ?? FirestoreDataSource();

  Future<List<SubjectGrade>> getStudentSubjectGrades(String studentId) async {
    final grades = await _remote.getStudentGrades(studentId);

    // Group by subject
    final Map<String, List<double>> quizzes = {};
    final Map<String, List<double>> exams = {};
    final Map<String, List<double>> activities = {};
    final Map<String, List<double>> projects = {};
    final Map<String, List<double>> orals = {};

    for (final grade in grades) {
      final pct = grade.percentage;
      switch (grade.type) {
        case 'quiz':
          (quizzes[grade.subject] ??= []).add(pct);
          break;
        case 'exam':
          (exams[grade.subject] ??= []).add(pct);
          break;
        case 'activity':
          (activities[grade.subject] ??= []).add(pct);
          break;
        case 'project':
          (projects[grade.subject] ??= []).add(pct);
          break;
        case 'oral_recitation':
          (orals[grade.subject] ??= []).add(pct);
          break;
      }
    }

    final subjects = grades.map((g) => g.subject).toSet();
    final result = <SubjectGrade>[];

    for (final subject in subjects) {
      final quizAvg = _avg(quizzes[subject]);
      final examAvg = _avg(exams[subject]);
      final actAvg = _avg(activities[subject]);
      final projAvg = _avg(projects[subject]);
      final oralAvg = _avg(orals[subject]);

      // Weighted grade: quiz 20%, exam 35%, activity 15%, project 20%, oral 10%
      final finalGrade = (quizAvg * 0.20) +
          (examAvg * 0.35) +
          (actAvg * 0.15) +
          (projAvg * 0.20) +
          (oralAvg * 0.10);

      result.add(SubjectGrade(
        subject: subject,
        quizAverage: quizAvg,
        examAverage: examAvg,
        activityAverage: actAvg,
        projectAverage: projAvg,
        oralAverage: oralAvg,
        attendanceRate: 92.0, // static for demo
        finalGrade: finalGrade,
        letterGrade: SubjectGrade.computeLetter(finalGrade),
      ));
    }

    result.sort((a, b) => a.subject.compareTo(b.subject));
    return result;
  }

  double _avg(List<double>? values) {
    if (values == null || values.isEmpty) return 0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  Future<void> seedData() => _remote.seedStaticData();
}
