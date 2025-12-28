import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/custom_app_bar.dart';
import '../../widgets/custom_bottom_bar.dart';
import './widgets/automatic_testing_section_widget.dart';
import './widgets/data_storage_section_widget.dart';
import './widgets/sharing_section_widget.dart';
import './widgets/units_display_section_widget.dart';

/// Settings Screen - Configuration options for speed test preferences
/// Provides grouped settings sections with platform-appropriate UI patterns
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Settings state variables
  bool _useMbps = true;
  bool _useCommaFormatting = true;
  bool _showChartGrid = true;
  bool _autoTestEnabled = false;
  String _autoTestInterval = 'Off';
  bool _shareAsImage = false;
  bool _enableSocialSharing = true;

  // Storage statistics
  int _testHistoryCount = 0;
  double _storageUsedMB = 0.0;

  bool _isLoading = true;
  int _currentBottomNavIndex = 2; // Settings tab

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  /// Load settings from SharedPreferences
  Future<void> _loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      setState(() {
        _useMbps = prefs.getBool('useMbps') ?? true;
        _useCommaFormatting = prefs.getBool('useCommaFormatting') ?? true;
        _showChartGrid = prefs.getBool('showChartGrid') ?? true;
        _autoTestEnabled = prefs.getBool('autoTestEnabled') ?? false;
        _autoTestInterval = prefs.getString('autoTestInterval') ?? 'Off';
        _shareAsImage = prefs.getBool('shareAsImage') ?? false;
        _enableSocialSharing = prefs.getBool('enableSocialSharing') ?? true;
        _testHistoryCount = prefs.getInt('testHistoryCount') ?? 0;
        _storageUsedMB = prefs.getDouble('storageUsedMB') ?? 0.0;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  /// Save individual setting to SharedPreferences
  Future<void> _saveSetting(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      if (value is bool) {
        await prefs.setBool(key, value);
      } else if (value is String) {
        await prefs.setString(key, value);
      } else if (value is int) {
        await prefs.setInt(key, value);
      } else if (value is double) {
        await prefs.setDouble(key, value);
      }

      // Show subtle feedback
      HapticFeedback.selectionClick();
    } catch (e) {
      _showErrorSnackBar('Failed to save setting');
    }
  }

  /// Handle clear history action
  Future<void> _handleClearHistory() async {
    final confirmed = await _showClearHistoryDialog();
    if (confirmed == true) {
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('testHistoryCount', 0);
        await prefs.setDouble('storageUsedMB', 0.0);

        setState(() {
          _testHistoryCount = 0;
          _storageUsedMB = 0.0;
        });

        HapticFeedback.mediumImpact();
        _showSuccessSnackBar('History cleared successfully');
      } catch (e) {
        _showErrorSnackBar('Failed to clear history');
      }
    }
  }

  /// Show confirmation dialog for clearing history
  Future<bool?> _showClearHistoryDialog() {
    final theme = Theme.of(context);

    return showModalBottomSheet<bool>(
      context: context,
      backgroundColor: theme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Handle bar
              Center(
                child: Container(
                  width: 10.w,
                  height: 0.5.h,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.onSurfaceVariant.withValues(
                      alpha: 0.3,
                    ),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              SizedBox(height: 3.h),

              // Warning icon
              Center(
                child: Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: CustomIconWidget(
                    iconName: 'warning',
                    color: theme.colorScheme.error,
                    size: 6.w,
                  ),
                ),
              ),
              SizedBox(height: 2.h),

              // Title
              Text(
                'Clear All History?',
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 1.h),

              // Description
              Text(
                'This will permanently delete all speed test results and cannot be undone.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 3.h),

              // Destructive action button
              ElevatedButton(
                onPressed: () {
                  HapticFeedback.mediumImpact();
                  Navigator.pop(context, true);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.error,
                  foregroundColor: theme.colorScheme.onError,
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                ),
                child: const Text('Clear History'),
              ),
              SizedBox(height: 1.h),

              // Cancel button
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 2.h),
                ),
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Show success message
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.primary,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  /// Show error message
  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: const CustomAppBarHome(title: 'Settings', centerTitle: false),
      body: _isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: theme.colorScheme.primary,
              ),
            )
          : SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Theme Section
                    _buildSectionHeader(context, 'Appearance'),
                    SizedBox(height: 1.h),
                    _buildThemeToggle(context, themeProvider),
                    SizedBox(height: 3.h),

                    // Units Display Section
                    _buildSectionHeader(context, 'Units Display'),
                    SizedBox(height: 1.h),
                    UnitsDisplaySectionWidget(
                      useMbps: _useMbps,
                      useCommaFormatting: _useCommaFormatting,
                      showChartGrid: _showChartGrid,
                      onUseMbpsChanged: (value) {
                        setState(() => _useMbps = value);
                        _saveSetting('useMbps', value);
                      },
                      onUseCommaFormattingChanged: (value) {
                        setState(() => _useCommaFormatting = value);
                        _saveSetting('useCommaFormatting', value);
                      },
                      onShowChartGridChanged: (value) {
                        setState(() => _showChartGrid = value);
                        _saveSetting('showChartGrid', value);
                      },
                    ),
                    SizedBox(height: 3.h),

                    // Automatic Testing Section
                    _buildSectionHeader(context, 'Automatic Testing'),
                    SizedBox(height: 1.h),
                    AutomaticTestingSectionWidget(
                      autoTestEnabled: _autoTestEnabled,
                      autoTestInterval: _autoTestInterval,
                      onAutoTestEnabledChanged: (value) {
                        setState(() => _autoTestEnabled = value);
                        _saveSetting('autoTestEnabled', value);
                      },
                      onAutoTestIntervalChanged: (value) {
                        setState(() => _autoTestInterval = value);
                        _saveSetting('autoTestInterval', value);
                      },
                    ),
                    SizedBox(height: 3.h),

                    // Data & Storage Section
                    _buildSectionHeader(context, 'Data & Storage'),
                    SizedBox(height: 1.h),
                    DataStorageSectionWidget(
                      testHistoryCount: _testHistoryCount,
                      storageUsedMB: _storageUsedMB,
                      onClearHistory: _handleClearHistory,
                      onExportData: () {
                        HapticFeedback.selectionClick();
                        _showSuccessSnackBar('Export feature coming soon');
                      },
                    ),
                    SizedBox(height: 3.h),

                    // Sharing Section
                    _buildSectionHeader(context, 'Sharing'),
                    SizedBox(height: 1.h),
                    SharingSectionWidget(
                      shareAsImage: _shareAsImage,
                      enableSocialSharing: _enableSocialSharing,
                      onShareAsImageChanged: (value) {
                        setState(() => _shareAsImage = value);
                        _saveSetting('shareAsImage', value);
                      },
                      onEnableSocialSharingChanged: (value) {
                        setState(() => _enableSocialSharing = value);
                        _saveSetting('enableSocialSharing', value);
                      },
                    ),
                    SizedBox(height: 3.h),

                    // App version info
                    Center(
                      child: Text(
                        'SpeedCheck v1.0.0',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant.withValues(
                            alpha: 0.6,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: CustomBottomBar(
        currentIndex: _currentBottomNavIndex,
        onTap: (index) {
          setState(() => _currentBottomNavIndex = index);
          HapticFeedback.selectionClick();

          switch (index) {
            case 0:
              Navigator.pushNamed(context, AppRoutes.home);
              break;
            case 1:
              Navigator.pushNamed(context, AppRoutes.history);
              break;
            case 2:
              break;
          }
        },
      ),
    );
  }

  /// Build section header
  Widget _buildSectionHeader(BuildContext context, String title) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(left: 2.w, bottom: 1.h),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.primary,
        ),
      ),
    );
  }

  /// Build theme toggle widget
  Widget _buildThemeToggle(BuildContext context, ThemeProvider themeProvider) {
    final theme = Theme.of(context);
    final isDark = themeProvider.isDarkMode;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.outline, width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(2.w),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: CustomIconWidget(
              iconName: isDark ? 'dark_mode' : 'light_mode',
              color: theme.colorScheme.primary,
              size: 24,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Theme',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  isDark ? 'Dark Mode' : 'Light Mode',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: isDark,
            onChanged: (value) {
              HapticFeedback.selectionClick();
              themeProvider.toggleTheme();
            },
            activeThumbColor: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }
}
