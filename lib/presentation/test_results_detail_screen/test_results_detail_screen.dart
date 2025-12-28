import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_icon_widget.dart';
import 'widgets/detailed_metrics_widget.dart';
import 'widgets/network_info_widget.dart';
import 'widgets/speedometer_widget.dart';
import 'widgets/unit_toggle_widget.dart';

/// Test Results Detail Screen
/// Displays comprehensive speed test results with sharing capabilities
class TestResultsDetailScreen extends StatefulWidget {
  const TestResultsDetailScreen({super.key});

  @override
  State<TestResultsDetailScreen> createState() =>
      _TestResultsDetailScreenState();
}

class _TestResultsDetailScreenState extends State<TestResultsDetailScreen> {
  String _currentUnit = 'Mbps';
  bool _isLoading = false;

  // Mock test result data
  final Map<String, dynamic> _testResult = {
    'downloadSpeed': 87.5,
    'uploadSpeed': 42.3,
    'ping': 12,
    'jitter': 3,
    'serverLocation': 'New York, NY',
    'ipAddress': '192.168.1.100',
    'connectionType': 'WiFi 5GHz',
    'signalStrength': 'Excellent (-45 dBm)',
    'isp': 'Comcast Cable',
    'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final downloadSpeed = _currentUnit == 'Mbps'
        ? _testResult['downloadSpeed'] as double
        : (_testResult['downloadSpeed'] as double) * 1000;
    final uploadSpeed = _currentUnit == 'Mbps'
        ? _testResult['uploadSpeed'] as double
        : (_testResult['uploadSpeed'] as double) * 1000;

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: CustomAppBarDetail(
        title: 'Test Results',
        subtitle: _formatTimestamp(_testResult['timestamp'] as DateTime),
        actions: [
          IconButton(
            icon: CustomIconWidget(
              iconName: 'share',
              color: theme.colorScheme.onSurface,
              size: 24,
            ),
            onPressed: _shareResults,
            tooltip: 'Share',
          ),
        ],
      ),
      body: _isLoading
          ? _buildLoadingState(context)
          : SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Unit toggle
                    Align(
                      alignment: Alignment.centerRight,
                      child: UnitToggleWidget(
                        currentUnit: _currentUnit,
                        onUnitChanged: (unit) {
                          setState(() => _currentUnit = unit);
                          HapticFeedback.selectionClick();
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Speedometer visualization
                    SpeedometerWidget(
                      downloadSpeed: downloadSpeed,
                      uploadSpeed: uploadSpeed,
                      ping: _testResult['ping'] as int,
                      unit: _currentUnit,
                    ),
                    const SizedBox(height: 24),
                    // Detailed metrics
                    DetailedMetricsWidget(
                      downloadSpeed: downloadSpeed,
                      uploadSpeed: uploadSpeed,
                      ping: _testResult['ping'] as int,
                      jitter: _testResult['jitter'] as int,
                      unit: _currentUnit,
                    ),
                    const SizedBox(height: 16),
                    // Network information
                    NetworkInfoWidget(
                      serverLocation: _testResult['serverLocation'] as String,
                      ipAddress: _testResult['ipAddress'] as String,
                      connectionType: _testResult['connectionType'] as String,
                      signalStrength: _testResult['signalStrength'] as String,
                      isp: _testResult['isp'] as String,
                    ),
                    const SizedBox(height: 24),
                    // Share button
                    ElevatedButton.icon(
                      onPressed: _shareResults,
                      icon: CustomIconWidget(
                        iconName: 'share',
                        color: theme.colorScheme.onPrimary,
                        size: 20,
                      ),
                      label: const Text('Share Results'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: theme.colorScheme.primary),
          const SizedBox(height: 16),
          Text(
            'Preparing results...',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  String _formatTimestamp(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else {
      return '${timestamp.month}/${timestamp.day}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _shareResults() async {
    setState(() => _isLoading = true);
    HapticFeedback.mediumImpact();

    try {
      final downloadSpeed = _currentUnit == 'Mbps'
          ? _testResult['downloadSpeed'] as double
          : (_testResult['downloadSpeed'] as double) * 1000;
      final uploadSpeed = _currentUnit == 'Mbps'
          ? _testResult['uploadSpeed'] as double
          : (_testResult['uploadSpeed'] as double) * 1000;

      final shareText =
          '''
SpeedCheck Test Results

Download: ${downloadSpeed.toStringAsFixed(1)} $_currentUnit
Upload: ${uploadSpeed.toStringAsFixed(1)} $_currentUnit
Ping: ${_testResult['ping']} ms
Jitter: ${_testResult['jitter']} ms

Connection: ${_testResult['connectionType']}
ISP: ${_testResult['isp']}
Server: ${_testResult['serverLocation']}
IP: ${_testResult['ipAddress']}

Tested on ${_formatTimestamp(_testResult['timestamp'] as DateTime)}
''';

      await Share.share(shareText, subject: 'SpeedCheck Test Results');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Results shared successfully'),
            duration: Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to share results: ${e.toString()}'),
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(label: 'Retry', onPressed: _shareResults),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }
}
