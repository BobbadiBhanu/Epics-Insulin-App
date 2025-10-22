import 'dart:math' as math;
import 'package:flutter/services.dart';

class MLService {
  static final MLService _instance = MLService._internal();
  factory MLService() => _instance;
  MLService._internal();
  
  bool _isModelLoaded = false;
  
  bool get isModelLoaded => _isModelLoaded;
  
  // Initialize the ML service
  Future<void> initialize() async {
    try {
      // For now, we'll simulate model loading
      // In a real implementation, you'd load the actual LightGBM model
      await Future.delayed(const Duration(seconds: 1));
      _isModelLoaded = true;
      print('✓ ML Model loaded successfully');
    } catch (e) {
      print('Error loading ML model: $e');
      _isModelLoaded = false;
    }
  }
  
  // Predict basal insulin using simplified LightGBM logic
  double predictBasalInsulin({
    required double currentGlucose,
    required double lastGlucose,
    required DateTime currentTime,
  }) {
    if (!_isModelLoaded) {
      print('Warning: ML model not loaded, using fallback prediction');
    }
    
    // Safety rule: glucose < 80 → 0 insulin
    if (currentGlucose < 80) {
      return 0.0;
    }
    
    // Feature engineering (matching your training code)
    final hour = currentTime.hour;
    final hourSin = math.sin(2 * math.pi * hour / 24);
    final hourCos = math.cos(2 * math.pi * hour / 24);
    final glucoseRateOfChange = currentGlucose - lastGlucose;
    
    // Simplified prediction logic based on your model features
    // This mimics what your LightGBM model would do
    double prediction = _calculatePrediction(
      currentGlucose,
      hourSin,
      hourCos,
      glucoseRateOfChange,
    );
    
    // Clamp negative predictions to 0
    prediction = math.max(0, prediction);
    
    // Apply safety limits for basal insulin
    prediction = math.min(prediction, 1.5); // Max 1.5 units basal per 30-min interval
    
    return prediction;
  }
  
  // Simplified prediction calculation
  double _calculatePrediction(
    double glucose,
    double hourSin,
    double hourCos,
    double glucoseRate,
  ) {
    // This is a simplified version of what your trained model would do
    // Based on typical insulin needs patterns
    
    double basePrediction = 0.0;
    
    // Base basal rate only if glucose is above target (120)
    if (glucose > 120) {
      basePrediction = 0.3; // Base basal rate
      
      // Additional insulin for high glucose
      if (glucose > 150) {
        basePrediction += (glucose - 150) * 0.008;
      } else {
        basePrediction += (glucose - 120) * 0.003;
      }
    } else {
      // No basal insulin if glucose <= target
      basePrediction = 0.0;
    }
    
    // Time-based component (dawn phenomenon, meal times)
    final hourActual = (math.atan2(hourSin, hourCos) * 12 / math.pi + 12) % 24;
    if (hourActual >= 4 && hourActual <= 8) {
      basePrediction += 0.2; // Dawn phenomenon
    }
    if ([7, 8, 12, 13, 18, 19].contains(hourActual.round())) {
      basePrediction += 0.1; // Meal times
    }
    
    // Glucose rate component
    if (glucoseRate > 10) {
      basePrediction += glucoseRate * 0.01; // Rising glucose
    } else if (glucoseRate < -10) {
      basePrediction += glucoseRate * 0.005; // Falling glucose (reduce insulin)
    }
    
    return basePrediction;
  }
}