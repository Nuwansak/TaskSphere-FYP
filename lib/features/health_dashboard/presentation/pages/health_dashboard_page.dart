/*
|--------------------------------------------------------------------------
| Health Dashboard Main Page
|--------------------------------------------------------------------------
| Displays:
| - Health metrics
| - Smartwatch/device connection
| - Blood pressure information
| - Emergency contact button
|--------------------------------------------------------------------------
*/

class HealthDashboardPage extends StatefulWidget {
  const HealthDashboardPage({super.key});

  @override
  State<HealthDashboardPage> createState() =>
      _HealthDashboardPageState();
}

class _HealthDashboardPageState
    extends State<HealthDashboardPage> {

  // Mock API client for fetching health data
  final MockApiClient _apiClient = MockApiClient();

  // Stores health data from API
  Map<String, dynamic>? _healthData;

  // Loading state
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();

    // Load health data when page starts
    _loadHealthData();
  }

  // Fetches health data from API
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

      // Page background color
      backgroundColor: AppTheme.backgroundWhite,

      // Top App Bar
      appBar: AppBar(
        title: const Text('Health Dashboard'),
        backgroundColor: AppTheme.healthColor,

        actions: [

          // Refresh button
          IconButton(
            icon: const Icon(Icons.sync),
            onPressed: _loadHealthData,
          ),
        ],
      ),

      // Page body
      body: _isLoading
          ? const LoadingWidget(
              message: 'Loading health data...',
            )

          : _healthData == null
              ? const Center(
                  child: Text(
                    'No health data available',
                  ),
                )

              : SingleChildScrollView(
                  padding: const EdgeInsets.all(
                    AppTheme.mdSpacing,
                  ),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      // Device connection card
                      _ConnectionCard(
                        device:
                            _healthData!['device'] ??
                                'No device',

                        isConnected:
                            _healthData!['connected'] ??
                                false,
                      ),

                      const SizedBox(
                        height: AppTheme.mdSpacing,
                      ),

                      // Health metrics row 1
                      Row(
                        children: [

                          // Heart rate card
                          Expanded(
                            child: _MetricCard(
                              title: 'Heart Rate',

                              value:
                                  '${_healthData!['heart_rate'] ?? '--'}',

                              unit: 'bpm',

                              icon: Icons.favorite,

                              color: AppTheme.errorRed,

                              // Highlight if heart rate is high
                              isHigh:
                                  (_healthData!['heart_rate'] ??
                                          0) >
                                      100,
                            ),
                          ),

                          const SizedBox(
                            width: AppTheme.mdSpacing,
                          ),

                          // Steps card
                          Expanded(
                            child: _MetricCard(
                              title: 'Steps',

                              value:
                                  '${_healthData!['steps'] ?? '--'}',

                              unit: 'steps',

                              icon:
                                  Icons.directions_walk,

                              color:
                                  AppTheme.primaryBlue,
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