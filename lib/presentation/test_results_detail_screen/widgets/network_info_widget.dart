import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_export.dart';
import '../../../widgets/custom_icon_widget.dart';

/// Widget displaying network information with copy functionality
class NetworkInfoWidget extends StatelessWidget {
  final String serverLocation;
  final String ipAddress;
  final String connectionType;
  final String signalStrength;
  final String isp;

  const NetworkInfoWidget({
    super.key,
    required this.serverLocation,
    required this.ipAddress,
    required this.connectionType,
    required this.signalStrength,
    required this.isp,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Network Information',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          _buildInfoRow(
            context,
            'Connection Type',
            connectionType,
            CustomIconWidget(
              iconName: connectionType.contains('WiFi')
                  ? 'wifi'
                  : 'signal_cellular_alt',
              color: theme.colorScheme.primary,
              size: 20,
            ),
            false,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            context,
            'Signal Strength',
            signalStrength,
            CustomIconWidget(
              iconName: 'signal_cellular_4_bar',
              color: theme.colorScheme.primary,
              size: 20,
            ),
            false,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            context,
            'ISP',
            isp,
            CustomIconWidget(
              iconName: 'business',
              color: theme.colorScheme.primary,
              size: 20,
            ),
            false,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            context,
            'Server Location',
            serverLocation,
            CustomIconWidget(
              iconName: 'location_on',
              color: theme.colorScheme.primary,
              size: 20,
            ),
            true,
          ),
          const SizedBox(height: 12),
          _buildInfoRow(
            context,
            'IP Address',
            ipAddress,
            CustomIconWidget(
              iconName: 'dns',
              color: theme.colorScheme.primary,
              size: 20,
            ),
            true,
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    BuildContext context,
    String label,
    String value,
    Widget icon,
    bool showCopy,
  ) {
    final theme = Theme.of(context);

    return Row(
      children: [
        icon,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        if (showCopy)
          IconButton(
            icon: CustomIconWidget(
              iconName: 'content_copy',
              color: theme.colorScheme.onSurfaceVariant,
              size: 20,
            ),
            onPressed: () => _copyToClipboard(context, value),
            tooltip: 'Copy',
          ),
      ],
    );
  }

  void _copyToClipboard(BuildContext context, String text) {
    Clipboard.setData(ClipboardData(text: text));
    HapticFeedback.selectionClick();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Copied to clipboard: $text'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
