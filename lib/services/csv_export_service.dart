import 'dart:io';
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter/foundation.dart';
import '../models/glucose_reading.dart';
import '../models/insulin_dose.dart';
import '../models/carb_entry.dart';

class CsvExportService {
  static Future<String> exportHealthData({
    required List<GlucoseReading> glucoseReadings,
    required List<InsulinDose> insulinDoses,
    required List<CarbEntry> carbEntries,
  }) async {
    try {
      // Get appropriate directory based on platform
      Directory targetDir;
      
      if (Platform.isAndroid) {
        // For Android, use app's external storage directory
        final externalDir = await getExternalStorageDirectory();
        if (externalDir != null) {
          targetDir = externalDir;
        } else {
          // Fallback to app documents directory
          targetDir = await getApplicationDocumentsDirectory();
        }
      } else if (Platform.isWindows) {
        final userProfile = Platform.environment['USERPROFILE'];
        if (userProfile != null) {
          targetDir = Directory('$userProfile\\Downloads');
        } else {
          targetDir = await getApplicationDocumentsDirectory();
        }
      } else {
        // For iOS and other platforms
        targetDir = await getApplicationDocumentsDirectory();
      }

      if (!targetDir.existsSync()) {
        targetDir.createSync(recursive: true);
      }

      // Create filename with timestamp
      final timestamp = DateFormat('yyyy-MM-dd_HH-mm-ss').format(DateTime.now());
      final fileName = 'insulin_data_$timestamp.csv';
      final separator = Platform.isWindows ? '\\' : '/';
      final filePath = '${targetDir.path}$separator$fileName';

      // Prepare CSV data
      List<List<dynamic>> csvData = [];
      
      // Add headers
      csvData.add([
        'Type',
        'Timestamp',
        'Date',
        'Time',
        'Glucose (mg/dL)',
        'Insulin (Units)',
        'Carbs (g)',
        'Notes'
      ]);

      // Add glucose readings
      for (final reading in glucoseReadings) {
        csvData.add([
          'Glucose',
          reading.timestamp.toIso8601String(),
          DateFormat('yyyy-MM-dd').format(reading.timestamp),
          DateFormat('HH:mm:ss').format(reading.timestamp),
          reading.value.toStringAsFixed(1),
          '',
          '',
          'Glucose reading'
        ]);
      }

      // Add insulin doses
      for (final dose in insulinDoses) {
        csvData.add([
          'Insulin',
          dose.timestamp.toIso8601String(),
          DateFormat('yyyy-MM-dd').format(dose.timestamp),
          DateFormat('HH:mm:ss').format(dose.timestamp),
          '',
          dose.amount.toStringAsFixed(2),
          '',
          'Insulin dose'
        ]);
      }

      // Add carb entries
      for (final carb in carbEntries) {
        csvData.add([
          'Carbs',
          carb.timestamp.toIso8601String(),
          DateFormat('yyyy-MM-dd').format(carb.timestamp),
          DateFormat('HH:mm:ss').format(carb.timestamp),
          '',
          '',
          carb.amount.toStringAsFixed(1),
          'Carb entry'
        ]);
      }

      // Convert to CSV string
      String csvString = const ListToCsvConverter().convert(csvData);
      
      // Debug print
      if (kDebugMode) {
        print('=== CSV Export Debug ===');
        print('Target directory: ${targetDir.path}');
        print('File name: $fileName');
        print('Full path: $filePath');
        print('CSV rows: ${csvData.length}');
        print('CSV Content:');
        print(csvString);
        print('========================');
      }

      // Write to file
      final file = File(filePath);
      await file.writeAsString(csvString);
      
      // Verify file was created
      if (await file.exists()) {
        final fileSize = await file.length();
        if (kDebugMode) {
          print('File created successfully: $filePath');
          print('File size: $fileSize bytes');
        }
        return filePath;
      } else {
        throw Exception('File was not created');
      }
    } catch (e) {
      throw Exception('Failed to export CSV: $e');
    }
  }
}