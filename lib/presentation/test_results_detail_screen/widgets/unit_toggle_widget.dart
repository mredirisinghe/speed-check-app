import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Widget for toggling between Mbps and Kbps units
class UnitToggleWidget extends StatelessWidget {
  final String currentUnit;
  final Function(String) onUnitChanged;

  const UnitToggleWidget({
    super.key,
    required this.currentUnit,
    required this.onUnitChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(context, 'Mbps'),
          const SizedBox(width: 4),
          _buildToggleButton(context, 'Kbps'),
        ],
      ),
    );
  }

  Widget _buildToggleButton(BuildContext context, String unit) {
    final theme = Theme.of(context);
    final isSelected = currentUnit == unit;

    return InkWell(
      onTap: () {
        HapticFeedback.selectionClick();
        onUnitChanged(unit);
      },
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          unit,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: isSelected
                ? theme.colorScheme.onPrimary
                : theme.colorScheme.onSurfaceVariant,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}
