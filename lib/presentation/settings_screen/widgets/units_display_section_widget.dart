import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Units & Display section widget
/// Contains settings for speed units, number formatting, and chart display
class UnitsDisplaySectionWidget extends StatelessWidget {
  final bool useMbps;
  final bool useCommaFormatting;
  final bool showChartGrid;
  final ValueChanged<bool> onUseMbpsChanged;
  final ValueChanged<bool> onUseCommaFormattingChanged;
  final ValueChanged<bool> onShowChartGridChanged;

  const UnitsDisplaySectionWidget({
    super.key,
    required this.useMbps,
    required this.useCommaFormatting,
    required this.showChartGrid,
    required this.onUseMbpsChanged,
    required this.onUseCommaFormattingChanged,
    required this.onShowChartGridChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section header
          Padding(
            padding: EdgeInsets.all(4.w),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: CustomIconWidget(
                    iconName: 'tune',
                    color: theme.colorScheme.primary,
                    size: 5.w,
                  ),
                ),
                SizedBox(width: 3.w),
                Text(
                  'Units & Display',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            thickness: 1,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),

          // Speed units toggle
          _buildSettingRow(
            context: context,
            title: 'Speed Units',
            subtitle: useMbps
                ? 'Megabits per second (Mbps)'
                : 'Kilobits per second (Kbps)',
            trailing: Switch(
              value: useMbps,
              onChanged: (value) {
                HapticFeedback.selectionClick();
                onUseMbpsChanged(value);
              },
            ),
          ),

          Divider(
            height: 1,
            thickness: 1,
            indent: 4.w,
            endIndent: 4.w,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),

          // Number formatting toggle
          _buildSettingRow(
            context: context,
            title: 'Number Formatting',
            subtitle: useCommaFormatting
                ? 'Use comma separators (1,000.00)'
                : 'No separators (1000.00)',
            trailing: Switch(
              value: useCommaFormatting,
              onChanged: (value) {
                HapticFeedback.selectionClick();
                onUseCommaFormattingChanged(value);
              },
            ),
          ),

          Divider(
            height: 1,
            thickness: 1,
            indent: 4.w,
            endIndent: 4.w,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),

          // Chart grid toggle
          _buildSettingRow(
            context: context,
            title: 'Chart Grid Lines',
            subtitle: showChartGrid
                ? 'Show grid lines on charts'
                : 'Hide grid lines on charts',
            trailing: Switch(
              value: showChartGrid,
              onChanged: (value) {
                HapticFeedback.selectionClick();
                onShowChartGridChanged(value);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingRow({
    required BuildContext context,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  subtitle,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 3.w),
          trailing,
        ],
      ),
    );
  }
}
