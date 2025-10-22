import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ClinicalParametersService extends ChangeNotifier {
  // Default clinical parameters for the user
  double _icr = 15.0; // Insulin-to-Carb Ratio (1:15)
  double _isf = 50.0; // Insulin Sensitivity Factor
  double _targetGlucose = 120.0; // Target glucose mg/dL
  bool _isFirstTimeSetup = true;
  
  // Getters
  double get icr => _icr;
  double get isf => _isf;
  double get targetGlucose => _targetGlucose;
  bool get isFirstTimeSetup => _isFirstTimeSetup;
  
  // Load parameters from Firebase Realtime Database
  Future<void> loadParameters() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    try {
      final ref = FirebaseDatabase.instance.ref('users/${user.uid}/clinical_parameters');
      final snapshot = await ref.get().timeout(const Duration(seconds: 10));
      
      if (snapshot.exists) {
        final data = Map<String, dynamic>.from(snapshot.value as Map);
        _icr = (data['icr'] ?? 15.0).toDouble();
        _isf = (data['isf'] ?? 50.0).toDouble();
        _targetGlucose = (data['targetGlucose'] ?? 120.0).toDouble();
        _isFirstTimeSetup = false;
        print('✓ Clinical parameters loaded from Firebase');
      } else {
        _isFirstTimeSetup = true;
        print('No clinical parameters found - first time setup');
      }
    } catch (e) {
      print('Error loading clinical parameters: $e');
      _isFirstTimeSetup = true;
    }
    
    notifyListeners();
  }
  
  // Save parameters to Firebase Realtime Database
  Future<void> _saveToFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    
    try {
      final ref = FirebaseDatabase.instance.ref('users/${user.uid}/clinical_parameters');
      await ref.set({
        'icr': _icr,
        'isf': _isf,
        'targetGlucose': _targetGlucose,
        'updatedAt': ServerValue.timestamp,
      });
      
      print('✓ Clinical parameters saved to Firebase');
    } catch (e) {
      print('Error saving to Firebase: $e');
      throw e;
    }
  }
  
  // Update ICR
  Future<void> updateICR(double newICR) async {
    _icr = newICR;
    await _saveToFirebase();
    notifyListeners();
  }
  
  // Update ISF
  Future<void> updateISF(double newISF) async {
    _isf = newISF;
    await _saveToFirebase();
    notifyListeners();
  }
  
  // Update Target Glucose
  Future<void> updateTargetGlucose(double newTarget) async {
    _targetGlucose = newTarget;
    await _saveToFirebase();
    notifyListeners();
  }
  
  // Update all parameters at once
  Future<void> updateAllParameters({
    required double icr,
    required double isf,
    required double targetGlucose,
  }) async {
    _icr = icr;
    _isf = isf;
    _targetGlucose = targetGlucose;
    _isFirstTimeSetup = false;
    
    await _saveToFirebase();
    notifyListeners();
  }
}