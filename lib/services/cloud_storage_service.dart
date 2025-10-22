import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CloudStorageService {
  static final CloudStorageService _instance = CloudStorageService._internal();
  factory CloudStorageService() => _instance;
  CloudStorageService._internal();

  // Store algorithm data (glucose, insulin, IOB, carbs)
  Future<void> storeAlgorithmData({
    required double glucose,
    required double insulin,
    required double iob,
    required double carbs,
    required DateTime timestamp,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      final ref = FirebaseDatabase.instance.ref('users/${user.uid}/algorithm_data');
      
      final data = {
        'glucose': glucose,
        'insulin': insulin,
        'iob': iob,
        'carbs': carbs,
        'timestamp': timestamp.millisecondsSinceEpoch,
        'date': timestamp.toIso8601String(),
      };

      await ref.push().set(data);
      print('✓ Algorithm data stored to Firebase');
    } catch (e) {
      print('Error storing algorithm data: $e');
    }
  }

  // Get last N records for CSV download
  Future<List<Map<String, dynamic>>> getLastNRecords(int count) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return [];

    try {
      final ref = FirebaseDatabase.instance.ref('users/${user.uid}/algorithm_data');
      final snapshot = await ref.limitToLast(count).get();
      
      if (!snapshot.exists) return [];

      final List<Map<String, dynamic>> records = [];
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      
      data.forEach((key, value) {
        final record = Map<String, dynamic>.from(value as Map);
        records.add(record);
      });

      // Sort by timestamp (newest first)
      records.sort((a, b) => (b['timestamp'] as num).toInt().compareTo((a['timestamp'] as num).toInt()));
      
      return records;
    } catch (e) {
      print('Error fetching records: $e');
      return [];
    }
  }

  // Generate CSV content from records
  String generateCSV(List<Map<String, dynamic>> records) {
    if (records.isEmpty) return '';

    final headers = ['Date', 'Time', 'Glucose (mg/dL)', 'Insulin (Units)', 'IOB (Units)', 'Carbs (g)'];
    final csvLines = <String>[];
    
    // Add headers
    csvLines.add(headers.join(','));
    
    // Add data rows
    for (final record in records) {
      final timestamp = DateTime.fromMillisecondsSinceEpoch((record['timestamp'] as num).toInt());
      final date = '${timestamp.day}/${timestamp.month}/${timestamp.year}';
      final time = '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
      
      final row = [
        date,
        time,
        (record['glucose'] as num).toDouble().toStringAsFixed(1),
        (record['insulin'] as num).toDouble().toStringAsFixed(3),
        (record['iob'] as num).toDouble().toStringAsFixed(3),
        (record['carbs'] as num).toDouble().toStringAsFixed(1),
      ];
      
      csvLines.add(row.join(','));
    }
    
    return csvLines.join('\n');
  }
}