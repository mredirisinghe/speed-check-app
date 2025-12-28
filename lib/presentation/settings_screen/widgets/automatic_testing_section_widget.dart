import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Automatic Testing section widget
/// Contains settings for scheduling automatic speed tests
class AutomaticTestingSectionWidget extends StatelessWidget {
  final bool autoTestEnabled;
  final String autoTestInterval;
  final ValueChanged<bool> onAutoTestEnabledChanged;
  final ValueChanged<String> onAutoTestIntervalChanged;

  const AutomaticTestingSectionWidget({
    super.key,
    required this.autoTestEnabled,
    required this.autoTestInterval,
    required this.onAutoTestEnabledChanged,
    required this.onAutoTestIntervalChanged,
  });

  /// Show interval picker dialog
  Future<void> _showIntervalPicker(BuildContext context) async {
    final theme = Theme.of(context);
    final intervals = ['Off', 'Hourly', 'Daily', 'Weekly'];

    final selected = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Padding(
              padding: EdgeInsets.symmetric(vertical: 1.h),
              child: Container(
                width: 10.w,
                height: 0.5.h,
                decoration: BoxDecoration(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.3,
                  ),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),

            // Title
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
              child: Text(
                'Test Interval',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            Divider(
              height: 1,
              thickness: 1,
              color: theme.colorScheme.outline.withValues(alpha: 0.1),
            ),

            // Interval options
            ...intervals.map(
              (interval) => ListTile(
                title: Text(interval, style: theme.textTheme.bodyLarge),
                trailing: autoTestInterval == interval
                    ? CustomIconWidget(
                        iconName: 'check',
                        color: theme.colorScheme.primary,
                        size: 5.w,
                      )
                    : null,
                onTap: () {
                  HapticFeedback.selectionClick();
                  Navigator.pop(context, interval);
                },
              ),
            ),

            SizedBox(height: 2.h),
          ],
        ),
      ),
    );

    if (selected != null && selected != autoTestInterval) {
      onAutoTestIntervalChanged(selected);

      // Enable auto-test if interval is not 'Off'
      if (selected != 'Off' && !autoTestEnabled) {
        onAutoTestEnabledChanged(true);
      }
      // Disable auto-test if interval is 'Off'
      if (selected == 'Off' && autoTestEnabled) {
        onAutoTestEnabledChanged(false);
      }
    }
  }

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
                    iconName: 'schedule',
                    color: theme.colorScheme.primary,
                    size: 5.w,
                  ),
                ),
                SizedBox(width: 3.w),
                Text(
                  'Automatic Testing',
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

          // Enable auto-test toggle
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Enable Auto-Testing',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 0.5.h),
                      Text(
                        autoTestEnabled
                            ? 'Automatically run speed tests'
                            : 'Manual testing only',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 3.w),
                Switch(
                  value: autoTestEnabled,
                  onChanged: (value) {
                    HapticFeedback.selectionClick();
                    onAutoTestEnabledChanged(value);

                    // Reset interval to 'Off' if disabled
                    if (!value && autoTestInterval != 'Off') {
                      onAutoTestIntervalChanged('Off');
                    }
                  },
                ),
              ],
            ),
          ),

          Divider(
            height: 1,
            thickness: 1,
            indent: 4.w,
            endIndent: 4.w,
            color: theme.colorScheme.outline.withValues(alpha: 0.1),
          ),

          // Test interval selector
          InkWell(
            onTap: autoTestEnabled ? () => _showIntervalPicker(context) : null,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Test Interval',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w500,
                            color: autoTestEnabled
                                ? theme.colorScheme.onSurface
                                : theme.colorScheme.onSurfaceVariant.withValues(
                                    alpha: 0.5,
                                  ),
                          ),
                        ),
                        SizedBox(height: 0.5.h),
                        Text(
                          autoTestInterval,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: autoTestEnabled
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurfaceVariant.withValues(
                                    alpha: 0.5,
                                  ),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 3.w),
                  CustomIconWidget(
                    iconName: 'chevron_right',
                    color: autoTestEnabled
                        ? theme.colorScheme.onSurfaceVariant
                        : theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.3,
                          ),
                    size: 5.w,
                  ),
                ],
              ),
            ),
          ),

          // Info message
          if (autoTestEnabled && autoTestInterval != 'Off')
            Container(
              margin: EdgeInsets.fromLTRB(4.w, 0, 4.w, 2.h),
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CustomIconWidget(
                    iconName: 'info',
                    color: theme.colorScheme.primary,
                    size: 4.w,
                  ),
                  SizedBox(width: 2.w),
                  Expanded(
                    child: Text(
                      'Automatic tests will run in the background. Notification permissions may be required.',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
