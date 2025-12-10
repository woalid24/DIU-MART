import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import 'database_service.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final DatabaseService _dbService = DatabaseService();

  User? _firebaseUser;
  UserModel? _userModel;

  User? get firebaseUser => _firebaseUser;
  UserModel? get userModel => _userModel;
  bool get isAuthenticated => _firebaseUser != null;

  AuthService() {
    _auth.authStateChanges().listen((User? user) {
      _firebaseUser = user;
      if (user != null) {
        // Fetch user data from Firestore
        _fetchUserData(user.uid);
      } else {
        _userModel = null;
      }
      notifyListeners();
    });
  }

  Future<void> _fetchUserData(String uid) async {
    _userModel = await _dbService.getUser(uid);
    notifyListeners();
  }

  // Sign Up
  Future<String?> signUp({
    required String email,
    required String password,
    required String name,
    required String studentId,
    String? photoUrl,
  }) async {
    try {
      if (!email.endsWith('@diu.edu.bd')) {
        // Warning logic could be here, but for now we proceed as per prompt
        // In a real app, we might return a specific warning code or string
      }

      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = result.user;
      if (user != null) {
        UserModel newUser = UserModel(
          id: user.uid,
          email: email,
          name: name,
          studentId: studentId,
          photoUrl: photoUrl,
          isAdmin: false, 
        );
        await _dbService.createUser(newUser);
        _userModel = newUser; // Optimistic update
        return null; // Success
      }
      return 'User creation failed';
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // Login
  Future<String?> signIn(String email, String password) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email, password: password);
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message;
    } catch (e) {
      return e.toString();
    }
  }

  // Sign Out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
