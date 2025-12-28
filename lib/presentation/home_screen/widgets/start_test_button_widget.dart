import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

/// Start/Stop test button widget with cyan accent color
/// Large button design matching mockup
class StartTestButtonWidget extends StatelessWidget {
  final bool isTesting;
  final VoidCallback onPressed;

  const StartTestButtonWidget({
    super.key,
    required this.isTesting,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: 80.w,
      height: 7.h,
      constraints: BoxConstraints(minHeight: 60, maxWidth: 320),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isTesting
              ? AppTheme.errorLight
              : (isDark ? AppTheme.accentCyanDark : AppTheme.accentCyan),
          foregroundColor: Colors.white,
          minimumSize: Size(80.w, 7.h),
          padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 2.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(35.0),
          ),
          elevation: 0,
        ),
        child: Text(
          isTesting ? 'STOP' : 'START',
          style: theme.textTheme.labelLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 18.sp,
            letterSpacing: 2.0,
          ),
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
