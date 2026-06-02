// lib/domain/entities/student.dart
class Student {
  final String id;
  final String name;
  final String email;
  final String section;

  const Student({
    required this.id,
    required this.name,
    required this.email,
    required this.section,
  });
}

// lib/domain/entities/subject_grade.dart
class SubjectGrade {
  final String subject;
  final double quizAverage;
  final double examAverage;
  final double activityAverage;
  final double projectAverage;
  final double oralAverage;
  final double attendanceRate;
  final double finalGrade;
  final String letterGrade;

  const SubjectGrade({
    required this.subject,
    required this.quizAverage,
    required this.examAverage,
    required this.activityAverage,
    required this.projectAverage,
    required this.oralAverage,
    required this.attendanceRate,
    required this.finalGrade,
    required this.letterGrade,
  });

  static String computeLetter(double grade) {
    if (grade >= 90) return 'A';
    if (grade >= 80) return 'B';
    if (grade >= 70) return 'C';
    if (grade >= 60) return 'D';
    return 'F';
  }
}
