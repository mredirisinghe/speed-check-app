import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_export.dart';
import '../../widgets/custom_icon_widget.dart';

/// Splash Screen - Branded app launch experience with initialization
/// Displays app logo with pulse animation while loading speed test services
/// Handles network connectivity check and navigation to appropriate screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  bool _isInitializing = true;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _initializeApp();
  }

  /// Setup pulse animation for logo
  void _setupAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _pulseController.repeat(reverse: true);
  }

  /// Initialize app services and check connectivity
  Future<void> _initializeApp() async {
    try {
      // Simulate initialization tasks
      await Future.wait([
        _checkNetworkConnectivity(),
        _loadSpeedTestConfig(),
        _prepareLocalDatabase(),
        _validateUserPreferences(),
        Future.delayed(const Duration(seconds: 2)),
      ]);

      if (mounted) {
        _navigateToNextScreen();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'Initialization failed. Retrying...';
        });
        await Future.delayed(const Duration(seconds: 3));
        _initializeApp();
      }
    }
  }

  /// Check network connectivity
  Future<void> _checkNetworkConnectivity() async {
    await Future.delayed(const Duration(milliseconds: 500));
    // Network check logic would go here
  }

  /// Load speed test API configurations
  Future<void> _loadSpeedTestConfig() async {
    await Future.delayed(const Duration(milliseconds: 300));
    // API config loading logic would go here
  }

  /// Prepare local database
  Future<void> _prepareLocalDatabase() async {
    await Future.delayed(const Duration(milliseconds: 400));
    // Database preparation logic would go here
  }

  /// Validate stored user preferences
  Future<void> _validateUserPreferences() async {
    await Future.delayed(const Duration(milliseconds: 200));
    // Preferences validation logic would go here
  }

  /// Navigate to appropriate screen based on user state
  void _navigateToNextScreen() {
    // Check if user has existing history (mock check)
    final bool hasHistory = false; // This would check actual stored data

    if (hasHistory) {
      Navigator.pushReplacementNamed(context, '/home-screen');
    } else {
      // First-time user - show home screen with onboarding overlay
      Navigator.pushReplacementNamed(context, '/home-screen');
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    // Set system UI overlay style
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return Scaffold(
      body: Container(
        width: size.width,
        height: size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF1E3A8A), // Dark blue
              theme.colorScheme.primary, // Brand primary
              const Color(0xFF3B82F6), // Bright accent
            ],
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 2),
              _buildLogo(theme),
              const SizedBox(height: 24),
              _buildAppName(theme),
              const Spacer(flex: 2),
              _buildLoadingIndicator(theme),
              const SizedBox(height: 16),
              _buildStatusText(theme),
              const SizedBox(height: 48),
            ],
          ),
        ),
      ),
    );
  }

  /// Build animated logo with pulse effect
  Widget _buildLogo(ThemeData theme) {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.3),
                  blurRadius: 30,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'speed',
                size: 64,
                color: Colors.white,
              ),
            ),
          ),
        );
      },
    );
  }

  /// Build app name text
  Widget _buildAppName(ThemeData theme) {
    return Column(
      children: [
        Text(
          'SpeedCheck',
          style: theme.textTheme.headlineLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.2,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Network Speed Testing',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white.withValues(alpha: 0.9),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  /// Build loading indicator
  Widget _buildLoadingIndicator(ThemeData theme) {
    return _hasError
        ? CustomIconWidget(
            iconName: 'error_outline',
            size: 32,
            color: Colors.white.withValues(alpha: 0.9),
          )
        : SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                Colors.white.withValues(alpha: 0.9),
              ),
            ),
          );
  }

  /// Build status text
  Widget _buildStatusText(ThemeData theme) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Text(
        _hasError ? _errorMessage : 'Initializing speed test services...',
        key: ValueKey<String>(_hasError ? _errorMessage : 'initializing'),
        style: theme.textTheme.bodySmall?.copyWith(
          color: Colors.white.withValues(alpha: 0.8),
          letterSpacing: 0.3,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
