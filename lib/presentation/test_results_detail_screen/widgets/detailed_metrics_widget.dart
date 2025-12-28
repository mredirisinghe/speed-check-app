import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Widget displaying detailed metrics with progress bars
class DetailedMetricsWidget extends StatelessWidget {
  final double downloadSpeed;
  final double uploadSpeed;
  final int ping;
  final int jitter;
  final String unit;

  const DetailedMetricsWidget({
    super.key,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.ping,
    required this.jitter,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Detailed Metrics',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildMetricWithProgress(
            context,
            'Download Speed',
            downloadSpeed,
            unit,
            downloadSpeed / 100,
            _getSpeedColor(downloadSpeed, theme),
          ),
          const SizedBox(height: 16),
          _buildMetricWithProgress(
            context,
            'Upload Speed',
            uploadSpeed,
            unit,
            uploadSpeed / 100,
            _getSpeedColor(uploadSpeed, theme),
          ),
          const SizedBox(height: 16),
          _buildMetricRow(
            context,
            'Ping Latency',
            '$ping ms',
            CustomIconWidget(
              iconName: 'network_ping',
              color: theme.colorScheme.primary,
              size: 20,
            ),
          ),
          const SizedBox(height: 12),
          _buildMetricRow(
            context,
            'Jitter',
            '$jitter ms',
            CustomIconWidget(
              iconName: 'show_chart',
              color: theme.colorScheme.primary,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricWithProgress(
    BuildContext context,
    String label,
    double value,
    String unit,
    double progress,
    Color color,
  ) {
    final theme = Theme.of(context);
    final clampedProgress = progress.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            Text(
              '${value.toStringAsFixed(1)} $unit',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: clampedProgress,
            backgroundColor: theme.colorScheme.outline.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricRow(
    BuildContext context,
    String label,
    String value,
    Widget icon,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        icon,
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getSpeedColor(double speed, ThemeData theme) {
    if (speed >= 50) {
      return const Color(0xFF059669);
    } else if (speed >= 25) {
      return const Color(0xFFD97706);
    } else {
      return const Color(0xFFDC2626);
    }
  }
}
