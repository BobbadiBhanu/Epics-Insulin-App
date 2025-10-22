import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? _user;

  User? get user => _user;
  String? get userEmail => _user?.email;
  bool get isAuthenticated => _user != null;

  AuthService() {
    _auth.authStateChanges().listen((User? user) {
      _user = user;
      notifyListeners();
    });
  }

  Future<bool> signInWithEmailAndPassword(String email, String password) async {
    try {
      print('Attempting login with email: $email');
      UserCredential result = await _auth.signInWithEmailAndPassword(email: email, password: password);
      print('Login successful: ${result.user?.email}');
      return true;
    } catch (e) {
      print('Login error details: $e');
      print('Error code: ${e.toString()}');
      return false;
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }
}