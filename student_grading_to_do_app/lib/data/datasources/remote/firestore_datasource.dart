// lib/data/datasources/remote/firestore_datasource.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/constants/app_constants.dart';
import '../../models/grade_model.dart';
import '../../models/todo_model.dart';

class FirestoreDataSource {
  final FirebaseFirestore _firestore;

  FirestoreDataSource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  // ─── GRADES ──────────────────────────────────────────────────────────────

  Future<List<GradeModel>> getStudentGrades(String studentId) async {
    final grades = <GradeModel>[];

    final collections = [
      AppConstants.quizzesCollection,
      AppConstants.examsCollection,
      AppConstants.activitiesCollection,
      AppConstants.projectsCollection,
      AppConstants.oralRecitationsCollection,
    ];

    final typeMap = {
      AppConstants.quizzesCollection: 'quiz',
      AppConstants.examsCollection: 'exam',
      AppConstants.activitiesCollection: 'activity',
      AppConstants.projectsCollection: 'project',
      AppConstants.oralRecitationsCollection: 'oral_recitation',
    };

    for (final collection in collections) {
      try {
        final snapshot = await _firestore
            .collection(collection)
            .where('student_id', isEqualTo: studentId)
            .get();

        for (final doc in snapshot.docs) {
          // FIX: doc.data() returns an unmodifiable map — copy it before mutating
          final data = Map<String, dynamic>.from(doc.data());
          data['type'] = typeMap[collection]!;
          grades.add(GradeModel.fromFirestore(data, doc.id));
        }
      } catch (e, stack) {
        // FIX: log errors instead of silently swallowing them
        print(
            '[FirestoreDataSource] getStudentGrades error ($collection): $e\n$stack');
      }
    }

    return grades;
  }

