// lib/data/models/grade_model.dart
import '../../domain/entities/student.dart';

class GradeModel {
  final String id;
  final String studentId;
  final String subject;
  final String type; // quiz | exam | activity | project | oral_recitation
  final double score;
  final double totalItems;
  final DateTime date;

  const GradeModel({
    required this.id,
    required this.studentId,
    required this.subject,
    required this.type,
    required this.score,
    required this.totalItems,
    required this.date,
  });

  double get percentage => totalItems > 0 ? (score / totalItems) * 100 : 0;

  factory GradeModel.fromFirestore(Map<String, dynamic> map, String docId) {
    return GradeModel(
      id: docId,
      studentId: map['student_id'] ?? '',
      subject: map['subject'] ?? '',
      type: map['type'] ?? '',
      score: (map['score'] ?? 0).toDouble(),
      totalItems: (map['total_items'] ?? 100).toDouble(),
      date: map['date'] != null ? DateTime.parse(map['date']) : DateTime.now(),
    );
  }

  Map<String, dynamic> toFirestore() => {
        'student_id': studentId,
        'subject': subject,
        'type': type,
        'score': score,
        'total_items': totalItems,
        'date': date.toIso8601String(),
      };
}

class StudentModel {
  final String id;
  final String name;
  final String email;
  final String section;

  const StudentModel({
    required this.id,
    required this.name,
    required this.email,
    required this.section,
  });

  factory StudentModel.fromFirestore(Map<String, dynamic> map, String docId) {
    return StudentModel(
      id: docId,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      section: map['section'] ?? '',
    );
  }

  Student toEntity() => Student(
        id: id,
        name: name,
        email: email,
        section: section,
      );
}

// Static seed data for Firebase
class StaticGradesSeeder {
  static List<Map<String, dynamic>> get studentData => [
        {
          'name': 'Alex Rivera',
          'email': 'alex.rivera@school.edu',
          'section': 'BSCS-3A',
        }
      ];

