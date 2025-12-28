import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/metric_card_widget.dart';
import './widgets/speedometer_widget.dart';
import './widgets/start_test_button_widget.dart';
import './widgets/wave_visualization_widget.dart';

/// Home Screen - Primary interface for speed testing
/// Displays speedometer visualization and real-time metrics
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  int _currentBottomNavIndex = 0;
  bool _isTesting = false;
  bool _testCompleted = false;
  double _downloadSpeed = 0.0;
  double _uploadSpeed = 0.0;
  int _pingLatency = 0;
  bool _showMbps = true;

  late AnimationController _speedometerController;
  late AnimationController _metricController;

  @override
  void initState() {
    super.initState();
    _speedometerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _metricController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
  }

  @override
  void dispose() {
    _speedometerController.dispose();
    _metricController.dispose();
    super.dispose();
  }

  /// Start speed test with animation
  Future<void> _startSpeedTest() async {
    if (_isTesting) {
      _stopSpeedTest();
      return;
    }

    setState(() {
      _isTesting = true;
      _testCompleted = false;
      _downloadSpeed = 0.0;
      _uploadSpeed = 0.0;
      _pingLatency = 0;
    });

    HapticFeedback.mediumImpact();
    _speedometerController.forward(from: 0.0);

    // Simulate ping test
    await _simulatePingTest();

    // Simulate download test
    await _simulateDownloadTest();

    // Simulate upload test
    await _simulateUploadTest();

    setState(() {
      _isTesting = false;
      _testCompleted = true;
    });

    _metricController.forward(from: 0.0);
    HapticFeedback.lightImpact();
  }

  /// Stop ongoing speed test
  void _stopSpeedTest() {
    setState(() {
      _isTesting = false;
      _testCompleted = false;
      _downloadSpeed = 0.0;
      _uploadSpeed = 0.0;
      _pingLatency = 0;
    });
    _speedometerController.reset();
    HapticFeedback.selectionClick();
  }

  /// Simulate ping latency test
  Future<void> _simulatePingTest() async {
    for (int i = 0; i <= 11; i++) {
      if (!_isTesting) break;
      await Future.delayed(const Duration(milliseconds: 100));
      setState(() => _pingLatency = i);
    }
  }

  /// Simulate download speed test
  Future<void> _simulateDownloadTest() async {
    for (double speed = 0.0; speed <= 42.3; speed += 3.5) {
      if (!_isTesting) break;
      await Future.delayed(const Duration(milliseconds: 150));
      setState(() => _downloadSpeed = speed);
    }
  }

  /// Simulate upload speed test
  Future<void> _simulateUploadTest() async {
    for (double speed = 0.0; speed <= 6.8; speed += 0.5) {
      if (!_isTesting) break;
      await Future.delayed(const Duration(milliseconds: 150));
      setState(() => _uploadSpeed = speed);
    }
  }

  /// Toggle speed unit between Mbps and Kbps
  void _toggleSpeedUnit() {
    setState(() => _showMbps = !_showMbps);
    HapticFeedback.selectionClick();
  }

  /// Share test results
  void _shareResults() {
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Download: ${_downloadSpeed.toStringAsFixed(1)} Mbps\nUpload: ${_uploadSpeed.toStringAsFixed(1)} Mbps\nPing: $_pingLatency ms',
          style: const TextStyle(fontFamily: 'JetBrains Mono'),
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  /// Pull to refresh - reset test
  Future<void> _handleRefresh() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _testCompleted = false;
      _downloadSpeed = 0.0;
      _uploadSpeed = 0.0;
      _pingLatency = 0;
    });
    _speedometerController.reset();
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBarHome(
        title: 'NETWORK SPEEDCHECK',
        actions: _testCompleted
            ? [
                IconButton(
                  icon: CustomIconWidget(
                    iconName: 'share',
                    color: theme.colorScheme.primary,
                    size: 24,
                  ),
                  onPressed: _shareResults,
                  tooltip: 'Share Results',
                ),
              ]
            : null,
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _handleRefresh,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 2.h),
              child: Column(
                children: [
                  SizedBox(height: 2.h),

                  // Speedometer Widget
                  SpeedometerWidget(
                    currentSpeed: _isTesting ? _downloadSpeed : 0.0,
                    maxSpeed: 100.0,
                    isTesting: _isTesting,
                    controller: _speedometerController,
                  ),
                  SizedBox(height: 1.h),

                  // Ping display below speedometer
                  Text(
                    '${_pingLatency}ms',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(height: 4.h),

                  // Metric Cards Row
                  Row(
                    children: [
                      Expanded(
                        child: GestureDetector(
                          onLongPress: _toggleSpeedUnit,
                          child: MetricCardWidget(
                            title: 'Download',
                            value: _showMbps
                                ? _downloadSpeed.toStringAsFixed(1)
                                : (_downloadSpeed * 1000).toStringAsFixed(0),
                            unit: _showMbps ? 'Mbps' : 'Kbps',
                            icon: 'download',
                            color: theme.colorScheme.primary,
                            controller: _metricController,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: GestureDetector(
                          onLongPress: _toggleSpeedUnit,
                          child: MetricCardWidget(
                            title: 'Upload',
                            value: _showMbps
                                ? _uploadSpeed.toStringAsFixed(1)
                                : (_uploadSpeed * 1000).toStringAsFixed(0),
                            unit: _showMbps ? 'Mbps' : 'Kbps',
                            icon: 'upload',
                            color: AppTheme.successLight,
                            controller: _metricController,
                          ),
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: MetricCardWidget(
                          title: 'Ping',
                          value: _pingLatency.toString(),
                          unit: 'ms',
                          icon: 'network_ping',
                          color: AppTheme.warningLight,
                          controller: _metricController,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 3.h),

                  // Wave Visualization
                  WaveVisualizationWidget(isActive: _isTesting),
                  SizedBox(height: 3.h),

                  // Start Test Button
                  StartTestButtonWidget(
                    isTesting: _isTesting,
                    onPressed: _startSpeedTest,
                  ),
                  SizedBox(height: 2.h),

                  // Network Info
                  if (_testCompleted)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 4.w),
                      child: Text(
                        'LSP 192.168.0.1',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: _currentBottomNavIndex,
        onTap: (index) {
          setState(() => _currentBottomNavIndex = index);
          HapticFeedback.selectionClick();

          switch (index) {
            case 0:
              break;
            case 1:
              Navigator.pushNamed(context, AppRoutes.history);
              break;
            case 2:
              Navigator.pushNamed(context, AppRoutes.settings);
              break;
          }
        },
      ),
    );
  }
}
