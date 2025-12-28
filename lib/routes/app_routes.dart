import 'package:flutter/material.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/settings_screen/settings_screen.dart';
import '../presentation/history_screen/history_screen.dart';
import '../presentation/test_results_detail_screen/test_results_detail_screen.dart';
import '../presentation/home_screen/home_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String splash = '/splash-screen';
  static const String settings = '/settings-screen';
  static const String history = '/history-screen';
  static const String testResultsDetail = '/test-results-detail-screen';
  static const String home = '/home-screen';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const HomeScreen(),
    splash: (context) => const SplashScreen(),
    settings: (context) => const SettingsScreen(),
    history: (context) => const HistoryScreen(),
    testResultsDetail: (context) => const TestResultsDetailScreen(),
    home: (context) => const HomeScreen(),
    // TODO: Add your other routes here
  };
}
