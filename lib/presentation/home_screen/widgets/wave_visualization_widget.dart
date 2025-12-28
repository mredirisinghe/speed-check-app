import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../theme/app_theme.dart';

/// Wave visualization widget for displaying network activity
/// Animated wave pattern below metrics
class WaveVisualizationWidget extends StatefulWidget {
  final bool isActive;

  const WaveVisualizationWidget({super.key, required this.isActive});

  @override
  State<WaveVisualizationWidget> createState() =>
      _WaveVisualizationWidgetState();
}

class _WaveVisualizationWidgetState extends State<WaveVisualizationWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      height: 8.h,
      width: double.infinity,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: _WavePainter(
              animationValue: widget.isActive ? _controller.value : 0.0,
              color: isDark ? AppTheme.accentCyanDark : AppTheme.accentCyan,
              isDark: isDark,
            ),
          );
        },
      ),
    );
  }
}

/// Custom painter for wave visualization
class _WavePainter extends CustomPainter {
  final double animationValue;
  final Color color;
  final bool isDark;

  _WavePainter({
    required this.animationValue,
    required this.color,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;

    final path = Path();
    final waveHeight = size.height * 0.3;
    final waveLength = size.width / 2;

    // Draw multiple wave layers
    for (int i = 0; i < 3; i++) {
      final opacity = 0.3 - (i * 0.1);
      paint.color = color.withValues(alpha: opacity);

      path.reset();
      path.moveTo(0, size.height / 2);

      for (double x = 0; x <= size.width; x++) {
        final y =
            size.height / 2 +
            math.sin(
                  (x / waveLength * 2 * math.pi) +
                      (animationValue * 2 * math.pi) +
                      (i * math.pi / 3),
                ) *
                waveHeight;
        path.lineTo(x, y);
      }

      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) {
    return oldDelegate.animationValue != animationValue;
  }
}
