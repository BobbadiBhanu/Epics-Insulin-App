import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../services/data_service.dart';
import '../services/cloud_storage_service.dart';

class InsulinPage extends StatelessWidget {
  const InsulinPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Insulin Management'),
        backgroundColor: const Color(0xFF64B5F6),
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.go('/home'),
        ),
      ),
      body: Consumer<DataService>(
        builder: (context, dataService, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInsulinSummaryCard(dataService),
                const SizedBox(height: 20),
                _buildTimeRangeSection(context, dataService),
                const SizedBox(height: 20),
                _buildInsulinChart(dataService),
                const SizedBox(height: 20),
                _buildIOBSection(dataService),
                const SizedBox(height: 20),
                _buildDownloadSection(context, dataService),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildInsulinSummaryCard(DataService dataService) {
    final totalInsulin = dataService.totalInsulinPast24Hours;
    final lastDose = dataService.insulinDoses.isNotEmpty ? dataService.insulinDoses.last : null;
    
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF64B5F6),
            Color(0xFF42A5F5),
          ],
        ),
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1E88E5).withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          const FaIcon(
            FontAwesomeIcons.syringe,
            size: 40,
            color: Colors.white,
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  Text(
                    '${totalInsulin.toStringAsFixed(1)}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'Units (24h)',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Container(
                width: 1,
                height: 50,
                color: Colors.white30,
              ),
              Column(
                children: [
                  Text(
                    lastDose != null ? '${lastDose.amount.toStringAsFixed(1)}' : '0.0',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    lastDose != null ? DateFormat('HH:mm').format(lastDose.timestamp) : 'No data',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeRangeSection(BuildContext context, DataService dataService) {
    final pastHourDoses = dataService.insulinDoses.where((dose) {
      final oneHourAgo = DateTime.now().subtract(const Duration(hours: 1));
      return dose.timestamp.isAfter(oneHourAgo);
    }).toList();

    final past24HourDoses = dataService.insulinDoses.where((dose) {
      final oneDayAgo = DateTime.now().subtract(const Duration(hours: 24));
      return dose.timestamp.isAfter(oneDayAgo);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Insulin Delivery Analysis',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: _buildTimeRangeCard(
                'Past Hour',
                pastHourDoses.length.toString(),
                'doses - Tap for graph',
                pastHourDoses.fold(0.0, (sum, dose) => sum + dose.amount).toStringAsFixed(1),
                const Color(0xFF81C784),
                FontAwesomeIcons.clock,
                onTap: () => _showInsulinGraph(context, 'Past Hour', pastHourDoses),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: _buildTimeRangeCard(
                'Past 24 Hours',
                past24HourDoses.length.toString(),
                'doses - Tap for graph',
                past24HourDoses.fold(0.0, (sum, dose) => sum + dose.amount).toStringAsFixed(1),
                const Color(0xFF4FC3F7),
                FontAwesomeIcons.calendar,
                onTap: () => _showInsulinGraph(context, 'Past 24 Hours', past24HourDoses),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildTimeRangeCard(String title, String count, String subtitle, String totalUnits, Color color, IconData icon, {VoidCallback? onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          FaIcon(
            icon,
            color: color,
            size: 30,
          ),
          const SizedBox(height: 10),
          Text(
            count,
            style: TextStyle(
              color: color,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(
              color: color.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            title,
            style: TextStyle(
              color: color,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 5),
          Text(
            '$totalUnits U total',
            style: TextStyle(
              color: color.withOpacity(0.8),
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildInsulinChart(DataService dataService) {
    final doses = dataService.insulinDoses.where((dose) {
      final oneDayAgo = DateTime.now().subtract(const Duration(hours: 24));
      return dose.timestamp.isAfter(oneDayAgo);
    }).toList();
    
    if (doses.isEmpty) {
      return Container(
        height: 200,
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(15),
        ),
        child: const Center(
          child: Text(
            'No insulin data available',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
            ),
          ),
        ),
      );
    }

    return Container(
      height: 300,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Insulin Delivery (24h)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: BarChart(
              BarChartData(
                gridData: const FlGridData(show: true),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 40,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toStringAsFixed(1),
                          style: const TextStyle(fontSize: 12),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      getTitlesWidget: (value, meta) {
                        if (value.toInt() < doses.length) {
                          final dose = doses[value.toInt()];
                          return Text(
                            DateFormat('HH:mm').format(dose.timestamp),
                            style: const TextStyle(fontSize: 10),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                borderData: FlBorderData(show: true),
                barGroups: doses.asMap().entries.map((entry) {
                  return BarChartGroupData(
                    x: entry.key,
                    barRods: [
                      BarChartRodData(
                        toY: entry.value.amount,
                        color: const Color(0xFF64B5F6),
                        width: 20,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIOBSection(DataService dataService) {
    final iob = dataService.insulinOnBoard;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.purple[400]!,
            Colors.purple[600]!,
          ],
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FaIcon(
                FontAwesomeIcons.clock,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: 10),
              const Text(
                'Insulin on Board (IOB)',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${iob.toStringAsFixed(2)} Units',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Active insulin from past 3 hours',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    const FaIcon(
                      FontAwesomeIcons.exclamationTriangle,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(height: 5),
                    Text(
                      iob > 5 ? 'High' : iob > 2 ? 'Normal' : 'Low',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDownloadSection(BuildContext context, DataService dataService) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const FaIcon(
                FontAwesomeIcons.download,
                color: Color(0xFF2E7D32),
              ),
              const SizedBox(width: 10),
              const Text(
                'Export Insulin Data',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'Download your insulin delivery history for analysis or sharing with healthcare providers.',
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _downloadInsulinData(context, dataService),
              icon: const FaIcon(FontAwesomeIcons.fileCsv, size: 16),
              label: const Text('Download CSV'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showInsulinGraph(BuildContext context, String title, List<dynamic> doses) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SizedBox(
          width: 300,
          height: 200,
          child: doses.isEmpty
              ? const Center(child: Text('No data available'))
              : BarChart(
                  BarChartData(
                    gridData: const FlGridData(show: true),
                    titlesData: const FlTitlesData(
                      leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 40)),
                      bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: true),
                    barGroups: doses.asMap().entries.map((entry) {
                      return BarChartGroupData(
                        x: entry.key,
                        barRods: [
                          BarChartRodData(
                            toY: entry.value.amount,
                            color: const Color(0xFF64B5F6),
                            width: 20,
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadInsulinData(BuildContext context, DataService dataService) async {
    try {
      final cloudStorage = CloudStorageService();
      final records = await cloudStorage.getLastNRecords(10);
      print('CSV Download: Found ${records.length} records');
      
      if (records.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No data available for download'),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
      
      final csvContent = cloudStorage.generateCSV(records);
      
      // For demo - show success message with record count
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('CSV generated with ${records.length} records!\n(Download functionality simulated)'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
        ),
      );
      
      print('CSV Content:\n$csvContent');
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error generating CSV: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}