  static List<Map<String, dynamic>> getGradesForStudent(String studentId) {
    return [
      // Mathematics
      {
        'student_id': studentId,
        'subject': 'Mathematics',
        'type': 'quiz',
        'score': 88,
        'total_items': 100,
        'date': '2024-01-15'
      },
      {
        'student_id': studentId,
        'subject': 'Mathematics',
        'type': 'quiz',
        'score': 92,
        'total_items': 100,
        'date': '2024-02-01'
      },
      {
        'student_id': studentId,
        'subject': 'Mathematics',
        'type': 'exam',
        'score': 85,
        'total_items': 100,
        'date': '2024-03-10'
      },
      {
        'student_id': studentId,
        'subject': 'Mathematics',
        'type': 'activity',
        'score': 45,
        'total_items': 50,
        'date': '2024-01-20'
      },
      {
        'student_id': studentId,
        'subject': 'Mathematics',
        'type': 'project',
        'score': 90,
        'total_items': 100,
        'date': '2024-03-25'
      },
      {
        'student_id': studentId,
        'subject': 'Mathematics',
        'type': 'oral_recitation',
        'score': 18,
        'total_items': 20,
        'date': '2024-02-14'
      },

      // Science
      {
        'student_id': studentId,
        'subject': 'Science',
        'type': 'quiz',
        'score': 78,
        'total_items': 100,
        'date': '2024-01-18'
      },
      {
        'student_id': studentId,
        'subject': 'Science',
        'type': 'quiz',
        'score': 82,
        'total_items': 100,
        'date': '2024-02-05'
      },
      {
        'student_id': studentId,
        'subject': 'Science',
        'type': 'exam',
        'score': 79,
        'total_items': 100,
        'date': '2024-03-12'
      },
      {
        'student_id': studentId,
        'subject': 'Science',
        'type': 'activity',
        'score': 40,
        'total_items': 50,
        'date': '2024-01-25'
      },
      {
        'student_id': studentId,
        'subject': 'Science',
        'type': 'project',
        'score': 85,
        'total_items': 100,
        'date': '2024-03-28'
      },
      {
        'student_id': studentId,
        'subject': 'Science',
        'type': 'oral_recitation',
        'score': 16,
        'total_items': 20,
        'date': '2024-02-18'
      },

      // English
      {
        'student_id': studentId,
        'subject': 'English',
        'type': 'quiz',
        'score': 95,
        'total_items': 100,
        'date': '2024-01-20'
      },
      {
        'student_id': studentId,
        'subject': 'English',
        'type': 'quiz',
        'score': 91,
        'total_items': 100,
        'date': '2024-02-08'
      },
      {
        'student_id': studentId,
        'subject': 'English',
        'type': 'exam',
        'score': 93,
        'total_items': 100,
        'date': '2024-03-15'
      },
      {
        'student_id': studentId,
        'subject': 'English',
        'type': 'activity',
        'score': 48,
        'total_items': 50,
        'date': '2024-01-28'
      },
      {
        'student_id': studentId,
        'subject': 'English',
        'type': 'project',
        'score': 96,
        'total_items': 100,
        'date': '2024-04-01'
      },
      {
        'student_id': studentId,
        'subject': 'English',
        'type': 'oral_recitation',
        'score': 19,
        'total_items': 20,
        'date': '2024-02-20'
      },

      // Computer Science
      {
        'student_id': studentId,
        'subject': 'Computer Science',
        'type': 'quiz',
        'score': 98,
        'total_items': 100,
        'date': '2024-01-22'
      },
      {
        'student_id': studentId,
        'subject': 'Computer Science',
        'type': 'quiz',
        'score': 96,
        'total_items': 100,
        'date': '2024-02-10'
      },
      {
        'student_id': studentId,
        'subject': 'Computer Science',
        'type': 'exam',
        'score': 97,
        'total_items': 100,
        'date': '2024-03-18'
      },
      {
        'student_id': studentId,
        'subject': 'Computer Science',
        'type': 'activity',
        'score': 50,
        'total_items': 50,
        'date': '2024-01-30'
      },
      {
        'student_id': studentId,
        'subject': 'Computer Science',
        'type': 'project',
        'score': 99,
        'total_items': 100,
        'date': '2024-04-05'
      },
      {
        'student_id': studentId,
        'subject': 'Computer Science',
        'type': 'oral_recitation',
        'score': 20,
        'total_items': 20,
        'date': '2024-02-22'
      },

      // Filipino
      {
        'student_id': studentId,
        'subject': 'Filipino',
        'type': 'quiz',
        'score': 72,
        'total_items': 100,
        'date': '2024-01-24'
      },
      {
        'student_id': studentId,
        'subject': 'Filipino',
        'type': 'exam',
        'score': 68,
        'total_items': 100,
        'date': '2024-03-20'
      },
      {
        'student_id': studentId,
        'subject': 'Filipino',
        'type': 'activity',
        'score': 38,
        'total_items': 50,
        'date': '2024-02-01'
      },
      {
        'student_id': studentId,
        'subject': 'Filipino',
        'type': 'project',
        'score': 75,
        'total_items': 100,
        'date': '2024-04-08'
      },
      {
        'student_id': studentId,
        'subject': 'Filipino',
        'type': 'oral_recitation',
        'score': 14,
        'total_items': 20,
        'date': '2024-02-25'
      },

      // History
      {
        'student_id': studentId,
        'subject': 'History',
        'type': 'quiz',
        'score': 80,
        'total_items': 100,
        'date': '2024-01-26'
      },
      {
        'student_id': studentId,
        'subject': 'History',
        'type': 'exam',
        'score': 76,
        'total_items': 100,
        'date': '2024-03-22'
      },
      {
        'student_id': studentId,
        'subject': 'History',
        'type': 'activity',
        'score': 42,
        'total_items': 50,
        'date': '2024-02-03'
      },
      {
        'student_id': studentId,
        'subject': 'History',
        'type': 'project',
        'score': 82,
        'total_items': 100,
        'date': '2024-04-10'
      },
      {
        'student_id': studentId,
        'subject': 'History',
        'type': 'oral_recitation',
        'score': 17,
        'total_items': 20,
        'date': '2024-03-01'
      },
    ];
  }
}
