import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:intl/intl.dart';
import '../services/auth_service.dart';
import '../services/data_service.dart';
import '../services/algorithm_service.dart';
import '../services/clinical_parameters_service.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Insulin Manager',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF4FC3F7),
        foregroundColor: Colors.white,
        actions: [
          Consumer<AlgorithmService>(
            builder: (context, algorithmService, child) {
              return algorithmService.isRunning
                  ? Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.green,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.play_circle, size: 16, color: Colors.white),
                          SizedBox(width: 4),
                          Text('Running', style: TextStyle(fontSize: 12, color: Colors.white)),
                        ],
                      ),
                    )
                  : const SizedBox.shrink();
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final authService = Provider.of<AuthService>(context, listen: false);
              await authService.signOut();
              context.go('/');
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatisticsSection(context),
            const SizedBox(height: 20),
            _buildAlgorithmControlSection(context),
            const SizedBox(height: 20),
            _buildDeviceConnectionSection(context),
            const SizedBox(height: 20),
            _buildLiveStatisticsSection(context),
            const SizedBox(height: 20),
            _buildTrendsSection(context),
          ],
        ),
      ),
    );
  }

  Widget _buildStatisticsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Health Statistics',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Color(0xFF212121),
          ),
        ),
        const SizedBox(height: 15),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          childAspectRatio: 1.2,
          children: [
            _buildStatCard(
              'Glucose',
              FontAwesomeIcons.droplet,
              const Color(0xFFFF8A65),
              () => context.go('/glucose'),
            ),
            _buildStatCard(
              'Insulin',
              FontAwesomeIcons.syringe,
              const Color(0xFF64B5F6),
              () => context.go('/insulin'),
            ),
            _buildStatCard(
              'Carbs',
              FontAwesomeIcons.breadSlice,
              const Color(0xFFFFB74D),
              () => context.go('/carbs'),
            ),
            _buildStatCard(
              'Profile',
              FontAwesomeIcons.user,
              const Color(0xFFBA68C8),
              () => context.go('/profile'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color,
              color.withOpacity(0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FaIcon(
              icon,
              size: 40,
              color: Colors.white,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceConnectionSection(BuildContext context) {
    return Consumer<DataService>(
      builder: (context, dataService, child) {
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
                    FontAwesomeIcons.wifi,
                    color: Color(0xFF4FC3F7),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Device Connection',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF212121),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _buildConnectionStatus(
                      'Glucose Sensor',
                      dataService.isGlucoseSensorConnected,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildConnectionStatus(
                      'Insulin Pump',
                      dataService.isInsulinPumpConnected,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () => context.go('/devices'),
                  icon: const Icon(Icons.settings),
                  label: const Text('Manage Connections'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4FC3F7),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildConnectionStatus(String deviceName, bool isConnected) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isConnected ? Colors.green[50] : Colors.red[50],
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isConnected ? Colors.green : Colors.red,
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            isConnected ? Icons.check_circle : Icons.error,
            color: isConnected ? Colors.green : Colors.red,
            size: 24,
          ),
          const SizedBox(height: 5),
          Text(
            deviceName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isConnected ? Colors.green[700] : Colors.red[700],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildLiveStatisticsSection(BuildContext context) {
    return Consumer<DataService>(
      builder: (context, dataService, child) {
        final latestGlucose = dataService.latestGlucoseReading;
        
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
                    FontAwesomeIcons.chartLine,
                    color: Color(0xFF4FC3F7),
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Live Statistics',
                    style: TextStyle(
                      color: Color(0xFF1565C0),
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildLiveStatItem(
                      'Current Glucose',
                      latestGlucose != null ? '${latestGlucose.value.toInt()} mg/dL' : '--',
                      latestGlucose != null ? DateFormat('HH:mm').format(latestGlucose.timestamp) : 'Start algorithm',
                      FontAwesomeIcons.droplet,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildLiveStatItem(
                      'Total Insulin (24h)',
                      '${dataService.totalInsulinPast24Hours.toStringAsFixed(1)} U',
                      '',
                      FontAwesomeIcons.syringe,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Row(
                children: [
                  Expanded(
                    child: _buildLiveStatItem(
                      'Last Insulin Delivered',
                      dataService.insulinDoses.isNotEmpty ? '${dataService.insulinDoses.last.amount.toStringAsFixed(1)} U' : '--',
                      dataService.insulinDoses.isNotEmpty ? DateFormat('HH:mm').format(dataService.insulinDoses.last.timestamp) : 'No doses yet',
                      FontAwesomeIcons.syringe,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildLiveStatItem(
                      'IOB',
                      '${dataService.insulinOnBoard.toStringAsFixed(1)} U',
                      'Past 3h',
                      FontAwesomeIcons.clock,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLiveStatItem(String title, String value, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF4FC3F7).withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF4FC3F7).withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FaIcon(
                icon,
                color: const Color(0xFF4FC3F7),
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF1565C0),
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              color: Color(0xFF1565C0),
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (subtitle.isNotEmpty)
            Text(
              subtitle,
              style: const TextStyle(
                color: Color(0xFF1976D2),
                fontSize: 10,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTrendsSection(BuildContext context) {
    return Consumer<DataService>(
      builder: (context, dataService, child) {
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
              const Text(
                'Glucose Trends (24h)',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF212121),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: _buildTrendCard(
                      'Low Glucose',
                      dataService.hypoglycemiaCount.toString(),
                      'Episodes < 70 mg/dL',
                      const Color(0xFFFF7043),
                      FontAwesomeIcons.arrowDown,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: _buildTrendCard(
                      'High Glucose',
                      dataService.hyperglycemiaCount.toString(),
                      'Episodes > 180 mg/dL',
                      const Color(0xFFFFB74D),
                      FontAwesomeIcons.arrowUp,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAlgorithmControlSection(BuildContext context) {
    return Consumer<AlgorithmService>(
      builder: (context, algorithmService, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                algorithmService.isRunning ? const Color(0xFF4CAF50) : const Color(0xFF2196F3),
                algorithmService.isRunning ? const Color(0xFF388E3C) : const Color(0xFF1976D2),
              ],
            ),
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  FaIcon(
                    algorithmService.isRunning ? FontAwesomeIcons.play : FontAwesomeIcons.robot,
                    color: Colors.white,
                    size: 24,
                  ),
                  const SizedBox(width: 10),
                  const Text(
                    'Closed Loop',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              Text(
                algorithmService.isRunning
                    ? 'Algorithm is running every 1 minute (demo mode)\nCurrent Glucose: ${algorithmService.currentGlucose.toInt()} mg/dL'
                    : 'Start the closed-loop insulin prediction algorithm',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    if (algorithmService.isRunning) {
                      algorithmService.stopAlgorithm();
                    } else {
                      algorithmService.startAlgorithm(context);
                    }
                  },
                  icon: Icon(
                    algorithmService.isRunning ? Icons.stop : Icons.play_arrow,
                  ),
                  label: Text(
                    algorithmService.isRunning ? 'Stop' : 'Start',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: algorithmService.isRunning ? const Color(0xFF4CAF50) : const Color(0xFF2196F3),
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
      },
    );
  }

  Widget _buildTrendCard(String title, String count, String subtitle, Color color, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FaIcon(
                icon,
                color: color,
                size: 16,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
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
        ],
      ),
    );
  }
}