import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'clinical_parameters_service.dart';
import 'ml_service.dart';
import 'data_service.dart';
import 'cloud_storage_service.dart';

class AlgorithmService extends ChangeNotifier {
  Timer? _algorithmTimer;
  bool _isRunning = false;
  
  // Algorithm state
  double _lastGlucose = 150.0;
  double _currentGlucose = 150.0;
  double _pendingCarbs = 0.0;
  int _postBolusCounter = 0;
  DateTime? _algorithmStartTime;
  int _intervalCount = 0; // Track intervals for internal 30-min logic
  
  // IOB history - stores (interval_number, dose) for past 8 intervals (4 hours)
  final List<MapEntry<int, double>> _iobHistory = [];
  
  // Services
  final MLService _mlService = MLService();
  final CloudStorageService _cloudStorage = CloudStorageService();
  
  // Getters
  bool get isRunning => _isRunning;
  double get currentGlucose => _currentGlucose;
  double get lastPrediction => _lastPrediction;
  double _lastPrediction = 0.0;
  
  // Check if algorithm has been running for more than 24 hours
  bool get shouldResetData {
    if (_algorithmStartTime == null) return false;
    return DateTime.now().difference(_algorithmStartTime!).inHours >= 24;
  }
  
  // IOB calculation: x-1,x-2,x-3,x-4 = 100%, x-5,x-6 = 75%, x-7 = 50%, x-8 = 0%
  double calculateIOB() {
    double iob = 0.0;
    
    // Clean old history (older than 8 past intervals)
    _iobHistory.removeWhere((entry) => 
        _intervalCount - entry.key > 8);
    
    for (final entry in _iobHistory) {
      final intervalsAgo = _intervalCount - entry.key;
      final dose = entry.value;
      
      if (intervalsAgo >= 1 && intervalsAgo <= 4) {
        // x-1, x-2, x-3, x-4 = 100% activation
        iob += dose * 1.0;
      } else if (intervalsAgo == 5 || intervalsAgo == 6) {
        // x-5, x-6 = 75% activation
        iob += dose * 0.75;
      } else if (intervalsAgo == 7) {
        // x-7 = 50% activation
        iob += dose * 0.50;
      }
      // x-8+ = 0% activation (filtered out above)
    }
    
    return iob;
  }
  
  // Generate realistic random glucose
  double _generateRandomGlucose() {
    final random = math.Random();
    
    // Generate glucose with realistic patterns
    double baseGlucose = 120 + (random.nextDouble() - 0.5) * 60; // 90-150 base
    
    // Add some trend based on previous glucose
    final trend = (_currentGlucose - 120) * 0.1;
    baseGlucose += trend;
    
    // Add random variation
    baseGlucose += (random.nextDouble() - 0.5) * 20;
    
    // Clamp to realistic range
    return math.max(70, math.min(250, baseGlucose));
  }
  
  // Calculate bolus dose
  double _calculateBolus(double glucose, double carbs, ClinicalParametersService clinicalParams) {
    final targetGlucose = clinicalParams.targetGlucose;
    final isf = clinicalParams.isf;
    final icr = clinicalParams.icr;
    
    // Correction dose (only if glucose > target)
    double correctionDose = 0.0;
    if (glucose > targetGlucose) {
      correctionDose = (glucose - targetGlucose) / isf;
    }
    
    // Meal dose
    double mealDose = carbs / icr;
    
    return correctionDose + mealDose;
  }
  
