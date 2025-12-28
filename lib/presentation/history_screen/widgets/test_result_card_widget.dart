import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Individual test result card with swipe actions
/// Displays timestamp, speeds, ping, and network type with color-coded indicators
class TestResultCardWidget extends StatelessWidget {
  final Map<String, dynamic> testResult;
  final VoidCallback onTap;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  const TestResultCardWidget({
    super.key,
    required this.testResult,
    required this.onTap,
    required this.onShare,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final timestamp = testResult['timestamp'] as DateTime;
    final downloadSpeed = testResult['downloadSpeed'] as double;
    final uploadSpeed = testResult['uploadSpeed'] as double;
    final ping = testResult['ping'] as int;
    final networkType = testResult['networkType'] as String;

    return Slidable(
      key: ValueKey(testResult['id']),
      startActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onShare(),
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: theme.colorScheme.onPrimary,
            icon: Icons.share,
            label: 'Share',
            borderRadius: BorderRadius.circular(2.w),
          ),
        ],
      ),
      endActionPane: ActionPane(
        motion: const DrawerMotion(),
        children: [
          SlidableAction(
            onPressed: (_) => onDelete(),
            backgroundColor: theme.colorScheme.error,
            foregroundColor: theme.colorScheme.onError,
            icon: Icons.delete,
            label: 'Delete',
            borderRadius: BorderRadius.circular(2.w),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(2.w),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
          padding: EdgeInsets.all(3.w),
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
              _buildHeader(theme, timestamp, networkType),
              SizedBox(height: 2.h),
              _buildSpeedMetrics(theme, downloadSpeed, uploadSpeed, ping),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, DateTime timestamp, String networkType) {
    final formattedDate =
        '${timestamp.month}/${timestamp.day}/${timestamp.year}';
    final formattedTime =
        '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              formattedDate,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 0.5.h),
            Text(
              formattedTime,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        _buildNetworkBadge(theme, networkType),
      ],
    );
  }

  Widget _buildNetworkBadge(ThemeData theme, String networkType) {
    final isWifi = networkType.toLowerCase() == 'wifi';
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
      decoration: BoxDecoration(
        color: isWifi
            ? theme.colorScheme.primaryContainer
            : theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(1.w),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CustomIconWidget(
            iconName: isWifi ? 'wifi' : 'signal_cellular_alt',
            size: 4.w,
            color: isWifi
                ? theme.colorScheme.primary
                : theme.colorScheme.secondary,
          ),
          SizedBox(width: 1.w),
          Text(
            networkType,
            style: theme.textTheme.labelSmall?.copyWith(
              color: isWifi
                  ? theme.colorScheme.primary
                  : theme.colorScheme.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedMetrics(
    ThemeData theme,
    double downloadSpeed,
    double uploadSpeed,
    int ping,
  ) {
    return Row(
      children: [
        Expanded(
          child: _buildMetricItem(
            theme,
            'Download',
            '${downloadSpeed.toStringAsFixed(1)} Mbps',
            _getSpeedColor(theme, downloadSpeed),
            Icons.download,
          ),
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: _buildMetricItem(
            theme,
            'Upload',
            '${uploadSpeed.toStringAsFixed(1)} Mbps',
            _getSpeedColor(theme, uploadSpeed),
            Icons.upload,
          ),
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: _buildMetricItem(
            theme,
            'Ping',
            '$ping ms',
            _getPingColor(theme, ping),
            Icons.speed,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricItem(
    ThemeData theme,
    String label,
    String value,
    Color color,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CustomIconWidget(
              iconName: icon
                  .toString()
                  .split('.')
                  .last
                  .replaceAll('IconData(U+', '')
                  .replaceAll(')', ''),
              size: 3.w,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(width: 1.w),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        SizedBox(height: 0.5.h),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Color _getSpeedColor(ThemeData theme, double speed) {
    if (speed >= 50) {
      return const Color(0xFF059669);
    } else if (speed >= 25) {
      return const Color(0xFFD97706);
    } else {
      return const Color(0xFFDC2626);
    }
  }

  Color _getPingColor(ThemeData theme, int ping) {
    if (ping <= 50) {
      return const Color(0xFF059669);
    } else if (ping <= 100) {
      return const Color(0xFFD97706);
    } else {
      return const Color(0xFFDC2626);
    }
  }
}
