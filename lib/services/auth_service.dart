import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Register new user
  Future<UserModel?> register(String name, String email, String password) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      User? user = result.user;
      
      if (user != null) {
        // Store user in Firestore
        UserModel userModel = UserModel(
          uid: user.uid,
          name: name,
          email: email,
        );
        
        await _firestore.collection('users').doc(user.uid).set(userModel.toMap());
        
        return userModel;
      }
      return null;
    } catch (e) {
      print('Registration error: $e');
      return null;
    }
  }
  
  // Login user
  Future<UserModel?> login(String email, String password) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
      
      User? user = result.user;
      
      if (user != null) {
        DocumentSnapshot doc = await _firestore.collection('users').doc(user.uid).get();
        
        if (doc.exists) {
          return UserModel.fromMap(doc.data() as Map<String, dynamic>);
        }
      }
      return null;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }
  
  // Logout user
  Future<void> logout() async {
    await _auth.signOut();
  }
  
  // Get current user
  User? getCurrentUser() {
    return _auth.currentUser;
  }
}