import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/network/mock_api_client.dart';
import '../../../../shared/widgets/loading_widget.dart';

class HealthDashboardPage extends StatefulWidget {
  const HealthDashboardPage({super.key});

  @override
  State<HealthDashboardPage> createState() => _HealthDashboardPageState();
}

class _HealthDashboardPageState extends State<HealthDashboardPage> {
  final MockApiClient _apiClient = MockApiClient();
  Map<String, dynamic>? _healthData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadHealthData();
  }

  Future<void> _loadHealthData() async {
    setState(() => _isLoading = true);
    try {
      final data = await _apiClient.getHealthData();
      setState(() {
        _healthData = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundWhite,
      appBar: AppBar(
        title: const Text('Health Dashboard'),
        backgroundColor: AppTheme.healthColor,
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: _loadHealthData,
          ),
        ],
      ),
      body: _isLoading
          ? const LoadingWidget(message: 'Loading health data...')
          : _healthData == null
              ? const Center(child: Text('No health data available'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppTheme.mdSpacing),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Connection Status
                      _ConnectionCard(
                        device: _healthData!['device'] ?? 'No device',
                        isConnected: _healthData!['connected'] ?? false,
                      ),
                      const SizedBox(height: AppTheme.mdSpacing),
                      
                      // Main Metrics
                      Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              title: 'Heart Rate',
                              value: '${_healthData!['heart_rate'] ?? '--'}',
                              unit: 'bpm',
                              icon: Icons.favorite,
                              color: AppTheme.errorRed,
                              isHigh: (_healthData!['heart_rate'] ?? 0) > 100,
                            ),
                          ),
                          const SizedBox(width: AppTheme.mdSpacing),
                          Expanded(
                            child: _MetricCard(
                              title: 'Steps',
                              value: '${_healthData!['steps'] ?? '--'}',
                              unit: 'steps',
                              icon: Icons.directions_walk,
                              color: AppTheme.primaryBlue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.mdSpacing),
                      
                      Row(
                        children: [
                          Expanded(
                            child: _MetricCard(
                              title: 'Sleep',
                              value: '${(_healthData!['sleep_hours'] ?? 0).toStringAsFixed(1)}',
                              unit: 'hours',
                              icon: Icons.bedtime,
                              color: AppTheme.secondaryTeal,
                            ),
                          ),
                          const SizedBox(width: AppTheme.mdSpacing),
                          Expanded(
                            child: _MetricCard(
                              title: 'Calories',
                              value: '${_healthData!['calories'] ?? '--'}',
                              unit: 'kcal',
                              icon: Icons.local_fire_department,
                              color: AppTheme.accentOrange,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppTheme.mdSpacing),
                      
                      // Blood Pressure Card
                      _BloodPressureCard(
                        systolic: _healthData!['blood_pressure']?['systolic'] ?? 0,
                        diastolic: _healthData!['blood_pressure']?['diastolic'] ?? 0,
                      ),
                      const SizedBox(height: AppTheme.lgSpacing),
                      
                      // Emergency Contact Button
                      SizedBox(
                        width: double.infinity,
                        height: 64,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Call emergency
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.errorRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(AppTheme.mediumRadius),
                            ),
                          ),
                          icon: const Icon(Icons.emergency, size: 28),
                          label: const Text(
                            'Emergency Contact',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: AppTheme.lgSpacing),
                      
                      // Last Sync
                      Center(
                        child: Text(
                          'Last synced: ${DateTime.now().toString().substring(0, 16)}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _ConnectionCard extends StatelessWidget {
  final String device;
  final bool isConnected;

  const _ConnectionCard({
    required this.device,
    required this.isConnected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mdSpacing),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: isConnected 
                    ? AppTheme.successGreen.withOpacity(0.2) 
                    : AppTheme.errorRed.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.watch,
                color: isConnected ? AppTheme.successGreen : AppTheme.errorRed,
              ),
            ),
            const SizedBox(width: AppTheme.mdSpacing),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    device,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  Text(
                    isConnected ? 'Connected' : 'Disconnected',
                    style: TextStyle(
                      fontSize: 14,
                      color: isConnected ? AppTheme.successGreen : AppTheme.errorRed,
                    ),
                  ),
                ],
              ),
            ),
            if (!isConnected)
              TextButton(
                onPressed: () {},
                child: const Text('Connect'),
              ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;
  final bool isHigh;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    this.isHigh = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mdSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 24),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.smSpacing),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: isHigh ? AppTheme.errorRed : AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(width: 4),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    unit,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BloodPressureCard extends StatelessWidget {
  final int systolic;
  final int diastolic;

  const _BloodPressureCard({
    required this.systolic,
    required this.diastolic,
  });

  String get _status {
    if (systolic < 120 && diastolic < 80) return 'Normal';
    if (systolic < 130 && diastolic < 80) return 'Elevated';
    if (systolic < 140 || diastolic < 90) return 'High';
    return 'Very High';
  }

  Color get _statusColor {
    if (systolic < 120 && diastolic < 80) return AppTheme.successGreen;
    if (systolic < 130 && diastolic < 80) return AppTheme.warningYellow;
    if (systolic < 140 || diastolic < 90) return Colors.orange;
    return AppTheme.errorRed;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.mdSpacing),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.speed, color: AppTheme.primaryBlue, size: 24),
                const SizedBox(width: 8),
                const Text(
                  'Blood Pressure',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _status,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: _statusColor,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.mdSpacing),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _BloodPressureValue(
                  label: 'Systolic',
                  value: systolic,
                  isTop: true,
                ),
                const Text(
                  '/',
                  style: TextStyle(
                    fontSize: 32,
                    color: AppTheme.textSecondary,
                  ),
                ),
                _BloodPressureValue(
                  label: 'Diastolic',
                  value: diastolic,
                  isTop: false,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BloodPressureValue extends StatelessWidget {
  final String label;
  final int value;
  final bool isTop;

  const _BloodPressureValue({
    required this.label,
    required this.value,
    required this.isTop,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.textPrimary,
          ),
        ),
        const Text(
          'mmHg',
          style: TextStyle(
            fontSize: 12,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }
}

