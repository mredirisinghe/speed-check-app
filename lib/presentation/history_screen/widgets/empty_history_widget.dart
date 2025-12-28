import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

/// Empty state widget displayed when no test history exists
class EmptyHistoryWidget extends StatelessWidget {
  final VoidCallback onRunTest;

  const EmptyHistoryWidget({super.key, required this.onRunTest});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(8.w),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CustomImageWidget(
              imageUrl:
                  'https://images.unsplash.com/photo-1551288049-bebda4e38f71?w=400&h=400&fit=crop',
              width: 50.w,
              height: 50.w,
              fit: BoxFit.contain,
              semanticLabel:
                  'Illustration of a speedometer gauge with colorful speed indicators showing network performance metrics',
            ),
            SizedBox(height: 4.h),
            Text(
              'No Test History',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 2.h),
            Text(
              'Run your first speed test to start tracking your internet performance over time',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 4.h),
            ElevatedButton.icon(
              onPressed: onRunTest,
              icon: CustomIconWidget(
                iconName: 'speed',
                size: 5.w,
                color: theme.colorScheme.onPrimary,
              ),
              label: const Text('Run Speed Test'),
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
