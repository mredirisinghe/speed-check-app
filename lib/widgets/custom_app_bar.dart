import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom app bar widget for speed testing app
/// Implements clean technical aesthetic with optional actions
/// Supports various configurations for different screen contexts
class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// App bar title text
  final String title;

  /// Optional subtitle text
  final String? subtitle;

  /// Show back button (auto-detected if not specified)
  final bool? showBackButton;

  /// Custom leading widget (overrides back button)
  final Widget? leading;

  /// Action widgets displayed on the right
  final List<Widget>? actions;

  /// Optional custom background color
  final Color? backgroundColor;

  /// Optional custom foreground color
  final Color? foregroundColor;

  /// Center the title
  final bool centerTitle;

  /// Show elevation shadow
  final bool showElevation;

  /// Custom elevation value
  final double? elevation;

  const CustomAppBar({
    super.key,
    required this.title,
    this.subtitle,
    this.showBackButton,
    this.leading,
    this.actions,
    this.backgroundColor,
    this.foregroundColor,
    this.centerTitle = false,
    this.showElevation = false,
    this.elevation,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bool canPop = Navigator.of(context).canPop();
    final bool shouldShowBack = showBackButton ?? canPop;

    return AppBar(
      backgroundColor: backgroundColor ?? colorScheme.surface,
      foregroundColor: foregroundColor ?? colorScheme.onSurface,
      elevation: showElevation ? (elevation ?? 0) : 0,
      centerTitle: centerTitle,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: theme.brightness == Brightness.light
            ? Brightness.dark
            : Brightness.light,
        statusBarBrightness: theme.brightness,
      ),
      leading: leading ?? (shouldShowBack ? _buildBackButton(context) : null),
      title: subtitle != null
          ? _buildTitleWithSubtitle(theme)
          : _buildTitle(theme),
      actions: actions != null ? _buildActions(context) : null,
    );
  }

  /// Build back button with haptic feedback
  Widget _buildBackButton(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        HapticFeedback.selectionClick();
        Navigator.of(context).pop();
      },
      tooltip: 'Back',
    );
  }

  /// Build simple title
  Widget _buildTitle(ThemeData theme) {
    return Text(title, style: theme.appBarTheme.titleTextStyle);
  }

  /// Build title with subtitle
  Widget _buildTitleWithSubtitle(ThemeData theme) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centerTitle
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.appBarTheme.titleTextStyle?.copyWith(
            fontSize: 18,
            height: 1.2,
          ),
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.2,
            ),
          ),
        ],
      ],
    );
  }

  /// Build action widgets with proper spacing
  List<Widget> _buildActions(BuildContext context) {
    return [...actions!, const SizedBox(width: 8)];
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

/// Pre-configured app bar variants for common use cases

/// Simple app bar with just a title
class CustomAppBarSimple extends CustomAppBar {
  const CustomAppBarSimple({
    super.key,
    required super.title,
    super.centerTitle = false,
  });
}

/// App bar with title and actions
class CustomAppBarWithActions extends CustomAppBar {
  const CustomAppBarWithActions({
    super.key,
    required super.title,
    required super.actions,
    super.centerTitle = false,
  });
}

/// App bar with title and subtitle
class CustomAppBarWithSubtitle extends CustomAppBar {
  const CustomAppBarWithSubtitle({
    super.key,
    required super.title,
    required super.subtitle,
    super.centerTitle = false,
  });
}

/// App bar for detail screens with back button
class CustomAppBarDetail extends CustomAppBar {
  const CustomAppBarDetail({
    super.key,
    required super.title,
    super.subtitle,
    super.actions,
    super.centerTitle = false,
  }) : super(showBackButton: true);
}

/// App bar for home screen without back button
class CustomAppBarHome extends CustomAppBar {
  const CustomAppBarHome({
    super.key,
    required super.title,
    super.actions,
    super.centerTitle = false,
  }) : super(showBackButton: false);
}
