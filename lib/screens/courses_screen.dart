import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firestore_service.dart';
import '../providers/user_provider.dart';
import '../services/auth_service.dart';
import 'add_course_screen.dart';

class CoursesScreen extends StatefulWidget {
  @override
  _CoursesScreenState createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  int _selectedIndex = 0;

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final firestoreService = Provider.of<FirestoreService>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Student Courses'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: () async {
              final authService = Provider.of<AuthService>(context, listen: false);
              await authService.logout();
              userProvider.clearUser();
              Navigator.pushReplacementNamed(context, '/');
            },
          ),
        ],
      ),
      body: _selectedIndex == 0 ? _buildAllCourses(firestoreService, userProvider) 
          : _buildEnrolledCourses(firestoreService, userProvider),
      floatingActionButton: _selectedIndex == 0 ? FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddCourseScreen()),
          );
        },
        child: Icon(Icons.add),
        backgroundColor: Colors.blue,
      ) : null,
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.school),
            label: 'All Courses',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bookmark),
            label: 'My Courses',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  Widget _buildAllCourses(FirestoreService firestoreService, UserProvider userProvider) {
    return StreamBuilder<List<dynamic>>(
      stream: firestoreService.getCourses(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final courses = snapshot.data ?? [];

        return ListView.builder(
          itemCount: courses.length,
          itemBuilder: (context, index) {
            final course = courses[index];
            final isEnrolled = course.enrolledStudents.contains(userProvider.user?.uid);

            return Card(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: Icon(Icons.school, color: Colors.blue),
                title: Text(course.title, style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.description),
                    SizedBox(height: 4),
                    Text('Instructor: ${course.instructor}', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
                trailing: isEnrolled
                    ? Text('Enrolled', style: TextStyle(color: Colors.green))
                    : ElevatedButton(
                        onPressed: () {
                          firestoreService.enrollInCourse(course.id, userProvider.user!.uid);
                        },
                        child: Text('Enroll'),
                      ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildEnrolledCourses(FirestoreService firestoreService, UserProvider userProvider) {
    return StreamBuilder<List<dynamic>>(
      stream: firestoreService.getUserEnrolledCourses(userProvider.user!.uid),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(child: CircularProgressIndicator());
        }

        if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        }

        final courses = snapshot.data ?? [];

        if (courses.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.school, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('No enrolled courses yet', style: TextStyle(fontSize: 18, color: Colors.grey)),
                Text('Enroll in courses from the All Courses tab'),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: courses.length,
          itemBuilder: (context, index) {
            final course = courses[index];
            return Card(
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: Icon(Icons.bookmark, color: Colors.green),
                title: Text(course.title, style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(course.description),
                    SizedBox(height: 4),
                    Text('Instructor: ${course.instructor}', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  ],
                ),
                trailing: Icon(Icons.check_circle, color: Colors.green),
              ),
            );
          },
        );
      },
    );
  }
}