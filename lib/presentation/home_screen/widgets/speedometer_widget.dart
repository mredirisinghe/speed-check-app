import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

/// Speedometer widget with circular progress indicator
/// Displays current speed with cyan accent color matching mockup
class SpeedometerWidget extends StatelessWidget {
  final double currentSpeed;
  final double maxSpeed;
  final bool isTesting;
  final AnimationController controller;

  const SpeedometerWidget({
    super.key,
    required this.currentSpeed,
    required this.maxSpeed,
    required this.isTesting,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final size = 65.w;

    return Container(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? AppTheme.surfaceDark : Colors.grey.shade50,
            ),
          ),

          // Circular progress indicator
          AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              final animatedSpeed = currentSpeed * controller.value;
              final progress = (animatedSpeed / maxSpeed).clamp(0.0, 1.0);

              return SizedBox(
                width: size * 0.85,
                height: size * 0.85,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8.0,
                  backgroundColor: isDark
                      ? Colors.grey.shade800
                      : Colors.grey.shade200,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    isDark ? AppTheme.accentCyanDark : AppTheme.accentCyan,
                  ),
                ),
              );
            },
          ),

          // Speed display in center
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedBuilder(
                animation: controller,
                builder: (context, child) {
                  final displaySpeed = currentSpeed * controller.value;
                  return Text(
                    displaySpeed.toStringAsFixed(1),
                    style: AppTheme.dataDisplayStyle(
                      isLight: !isDark,
                      fontSize: 36.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  );
                },
              ),
              Text(
                'Mbps',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