  // Main algorithm prediction
  Future<void> _runAlgorithmInterval(ClinicalParametersService clinicalParams, DataService dataService) async {
    if (!_isRunning) return; // Safety check
    
    try {
      
      // Increment interval counter (each represents 30 minutes clinically)
      _intervalCount++;
    
      // Update glucose
      _lastGlucose = _currentGlucose;
      _currentGlucose = _generateRandomGlucose();
    
    final now = DateTime.now();
    final iob = calculateIOB();
    
    double finalDose = 0.0;
    String insulinType = "";
    
    // Store current carbs value before any processing
    final currentCarbs = _pendingCarbs;
    
    // Check if we have pending carbs
    if (_pendingCarbs > 0) {
      // BOLUS CALCULATION
      insulinType = "Bolus";
      
      final bolusDose = _calculateBolus(_currentGlucose, _pendingCarbs, clinicalParams);
      finalDose = math.max(0, bolusDose - iob);
      
      // Safety limits
      finalDose = math.min(finalDose, 15.0); // Max 15 units bolus
      
      // Reset carbs after use
      _pendingCarbs = 0.0;
      _postBolusCounter = 2; // Set counter for next two intervals
      
    } else {
      // BASAL CALCULATION
      final basalFromModel = _mlService.predictBasalInsulin(
        currentGlucose: _currentGlucose,
        lastGlucose: _lastGlucose,
        currentTime: now,
      );
      
      if (_postBolusCounter == 2) {
        insulinType = "Basal (Post-Bolus 50% reduction)";
        finalDose = math.max(0, basalFromModel - 0.5 * iob);
        _postBolusCounter--;
      } else if (_postBolusCounter == 1) {
        insulinType = "Basal (Post-Bolus 25% reduction)";
        finalDose = math.max(0, basalFromModel - 0.25 * iob);
        _postBolusCounter--;
      } else {
        insulinType = "Basal";
        // Only give basal if glucose > target, otherwise 0
        if (_currentGlucose <= clinicalParams.targetGlucose && _pendingCarbs == 0) {
          finalDose = 0.0;
          insulinType = "Basal (No insulin - glucose at target)";
        } else {
          finalDose = basalFromModel;
        }
      }
    }
    
    // Final safety check
    if (_currentGlucose <= 80) {
      finalDose = 0.0;
      insulinType += " (Safety: Low glucose)";
    }
    
    // Store in IOB history using interval number
    _iobHistory.add(MapEntry(_intervalCount, finalDose));
    
    // Update data service
    dataService.addGlucoseReading(_currentGlucose);
    if (finalDose > 0) {
      dataService.addInsulinDose(finalDose);
    }
    
    // Store to cloud (always store, even if insulin is 0)
    await _cloudStorage.storeAlgorithmData(
      glucose: _currentGlucose,
      insulin: finalDose,
      iob: iob,
      carbs: currentCarbs,
      timestamp: now,
    );
    
    _lastPrediction = finalDose;
    
      print('Algorithm Interval: Glucose=${_currentGlucose.toInt()}, IOB=${iob.toStringAsFixed(3)}, Dose=${finalDose.toStringAsFixed(4)} ($insulinType)');
      
      notifyListeners();
    } catch (e) {
      print('Algorithm error: $e');
      // Don't stop the algorithm on error, just continue
    }
  }
  
  // Start the algorithm
  Future<void> startAlgorithm(BuildContext context) async {
    if (_isRunning) return;

    await _mlService.initialize();
    
    // Store context references to avoid widget disposal issues
    final clinicalParams = Provider.of<ClinicalParametersService>(context, listen: false);
    final dataService = Provider.of<DataService>(context, listen: false);
    
    // Reset data if algorithm has been running for more than 24 hours
    if (shouldResetData) {
      _resetAlgorithmData(dataService);
    }
    
    // Initialize algorithm start time
    _algorithmStartTime = DateTime.now();
    _isRunning = true;
    notifyListeners();

    print('✓ Algorithm starting - first interval in 3 seconds...');
    
    // Wait 3 seconds then start
    await Future.delayed(const Duration(seconds: 3));
    
    // Run first interval
    await _runAlgorithmInterval(clinicalParams, dataService);

    // Then run every 1 minute for demo (represents 30-minute intervals)
    _algorithmTimer = Timer.periodic(const Duration(minutes: 1), (timer) async {
      if (_isRunning) {
        try {
          await _runAlgorithmInterval(clinicalParams, dataService);
        } catch (e) {
          print('Timer interval error: $e');
          // Continue running even if there's an error
        }
      } else {
        timer.cancel();
      }
    });

    print('✓ Algorithm started - running every 1 minute (demo mode)');
  }
  
  // Reset algorithm data
  void _resetAlgorithmData(DataService dataService) {
    
    // Clear IOB history
    _iobHistory.clear();
    
    // Reset counters
    _intervalCount = 0;
    _postBolusCounter = 0;
    _pendingCarbs = 0.0;
    _lastPrediction = 0.0;
    
    // Clear data service (reset to initial state)
    dataService.resetToInitialState();
    
    print('✓ Algorithm data reset after 24 hours');
  }
  
  // Stop the algorithm
  void stopAlgorithm() {
    _algorithmTimer?.cancel();
    _algorithmTimer = null;
    _isRunning = false;
    notifyListeners();
    print('✓ Algorithm stopped');
  }
  
  // Add carbs for next interval
  void addCarbs(double carbs) {
    _pendingCarbs += carbs; // Add to existing carbs instead of replacing
    print('✓ Carbs added: ${carbs}g - total pending: ${_pendingCarbs}g');
    notifyListeners();
  }
  
  @override
  void dispose() {
    stopAlgorithm();
    super.dispose();
  }
}