import 'package:flutter/material.dart';
import '../models/glucose_reading.dart';
import '../models/insulin_dose.dart';
import '../models/carb_entry.dart';

class DataService extends ChangeNotifier {
  
  List<GlucoseReading> _glucoseReadings = [];
  List<InsulinDose> _insulinDoses = [];
  List<CarbEntry> _carbEntries = [];
  
  // Start with empty data - values will be populated when algorithm runs
  
  bool _isGlucoseSensorConnected = false;
  bool _isInsulinPumpConnected = false;
  
  List<GlucoseReading> get glucoseReadings => _glucoseReadings;
  List<InsulinDose> get insulinDoses => _insulinDoses;
  List<CarbEntry> get carbEntries => _carbEntries;
  
  bool get isGlucoseSensorConnected => _isGlucoseSensorConnected;
  bool get isInsulinPumpConnected => _isInsulinPumpConnected;
  bool get areDevicesConnected => _isGlucoseSensorConnected && _isInsulinPumpConnected;

  // Get latest glucose reading
  GlucoseReading? get latestGlucoseReading => 
      _glucoseReadings.isNotEmpty ? _glucoseReadings.last : null;

  // Get glucose readings for past hour
  List<GlucoseReading> get pastHourGlucose {
    final now = DateTime.now();
    final oneHourAgo = now.subtract(const Duration(hours: 1));
    return _glucoseReadings.where((reading) => 
        reading.timestamp.isAfter(oneHourAgo)).toList();
  }

  // Get glucose readings for past 24 hours
  List<GlucoseReading> get past24HourGlucose {
    final now = DateTime.now();
    final oneDayAgo = now.subtract(const Duration(hours: 24));
    return _glucoseReadings.where((reading) => 
        reading.timestamp.isAfter(oneDayAgo)).toList();
  }

  // Get total insulin delivered in past 24 hours
  double get totalInsulinPast24Hours {
    final now = DateTime.now();
    final oneDayAgo = now.subtract(const Duration(hours: 24));
    return _insulinDoses
        .where((dose) => dose.timestamp.isAfter(oneDayAgo))
        .fold(0.0, (sum, dose) => sum + dose.amount);
  }

  // Calculate IOB (Insulin on Board) - past intervals only
  double get insulinOnBoard {
    final now = DateTime.now();
    double iob = 0.0;
    
    for (final dose in _insulinDoses) {
      final minutesAgo = now.difference(dose.timestamp).inMinutes;
      final intervalsAgo = (minutesAgo / 30).ceil(); // Past intervals only
      
      if (intervalsAgo >= 1 && intervalsAgo <= 4) {
        // x-1, x-2, x-3, x-4 = 100% activation
        iob += dose.amount * 1.0;
      } else if (intervalsAgo == 5 || intervalsAgo == 6) {
        // x-5, x-6 = 75% activation
        iob += dose.amount * 0.75;
      } else if (intervalsAgo == 7) {
        // x-7 = 50% activation
        iob += dose.amount * 0.50;
      }
      // x-8+ = 0% activation
    }
    
    return iob;
  }

  // Count hypoglycemia episodes in past 24 hours
  int get hypoglycemiaCount {
    return past24HourGlucose.where((reading) => reading.value < 70).length;
  }

  // Count hyperglycemia episodes in past 24 hours
  int get hyperglycemiaCount {
    return past24HourGlucose.where((reading) => reading.value > 180).length;
  }

  void toggleGlucoseSensorConnection() {
    _isGlucoseSensorConnected = !_isGlucoseSensorConnected;
    notifyListeners();
  }

  void toggleInsulinPumpConnection() {
    _isInsulinPumpConnected = !_isInsulinPumpConnected;
    notifyListeners();
  }

  Future<void> addCarbEntry(double carbAmount) async {
    final entry = CarbEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: carbAmount,
      timestamp: DateTime.now(),
    );
    _carbEntries.add(entry);
    notifyListeners();
  }

  // Simulate adding glucose reading (in real app, this would come from sensor)
  void addGlucoseReading(double value) {
    final reading = GlucoseReading(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      value: value,
      timestamp: DateTime.now(),
    );
    _glucoseReadings.add(reading);
    notifyListeners();
  }

  // Simulate adding insulin dose (in real app, this would come from pump)
  void addInsulinDose(double amount) {
    final dose = InsulinDose(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      timestamp: DateTime.now(),
    );
    _insulinDoses.add(dose);
    notifyListeners();
  }
  
  // Reset to initial state (for algorithm reset)
  void resetToInitialState() {
    _glucoseReadings.clear();
    _insulinDoses.clear();
    // Keep carb entries as they are user input
    notifyListeners();
  }
}