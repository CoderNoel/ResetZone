import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:resetzone/screens/home_screen.dart';
import 'package:resetzone/screens/stats_screen.dart';
import 'package:resetzone/screens/hobby_screen.dart';
import 'package:resetzone/screens/leaderboard_screen.dart';
import 'package:resetzone/screens/settings_screen.dart';
import 'package:resetzone/screens/onboarding_screen.dart';
import 'package:resetzone/services/app_usage_service.dart';
import 'package:resetzone/services/user_preferences_service.dart';
import 'package:resetzone/services/calendar_service.dart';
import 'package:resetzone/services/intervention_service.dart';
import 'package:resetzone/services/leaderboard_service.dart';
import 'package:resetzone/services/overlay_timeout_service.dart';
import 'package:resetzone/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  // Initialize UserPreferencesService before starting the app
  final userPrefs = UserPreferencesService();
  await userPrefs.initialize();

  runApp(MyApp(userPrefs: userPrefs));
}

class MyApp extends StatelessWidget {
  final UserPreferencesService userPrefs;

  const MyApp({super.key, required this.userPrefs});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AppUsageService()),
        ChangeNotifierProvider.value(value: userPrefs),
        ChangeNotifierProvider(create: (_) => CalendarService()),
        ChangeNotifierProvider(create: (_) => InterventionService()),
        ChangeNotifierProvider(create: (_) => LeaderboardService()),
        ChangeNotifierProvider(create: (_) => OverlayTimeoutService()),
      ],
      child: MaterialApp(
        title: 'ResetZone',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: AppStartup(userPrefs: userPrefs),
      ),
    );
  }
}

class AppStartup extends StatefulWidget {
  final UserPreferencesService userPrefs;

  const AppStartup({super.key, required this.userPrefs});

  @override
  State<AppStartup> createState() => _AppStartupState();
}

class _AppStartupState extends State<AppStartup> {
  bool? _showOnboarding;

  @override
  void initState() {
    super.initState();
    _checkOnboardingStatus();
  }

  void _checkOnboardingStatus() {
    // Wait for the preferences to be fully initialized
    if (!widget.userPrefs.isInitialized) {
      // If not initialized yet, wait and check again
      Future.delayed(const Duration(milliseconds: 100), () {
        if (mounted) {
          _checkOnboardingStatus();
        }
      });
      return;
    }

    final shouldShowOnboarding = widget.userPrefs.isFirstLaunch && 
        (widget.userPrefs.currentUser?.name.isEmpty ?? true);
    
    print('DEBUG: isFirstLaunch: ${widget.userPrefs.isFirstLaunch}');
    print('DEBUG: currentUser name: "${widget.userPrefs.currentUser?.name ?? 'null'}"');
    print('DEBUG: shouldShowOnboarding: $shouldShowOnboarding');
    
    setState(() {
      _showOnboarding = shouldShowOnboarding;
    });
  }

  void _onOnboardingComplete() {
    setState(() {
      _showOnboarding = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Show loading while determining onboarding status
    if (_showOnboarding == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'Loading...',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      );
    }
    
    if (_showOnboarding!) {
      return OnboardingScreen(onComplete: _onOnboardingComplete);
    } else {
      return const AppNavigation();
    }
  }
}

class AppNavigation extends StatefulWidget {
  const AppNavigation({super.key});

  @override
  State<AppNavigation> createState() => _AppNavigationState();
}

class _AppNavigationState extends State<AppNavigation> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const StatsScreen(),
    const LeaderboardScreen(),
    const HobbyScreen(),
    const SettingsScreen(),
  ];

  final List<NavigationDestination> _destinations = [
    const NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Home',
    ),
    const NavigationDestination(
      icon: Icon(Icons.bar_chart_outlined),
      selectedIcon: Icon(Icons.bar_chart),
      label: 'Stats',
    ),
    const NavigationDestination(
      icon: Icon(Icons.groups_outlined),
      selectedIcon: Icon(Icons.groups),
      label: 'Social',
    ),
    const NavigationDestination(
      icon: Icon(Icons.emoji_events_outlined),
      selectedIcon: Icon(Icons.emoji_events),
      label: 'Hobbies',
    ),
    const NavigationDestination(
      icon: Icon(Icons.settings_outlined),
      selectedIcon: Icon(Icons.settings),
      label: 'Settings',
    ),
  ];

  @override
  void initState() {
    super.initState();
    // Load timeout settings
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final userPrefs = Provider.of<UserPreferencesService>(
        context,
        listen: false,
      );
      final timeoutService = Provider.of<OverlayTimeoutService>(
        context,
        listen: false,
      );
      timeoutService.loadTimeoutSettings(userPrefs);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Monitor timeout status
    final timeoutService = Provider.of<OverlayTimeoutService>(context);

    if (timeoutService.isTimedOut && !timeoutService.isOverlayVisible) {
      // If timeout and overlay not shown yet, show overlay
      WidgetsBinding.instance.addPostFrameCallback((_) {
        timeoutService.showOverlay(context);
      });
    }

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: NavigationBar(
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        selectedIndex: _currentIndex,
        destinations: _destinations,
        elevation: 3,
        labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      ),
    );
  }
}
