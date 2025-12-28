import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '/core/app_export.dart';
import '/widgets/custom_app_bar.dart';
import '/widgets/custom_bottom_bar.dart';
import '/widgets/custom_icon_widget.dart';
import 'widgets/empty_history_widget.dart';
import 'widgets/filter_bottom_sheet_widget.dart';
import 'widgets/speed_trend_chart_widget.dart';
import 'widgets/test_result_card_widget.dart';

/// History Screen displays chronological test results with trend visualization
/// Implements swipeable cards, interactive charts, and filtering capabilities
class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  int _currentBottomNavIndex = 1;
  String _selectedMetric = 'download';
  String _selectedDateRange = 'All time';
  String _selectedNetworkType = 'All';
  bool _isRefreshing = false;

  final List<Map<String, dynamic>> _testHistory = [
    {
      "id": 1,
      "timestamp": DateTime.now().subtract(const Duration(hours: 2)),
      "downloadSpeed": 85.4,
      "uploadSpeed": 42.3,
      "ping": 12,
      "networkType": "WiFi",
    },
    {
      "id": 2,
      "timestamp": DateTime.now().subtract(const Duration(hours: 5)),
      "downloadSpeed": 72.8,
      "uploadSpeed": 38.6,
      "ping": 18,
      "networkType": "WiFi",
    },
    {
      "id": 3,
      "timestamp": DateTime.now().subtract(const Duration(days: 1)),
      "downloadSpeed": 45.2,
      "uploadSpeed": 22.1,
      "ping": 45,
      "networkType": "Cellular",
    },
    {
      "id": 4,
      "timestamp": DateTime.now().subtract(const Duration(days: 2)),
      "downloadSpeed": 92.1,
      "uploadSpeed": 48.7,
      "ping": 8,
      "networkType": "WiFi",
    },
    {
      "id": 5,
      "timestamp": DateTime.now().subtract(const Duration(days: 3)),
      "downloadSpeed": 38.9,
      "uploadSpeed": 18.4,
      "ping": 52,
      "networkType": "Cellular",
    },
    {
      "id": 6,
      "timestamp": DateTime.now().subtract(const Duration(days: 5)),
      "downloadSpeed": 78.3,
      "uploadSpeed": 41.2,
      "ping": 15,
      "networkType": "WiFi",
    },
    {
      "id": 7,
      "timestamp": DateTime.now().subtract(const Duration(days: 7)),
      "downloadSpeed": 65.7,
      "uploadSpeed": 35.8,
      "ping": 22,
      "networkType": "WiFi",
    },
  ];

  List<Map<String, dynamic>> get _filteredHistory {
    var filtered = List<Map<String, dynamic>>.from(_testHistory);

    if (_selectedNetworkType != 'All') {
      filtered = filtered
          .where((test) => test['networkType'] == _selectedNetworkType)
          .toList();
    }

    if (_selectedDateRange != 'All time') {
      final now = DateTime.now();
      DateTime cutoffDate;

      if (_selectedDateRange == 'Last 7 days') {
        cutoffDate = now.subtract(const Duration(days: 7));
      } else if (_selectedDateRange == 'Last 30 days') {
        cutoffDate = now.subtract(const Duration(days: 30));
      } else {
        cutoffDate = now.subtract(const Duration(days: 90));
      }

      filtered = filtered.where((test) {
        final timestamp = test['timestamp'] as DateTime;
        return timestamp.isAfter(cutoffDate);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: CustomAppBarWithActions(
        title: 'Speed History',
        actions: [
          IconButton(
            onPressed: _showFilterBottomSheet,
            icon: CustomIconWidget(
              iconName: 'filter_list',
              size: 6.w,
              color: theme.colorScheme.onSurface,
            ),
            tooltip: 'Filter results',
          ),
          IconButton(
            onPressed: _toggleMetric,
            icon: CustomIconWidget(
              iconName: _selectedMetric == 'download' ? 'download' : 'upload',
              size: 6.w,
              color: theme.colorScheme.primary,
            ),
            tooltip: 'Toggle metric',
          ),
        ],
      ),
      body: _filteredHistory.isEmpty
          ? EmptyHistoryWidget(onRunTest: _navigateToHome)
          : RefreshIndicator(
              onRefresh: _handleRefresh,
              color: theme.colorScheme.primary,
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.all(4.w),
                      child: SpeedTrendChartWidget(
                        testHistory: _filteredHistory,
                        selectedMetric: _selectedMetric,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 4.w,
                        vertical: 2.h,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Recent Tests',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_selectedDateRange != 'All time' ||
                              _selectedNetworkType != 'All')
                            TextButton.icon(
                              onPressed: _clearFilters,
                              icon: CustomIconWidget(
                                iconName: 'clear',
                                size: 4.w,
                                color: theme.colorScheme.primary,
                              ),
                              label: const Text('Clear Filters'),
                            ),
                        ],
                      ),
                    ),
                  ),
                  SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final test = _filteredHistory[index];
                      return TestResultCardWidget(
                        testResult: test,
                        onTap: () => _navigateToDetail(test),
                        onShare: () => _shareResult(test),
                        onDelete: () => _deleteResult(test),
                      );
                    }, childCount: _filteredHistory.length),
                  ),
                  SliverToBoxAdapter(child: SizedBox(height: 2.h)),
                ],
              ),
            ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: _currentBottomNavIndex,
        onTap: (index) {
          setState(() {
            _currentBottomNavIndex = index;
          });
        },
      ),
    );
  }

  void _toggleMetric() {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedMetric = _selectedMetric == 'download' ? 'upload' : 'download';
    });
  }

  void _showFilterBottomSheet() {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FilterBottomSheetWidget(
        selectedDateRange: _selectedDateRange,
        selectedNetworkType: _selectedNetworkType,
        onApplyFilter: (dateRange, networkType) {
          setState(() {
            _selectedDateRange = dateRange;
            _selectedNetworkType = networkType;
          });
        },
      ),
    );
  }

  void _clearFilters() {
    HapticFeedback.selectionClick();
    setState(() {
      _selectedDateRange = 'All time';
      _selectedNetworkType = 'All';
    });
  }

  Future<void> _handleRefresh() async {
    setState(() {
      _isRefreshing = true;
    });

    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _isRefreshing = false;
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('History updated'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2.w),
          ),
        ),
      );
    }
  }

  void _navigateToDetail(Map<String, dynamic> test) {
    HapticFeedback.selectionClick();
    Navigator.pushNamed(
      context,
      '/test-results-detail-screen',
      arguments: test,
    );
  }

  void _shareResult(Map<String, dynamic> test) {
    HapticFeedback.selectionClick();
    final timestamp = test['timestamp'] as DateTime;
    final formattedDate =
        '${timestamp.month}/${timestamp.day}/${timestamp.year} ${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';
    final shareText =
        '''
SpeedCheck Test Results
Date: $formattedDate
Network: ${test['networkType']}

Download: ${test['downloadSpeed'].toStringAsFixed(1)} Mbps
Upload: ${test['uploadSpeed'].toStringAsFixed(1)} Mbps
Ping: ${test['ping']} ms
''';

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Share: $shareText'),
        duration: const Duration(seconds: 3),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(2.w)),
      ),
    );
  }

  void _deleteResult(Map<String, dynamic> test) {
    HapticFeedback.selectionClick();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Test Result'),
        content: const Text(
          'Are you sure you want to delete this test result? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _testHistory.removeWhere((t) => t['id'] == test['id']);
              });
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text('Test result deleted'),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(2.w),
                  ),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _navigateToHome() {
    HapticFeedback.selectionClick();
    Navigator.pushReplacementNamed(context, '/home-screen');
  }
}
