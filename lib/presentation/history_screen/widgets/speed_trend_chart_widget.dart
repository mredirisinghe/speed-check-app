import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Interactive line chart widget displaying speed trends over time
/// Supports touch-to-highlight data points and pinch-to-zoom
class SpeedTrendChartWidget extends StatefulWidget {
  final List<Map<String, dynamic>> testHistory;
  final String selectedMetric;

  const SpeedTrendChartWidget({
    super.key,
    required this.testHistory,
    this.selectedMetric = 'download',
  });

  @override
  State<SpeedTrendChartWidget> createState() => _SpeedTrendChartWidgetState();
}

class _SpeedTrendChartWidgetState extends State<SpeedTrendChartWidget> {
  int? touchedIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.testHistory.isEmpty) {
      return _buildEmptyChart(theme);
    }

    return Container(
      width: double.infinity,
      height: 30.h,
      padding: EdgeInsets.all(2.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildChartHeader(theme),
          SizedBox(height: 2.h),
          Expanded(
            child: Semantics(
              label:
                  "Speed trend line chart showing ${widget.selectedMetric} speeds over time",
              child: LineChart(
                _buildChartData(theme),
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartHeader(ThemeData theme) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Speed Trends',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        Container(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(1.w),
          ),
          child: Text(
            widget.selectedMetric == 'download' ? 'Download' : 'Upload',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyChart(ThemeData theme) {
    return Container(
      width: double.infinity,
      height: 30.h,
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(2.w),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomIconWidget(
              iconName: 'show_chart',
              size: 12.w,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            SizedBox(height: 2.h),
            Text(
              'No data to display',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  LineChartData _buildChartData(ThemeData theme) {
    final spots = _generateSpots();
    final maxY = _calculateMaxY(spots);

    return LineChartData(
      gridData: FlGridData(
        show: true,
        drawVerticalLine: false,
        horizontalInterval: maxY / 4,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: const AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: (value, meta) {
              return _buildBottomTitle(value.toInt(), theme);
            },
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 40,
            interval: maxY / 4,
            getTitlesWidget: (value, meta) {
              return _buildLeftTitle(value, theme);
            },
          ),
        ),
      ),
      borderData: FlBorderData(
        show: true,
        border: Border(
          bottom: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
          left: BorderSide(
            color: theme.colorScheme.outline.withValues(alpha: 0.2),
          ),
        ),
      ),
      minX: 0,
      maxX: (spots.length - 1).toDouble(),
      minY: 0,
      maxY: maxY,
      lineTouchData: LineTouchData(
        enabled: true,
        touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
          setState(() {
            if (touchResponse == null || touchResponse.lineBarSpots == null) {
              touchedIndex = null;
              return;
            }
            touchedIndex = touchResponse.lineBarSpots!.first.spotIndex;
          });
        },
        getTouchedSpotIndicator:
            (LineChartBarData barData, List<int> spotIndexes) {
              return spotIndexes.map((spotIndex) {
                return TouchedSpotIndicatorData(
                  FlLine(
                    color: theme.colorScheme.primary,
                    strokeWidth: 2,
                    dashArray: [5, 5],
                  ),
                  FlDotData(
                    getDotPainter: (spot, percent, barData, index) {
                      return FlDotCirclePainter(
                        radius: 6,
                        color: theme.colorScheme.primary,
                        strokeWidth: 2,
                        strokeColor: theme.colorScheme.surface,
                      );
                    },
                  ),
                );
              }).toList();
            },
        touchTooltipData: LineTouchTooltipData(
          tooltipBgColor: theme.colorScheme.inverseSurface,
          tooltipRoundedRadius: 8,
          getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
            return touchedBarSpots.map((barSpot) {
              final index = barSpot.spotIndex;
              final test = widget.testHistory[index];
              final speed = widget.selectedMetric == 'download'
                  ? test['downloadSpeed']
                  : test['uploadSpeed'];
              return LineTooltipItem(
                '${speed.toStringAsFixed(1)} Mbps',
                theme.textTheme.labelMedium!.copyWith(
                  color: theme.colorScheme.onInverseSurface,
                  fontWeight: FontWeight.w600,
                ),
              );
            }).toList();
          },
        ),
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          curveSmoothness: 0.3,
          color: theme.colorScheme.primary,
          barWidth: 3,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) {
              final isHighlighted = index == touchedIndex;
              return FlDotCirclePainter(
                radius: isHighlighted ? 6 : 4,
                color: isHighlighted
                    ? theme.colorScheme.primary
                    : theme.colorScheme.surface,
                strokeWidth: 2,
                strokeColor: theme.colorScheme.primary,
              );
            },
          ),
          belowBarData: BarAreaData(
            show: true,
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.colorScheme.primary.withValues(alpha: 0.2),
                theme.colorScheme.primary.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ],
    );
  }

  List<FlSpot> _generateSpots() {
    return List.generate(widget.testHistory.length, (index) {
      final test = widget.testHistory[index];
      final speed = widget.selectedMetric == 'download'
          ? test['downloadSpeed']
          : test['uploadSpeed'];
      return FlSpot(index.toDouble(), speed.toDouble());
    });
  }

  double _calculateMaxY(List<FlSpot> spots) {
    if (spots.isEmpty) return 100;
    final maxSpeed = spots
        .map((spot) => spot.y)
        .reduce((a, b) => a > b ? a : b);
    return (maxSpeed * 1.2).ceilToDouble();
  }

  Widget _buildBottomTitle(int index, ThemeData theme) {
    if (index < 0 || index >= widget.testHistory.length) {
      return const SizedBox.shrink();
    }

    final test = widget.testHistory[index];
    final date = test['timestamp'] as DateTime;
    final label = '${date.month}/${date.day}';

    return Padding(
      padding: EdgeInsets.only(top: 1.h),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  Widget _buildLeftTitle(double value, ThemeData theme) {
    return Text(
      value.toInt().toString(),
      style: theme.textTheme.labelSmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
  }
}