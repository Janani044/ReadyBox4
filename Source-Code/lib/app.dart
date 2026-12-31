import 'package:material_ui/material_ui.dart';

import 'screens/calculator_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

class RainWaterApp extends StatefulWidget {
  const RainWaterApp({super.key});

  @override
  State<RainWaterApp> createState() => _RainWaterAppState();
}

class _RainWaterAppState extends State<RainWaterApp> {
  final ThemeMode _themeMode = ThemeMode.light;
  int _selectedIndex = 0;
  bool _showSplash = true;
  bool _showOnboarding = true;
  bool _isAuthenticated = false;

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      DashboardScreen(
        onCalculate: () => setState(() => _selectedIndex = 1),
        onNavigateTab: (index) => setState(() => _selectedIndex = index),
      ),
      const CalculatorScreen(),
      const HistoryScreen(),
      const GuideScreen(),
    ];

    final Widget activeScreen;
    if (_showSplash) {
      activeScreen = SplashScreen(
        key: const ValueKey('splash_screen'),
        onFinished: () => setState(() => _showSplash = false),
      );
    } else if (_showOnboarding) {
      activeScreen = OnboardingScreen(
        key: const ValueKey('onboarding_screen'),
        onFinished: () => setState(() => _showOnboarding = false),
      );
    } else if (_isAuthenticated) {
      activeScreen = Scaffold(
        key: const ValueKey('app_shell'),
        body: IndexedStack(index: _selectedIndex, children: destinations),
        bottomNavigationBar: NavigationBar(
          backgroundColor: AppTheme.white,
          indicatorColor: AppTheme.teal.withValues(alpha: 0.16),
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) =>
              setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.calculate_outlined),
              selectedIcon: Icon(Icons.calculate),
              label: 'Calculate',
            ),
            NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history),
              label: 'History',
            ),
            NavigationDestination(
              icon: Icon(Icons.menu_book_outlined),
              selectedIcon: Icon(Icons.menu_book),
              label: 'Guide',
            ),
          ],
        ),
      );
    } else {
      activeScreen = LoginScreen(
        key: const ValueKey('login_screen'),
        onLoginSuccess: () => setState(() => _isAuthenticated = true),
      );
    }

    return MaterialApp(
      title: 'ReadyBox',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 450),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: activeScreen,
      ),
    );
  }
}
