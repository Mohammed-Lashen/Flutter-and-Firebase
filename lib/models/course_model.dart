class Course {
  final String id;
  final String title;
  final String description;
  final String instructor;
  final List<String> enrolledStudents;
  
  Course({
    required this.id,
    required this.title,
    required this.description,
    required this.instructor,
    required this.enrolledStudents,
  });
  
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'instructor': instructor,
      'enrolledStudents': enrolledStudents,
    };
  }
  
  factory Course.fromMap(String id, Map<String, dynamic> map) {
    return Course(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      instructor: map['instructor'] ?? '',
      enrolledStudents: List<String>.from(map['enrolledStudents'] ?? []),
    );
  }
}