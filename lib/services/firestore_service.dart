import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/course_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Get all courses
  Stream<List<Course>> getCourses() {
    return _firestore.collection('courses').snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Course.fromMap(doc.id, doc.data());
      }).toList();
    });
  }
  
  // Add new course
  Future<void> addCourse(String title, String description, String instructor) async {
    await _firestore.collection('courses').add({
      'title': title,
      'description': description,
      'instructor': instructor,
      'enrolledStudents': [],
    });
  }
  
  // Enroll in course
  Future<void> enrollInCourse(String courseId, String userId) async {
    await _firestore.collection('courses').doc(courseId).update({
      'enrolledStudents': FieldValue.arrayUnion([userId])
    });
  }
  
  // Get user's enrolled courses
  Stream<List<Course>> getUserEnrolledCourses(String userId) {
    return _firestore
        .collection('courses')
        .where('enrolledStudents', arrayContains: userId)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return Course.fromMap(doc.id, doc.data());
      }).toList();
    });
  }
}