  /// Seed static grades into Firestore (call once from settings)
  Future<void> seedStaticData() async {
    const studentId = AppConstants.staticStudentId;

    // Seed student doc if missing
    final studentRef =
        _firestore.collection(AppConstants.studentsCollection).doc(studentId);

    final studentDoc = await studentRef.get();
    if (!studentDoc.exists) {
      await studentRef.set({
        'name': AppConstants.staticStudentName,
        'email': 'alex.rivera@school.edu',
        'section': 'BSCS-3A',
        'created_at': FieldValue.serverTimestamp(),
      });
    }

    // FIX: guard against duplicate grade seeding — check before writing
    final existingCheck = await _firestore
        .collection(AppConstants.quizzesCollection)
        .where('student_id', isEqualTo: studentId)
        .limit(1)
        .get();

    if (existingCheck.docs.isNotEmpty) {
      print('[FirestoreDataSource] Grades already seeded. Skipping.');
      return;
    }

    // FIX: StaticGradesSeeder was called but never defined — inline the seed data
    final grades = _buildSeedGrades(studentId);

    final collectionMap = {
      'quiz': AppConstants.quizzesCollection,
      'exam': AppConstants.examsCollection,
      'activity': AppConstants.activitiesCollection,
      'project': AppConstants.projectsCollection,
      'oral_recitation': AppConstants.oralRecitationsCollection,
    };

    // FIX: Firestore batch limit is 500 — chunk to be safe
    const chunkSize = 499;
    for (var i = 0; i < grades.length; i += chunkSize) {
      final chunk = grades.sublist(i, (i + chunkSize).clamp(0, grades.length));
      final batch = _firestore.batch();
      for (final grade in chunk) {
        final collectionName = collectionMap[grade['type']];
        if (collectionName == null) continue;
        final ref = _firestore.collection(collectionName).doc();
        batch.set(ref, {
          ...grade,
          'created_at': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    }

    print(
        '[FirestoreDataSource] Seeding complete: ${grades.length} grades added.');
  }

  /// All seed data in one place — replaces the missing StaticGradesSeeder class
  List<Map<String, dynamic>> _buildSeedGrades(String studentId) {
    return [
      // ── Quizzes ──
      {
        'student_id': studentId,
        'type': 'quiz',
        'subject': 'Mathematics',
        'score': 88,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'quiz',
        'subject': 'Mathematics',
        'score': 92,
        'total': 100,
        'term': '2nd'
      },
      {
        'student_id': studentId,
        'type': 'quiz',
        'subject': 'Science',
        'score': 85,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'quiz',
        'subject': 'Science',
        'score': 90,
        'total': 100,
        'term': '2nd'
      },
      {
        'student_id': studentId,
        'type': 'quiz',
        'subject': 'English',
        'score': 78,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'quiz',
        'subject': 'English',
        'score': 82,
        'total': 100,
        'term': '2nd'
      },
      {
        'student_id': studentId,
        'type': 'quiz',
        'subject': 'Filipino',
        'score': 91,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'quiz',
        'subject': 'Filipino',
        'score': 87,
        'total': 100,
        'term': '2nd'
      },
      // ── Exams ──
      {
        'student_id': studentId,
        'type': 'exam',
        'subject': 'Mathematics',
        'score': 84,
        'total': 100,
        'term': 'Midterm'
      },
      {
        'student_id': studentId,
        'type': 'exam',
        'subject': 'Mathematics',
        'score': 89,
        'total': 100,
        'term': 'Final'
      },
      {
        'student_id': studentId,
        'type': 'exam',
        'subject': 'Science',
        'score': 80,
        'total': 100,
        'term': 'Midterm'
      },
      {
        'student_id': studentId,
        'type': 'exam',
        'subject': 'Science',
        'score': 86,
        'total': 100,
        'term': 'Final'
      },
      {
        'student_id': studentId,
        'type': 'exam',
        'subject': 'English',
        'score': 76,
        'total': 100,
        'term': 'Midterm'
      },
      {
        'student_id': studentId,
        'type': 'exam',
        'subject': 'English',
        'score': 81,
        'total': 100,
        'term': 'Final'
      },
      {
        'student_id': studentId,
        'type': 'exam',
        'subject': 'Filipino',
        'score': 88,
        'total': 100,
        'term': 'Midterm'
      },
      {
        'student_id': studentId,
        'type': 'exam',
        'subject': 'Filipino',
        'score': 93,
        'total': 100,
        'term': 'Final'
      },
      // ── Activities ──
      {
        'student_id': studentId,
        'type': 'activity',
        'subject': 'Mathematics',
        'score': 95,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'activity',
        'subject': 'Science',
        'score': 88,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'activity',
        'subject': 'English',
        'score': 84,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'activity',
        'subject': 'Filipino',
        'score': 90,
        'total': 100,
        'term': '1st'
      },
      // ── Projects ──
      {
        'student_id': studentId,
        'type': 'project',
        'subject': 'Mathematics',
        'score': 91,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'project',
        'subject': 'Science',
        'score': 87,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'project',
        'subject': 'English',
        'score': 83,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'project',
        'subject': 'Filipino',
        'score': 94,
        'total': 100,
        'term': '1st'
      },
      // ── Oral Recitations ──
      {
        'student_id': studentId,
        'type': 'oral_recitation',
        'subject': 'Mathematics',
        'score': 86,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'oral_recitation',
        'subject': 'Science',
        'score': 82,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'oral_recitation',
        'subject': 'English',
        'score': 79,
        'total': 100,
        'term': '1st'
      },
      {
        'student_id': studentId,
        'type': 'oral_recitation',
        'subject': 'Filipino',
        'score': 92,
        'total': 100,
        'term': '1st'
      },
    ];
  }

  // ─── TODOS ──────────────────────────────────────────────────────────────

  Stream<List<TodoModel>> watchTodos() {
    return _firestore
        .collection(AppConstants.todosCollection)
        .orderBy('created_at', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => TodoModel.fromFirestore(doc.data(), doc.id))
            .toList());
  }

  Future<List<TodoModel>> getTodos() async {
    final snapshot = await _firestore
        .collection(AppConstants.todosCollection)
        .orderBy('created_at', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => TodoModel.fromFirestore(doc.data(), doc.id))
        .toList();
  }

  Future<String> createTodo(TodoModel todo) async {
    final ref =
        _firestore.collection(AppConstants.todosCollection).doc(todo.id);

    print('[FirestoreDataSource] WRITING TODO');
    print(todo.toFirestore());

    await ref.set(todo.toFirestore());

    return todo.id;
  }

  Future<void> updateTodo(TodoModel todo) async {
    await _firestore
        .collection(AppConstants.todosCollection)
        .doc(todo.id)
        .update(todo.toFirestore());
  }

  Future<void> deleteTodo(String id) async {
    await _firestore.collection(AppConstants.todosCollection).doc(id).delete();
  }

  Future<void> updateTodoStatus(String id, String status) async {
    await _firestore
        .collection(AppConstants.todosCollection)
        .doc(id)
        .update({'status': status});
  }
}
