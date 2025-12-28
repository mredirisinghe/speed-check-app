import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Metric card widget for displaying speed test metrics
/// Clean design with icon, value, and unit matching mockup
class MetricCardWidget extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final String icon;
  final Color color;
  final AnimationController controller;

  const MetricCardWidget({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        return Opacity(
          opacity: controller.value,
          child: Transform.scale(
            scale: 0.8 + (0.2 * controller.value),
            child: child,
          ),
        );
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.surfaceDark : Colors.white,
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.3)
                  : Colors.grey.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            // Icon
            Container(
              padding: EdgeInsets.all(2.5.w),
              decoration: BoxDecoration(
                color: (isDark ? AppTheme.accentCyanDark : AppTheme.accentCyan)
                    .withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: icon,
                color: isDark ? AppTheme.accentCyanDark : AppTheme.accentCyan,
                size: 24,
              ),
            ),
            SizedBox(height: 1.5.h),

            // Value
            Text(
              value,
              style: AppTheme.dataDisplayStyle(
                isLight: !isDark,
                fontSize: 24.sp,
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 0.5.h),

            // Title
            Text(
              title,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w500,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
