// lib/core/constants/app_constants.dart

class AppConstants {
  // Firestore collections
  static const String studentsCollection = 'students';
  static const String gradesCollection = 'grades';
  static const String todosCollection = 'todos';
  static const String attendanceCollection = 'attendance';
  static const String quizzesCollection = 'quizzes';
  static const String examsCollection = 'exams';
  static const String activitiesCollection = 'activities';
  static const String oralRecitationsCollection = 'oral_recitations';
  static const String projectsCollection = 'projects';

  // SQLite DB
  static const String dbName = 'student_app.db';
  static const int dbVersion = 1;
  static const String todosTable = 'todos';

  // Static student ID (for demo)
  static const String staticStudentId = 'student_001';
  static const String staticStudentName = 'Alex Rivera';

  // Task status
  static const String statusPending = 'pending';
  static const String statusInProgress = 'in_progress';
  static const String statusCompleted = 'completed';

  // Grade subjects
  static const List<String> subjects = [
    'Mathematics',
    'Science',
    'English',
    'Filipino',
    'History',
    'Computer Science',
    'Physical Education',
    'Values Education',
  ];
}
