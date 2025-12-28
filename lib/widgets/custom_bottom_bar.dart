import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Custom bottom navigation bar widget for speed testing app
/// Implements thumb-optimized placement with three core navigation items
/// Provides haptic feedback and smooth transitions between screens
class CustomBottomBar extends StatelessWidget {
  /// Current selected index
  final int currentIndex;

  /// Callback when navigation item is tapped
  final Function(int) onTap;

  /// Optional custom background color
  final Color? backgroundColor;

  /// Optional custom selected item color
  final Color? selectedItemColor;

  /// Optional custom unselected item color
  final Color? unselectedItemColor;

  const CustomBottomBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    this.backgroundColor,
    this.selectedItemColor,
    this.unselectedItemColor,
  });

  /// Navigation items configuration
  /// Maps to: Home (Speed Test), History (Test Results), Settings (Configuration)
  static const List<_NavigationItem> _items = [
    _NavigationItem(
      icon: Icons.speed,
      activeIcon: Icons.speed,
      label: 'Speed Test',
      route: '/home-screen',
    ),
    _NavigationItem(
      icon: Icons.history,
      activeIcon: Icons.history,
      label: 'History',
      route: '/history-screen',
    ),
    _NavigationItem(
      icon: Icons.settings,
      activeIcon: Icons.settings,
      label: 'Settings',
      route: '/settings-screen',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(
              _items.length,
              (index) => _NavigationItemWidget(
                item: _items[index],
                isSelected: currentIndex == index,
                onTap: () => _handleTap(context, index),
                selectedColor: selectedItemColor ?? colorScheme.primary,
                unselectedColor:
                    unselectedItemColor ?? colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Handle navigation item tap with haptic feedback
  void _handleTap(BuildContext context, int index) {
    if (currentIndex != index) {
      // Provide haptic feedback for navigation change
      HapticFeedback.selectionClick();

      // Call the onTap callback
      onTap(index);

      // Navigate to the corresponding route
      Navigator.pushReplacementNamed(context, _items[index].route);
    }
  }
}

/// Navigation item data model
class _NavigationItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  final String route;

  const _NavigationItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.route,
  });
}

/// Individual navigation item widget with animation
class _NavigationItemWidget extends StatelessWidget {
  final _NavigationItem item;
  final bool isSelected;
  final VoidCallback onTap;
  final Color selectedColor;
  final Color unselectedColor;

  const _NavigationItemWidget({
    required this.item,
    required this.isSelected,
    required this.onTap,
    required this.selectedColor,
    required this.unselectedColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        splashColor: selectedColor.withValues(alpha: 0.1),
        highlightColor: selectedColor.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon with scale animation
              AnimatedScale(
                scale: isSelected ? 1.0 : 0.95,
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                child: Icon(
                  isSelected ? item.activeIcon : item.icon,
                  size: 24,
                  color: isSelected ? selectedColor : unselectedColor,
                ),
              ),
              const SizedBox(height: 4),
              // Label with opacity animation
              AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                style: theme.textTheme.labelMedium!.copyWith(
                  color: isSelected ? selectedColor : unselectedColor,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                ),
                child: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
