import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Custom speedometer widget for displaying speed test results
/// Implements circular gauge with color-coded performance zones
class SpeedometerWidget extends StatelessWidget {
  final double downloadSpeed;
  final double uploadSpeed;
  final int ping;
  final String unit;

  const SpeedometerWidget({
    super.key,
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.ping,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;
    final speedometerSize = math.min(size.width * 0.8, 300.0);

    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // Speedometer gauge
          SizedBox(
            width: speedometerSize,
            height: speedometerSize,
            child: CustomPaint(
              painter: _SpeedometerPainter(
                downloadSpeed: downloadSpeed,
                uploadSpeed: uploadSpeed,
                colorScheme: theme.colorScheme,
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      downloadSpeed.toStringAsFixed(1),
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: _getSpeedColor(downloadSpeed, theme),
                      ),
                    ),
                    Text(
                      unit,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Download',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          // Speed indicators
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildSpeedIndicator(
                context,
                'Upload',
                uploadSpeed,
                unit,
                CustomIconWidget(
                  iconName: 'upload',
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
              Container(width: 1, height: 40, color: theme.colorScheme.outline),
              _buildSpeedIndicator(
                context,
                'Ping',
                ping.toDouble(),
                'ms',
                CustomIconWidget(
                  iconName: 'network_ping',
                  color: theme.colorScheme.primary,
                  size: 20,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpeedIndicator(
    BuildContext context,
    String label,
    double value,
    String unit,
    Widget icon,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: [
        icon,
        const SizedBox(height: 8),
        Text(
          value.toStringAsFixed(label == 'Ping' ? 0 : 1),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: _getSpeedColor(value, theme),
          ),
        ),
        Text(
          unit,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Color _getSpeedColor(double speed, ThemeData theme) {
    if (speed >= 50) {
      return const Color(0xFF059669); // Success green
    } else if (speed >= 25) {
      return const Color(0xFFD97706); // Warning amber
    } else {
      return const Color(0xFFDC2626); // Error red
    }
  }
}

/// Custom painter for speedometer gauge
class _SpeedometerPainter extends CustomPainter {
  final double downloadSpeed;
  final double uploadSpeed;
  final ColorScheme colorScheme;

  _SpeedometerPainter({
    required this.downloadSpeed,
    required this.uploadSpeed,
    required this.colorScheme,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2 - 20;

    // Draw background arc
    final backgroundPaint = Paint()
      ..color = colorScheme.outline.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.75,
      math.pi * 1.5,
      false,
      backgroundPaint,
    );

    // Draw performance zones
    _drawPerformanceZones(canvas, center, radius);

    // Draw speed arc
    final speedPaint = Paint()
      ..color = _getSpeedColor(downloadSpeed)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 20
      ..strokeCap = StrokeCap.round;

    final sweepAngle = (downloadSpeed / 100) * math.pi * 1.5;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      math.pi * 0.75,
      sweepAngle,
      false,
      speedPaint,
    );
  }

  void _drawPerformanceZones(Canvas canvas, Offset center, double radius) {
    final zones = [
      {'start': 0.0, 'end': 0.25, 'color': const Color(0xFFDC2626)},
      {'start': 0.25, 'end': 0.5, 'color': const Color(0xFFD97706)},
      {'start': 0.5, 'end': 1.0, 'color': const Color(0xFF059669)},
    ];

    for (var zone in zones) {
      final paint = Paint()
        ..color = (zone['color'] as Color).withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 8;

      final startAngle =
          math.pi * 0.75 + (zone['start'] as double) * math.pi * 1.5;
      final sweepAngle =
          ((zone['end'] as double) - (zone['start'] as double)) * math.pi * 1.5;

      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius - 6),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  Color _getSpeedColor(double speed) {
    if (speed >= 50) {
      return const Color(0xFF059669);
    } else if (speed >= 25) {
      return const Color(0xFFD97706);
    } else {
      return const Color(0xFFDC2626);
    }
  }

  @override
  bool shouldRepaint(_SpeedometerPainter oldDelegate) {
    return oldDelegate.downloadSpeed != downloadSpeed ||
        oldDelegate.uploadSpeed != uploadSpeed;
  }
}
