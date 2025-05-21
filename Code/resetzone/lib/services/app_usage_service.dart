import 'dart:async';
import 'dart:math';
// import 'package:app_usage/app_usage.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import '../models/app_usage_data.dart';

class AppUsageService extends ChangeNotifier {
  // Sample app usage data
  List<AppUsageData> _todayUsage = [
    AppUsageData(
      appName: 'Instagram',
      packageName: 'com.instagram.android',
      usageTimeInMillis: 3600000, // 1 hour
      appIconUrl: 'assets/images/instagram.png',
      date: DateTime.now(),
      isSocialMedia: true,
    ),
    AppUsageData(
      appName: 'TikTok',
      packageName: 'com.zhiliaoapp.musically',
      usageTimeInMillis: 2700000, // 45 minutes
      appIconUrl: 'assets/images/tiktok.png',
      date: DateTime.now(),
      isSocialMedia: true,
    ),
    AppUsageData(
      appName: 'WhatsApp',
      packageName: 'com.whatsapp',
      usageTimeInMillis: 1800000, // 30 minutes
      appIconUrl: 'assets/images/whatsapp.png',
      date: DateTime.now(),
      isSocialMedia: true,
    ),
    AppUsageData(
      appName: 'YouTube',
      packageName: 'com.google.android.youtube',
      usageTimeInMillis: 4500000, // 1 hour 15 minutes
      appIconUrl: 'assets/images/youtube.png',
      date: DateTime.now(),
      isSocialMedia: true,
    ),
    AppUsageData(
      appName: 'Gmail',
      packageName: 'com.google.android.gm',
      usageTimeInMillis: 900000, // 15 minutes
      appIconUrl: 'assets/images/gmail.png',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'Chrome',
      packageName: 'com.android.chrome',
      usageTimeInMillis: 1200000, // 20 minutes
      appIconUrl: 'assets/images/chrome.png',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'Spotify',
      packageName: 'com.spotify.music',
      usageTimeInMillis: 3000000, // 50 minutes
      appIconUrl: 'assets/images/spotify.png',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'Maps',
      packageName: 'com.google.android.apps.maps',
      usageTimeInMillis: 600000, // 10 minutes
      appIconUrl: 'assets/images/maps.png',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
  ];

  List<AppUsageData> _weekUsage = [];
  final Map<String, String> _socialMediaApps = {
    'com.instagram.android': 'Instagram',
    'com.facebook.katana': 'Facebook',
    'com.zhiliaoapp.musically': 'TikTok',
    'com.twitter.android': 'Twitter',
    'com.snapchat.android': 'Snapchat',
    'com.linkedin.android': 'LinkedIn',
    'com.pinterest': 'Pinterest',
    'com.whatsapp': 'WhatsApp',
    'org.telegram.messenger': 'Telegram',
    'com.discord': 'Discord',
  };

  // Getters
  List<AppUsageData> get todayUsage => _todayUsage;
  List<AppUsageData> get weekUsage => _weekUsage;

  List<AppUsageData> get socialMediaUsage => 
      _todayUsage.where((app) => app.isSocialMedia).toList();

  // Calculate total usage in minutes
  int get totalUsageMinutesToday {
    int totalMillis = _todayUsage.fold(
      0, 
      (sum, app) => sum + app.usageTimeInMillis
    );
    return (totalMillis / (1000 * 60)).round();
  }

  // Calculate social media usage in minutes
  int get socialMediaUsageMinutesToday {
    int totalMillis = _todayUsage
        .where((app) => app.isSocialMedia)
        .fold(0, (sum, app) => sum + app.usageTimeInMillis);
    return (totalMillis / (1000 * 60)).round();
  }

  // Sample weekly usage data
  List<Map<String, dynamic>> getWeeklyUsage() {
    final now = DateTime.now();
    final random = Random();
    
    return List.generate(7, (index) {
      final day = now.subtract(Duration(days: 6 - index));
      final usage = 60 + random.nextInt(180); // Between 1-4 hours in minutes
      
      return {
        'date': day,
        'minutes': usage,
      };
    });
  }

  Timer? _refreshTimer;

  AppUsageService() {
    _generateWeeklyData();
    // Start simulated real-time updates
    startSimulatedTracking();
  }

  // Simulate real-time tracking with mock data
  void startSimulatedTracking() {
    // Update usage data every 30 seconds to simulate real-time tracking
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      final random = Random();
      
      // Simulate usage increases for random apps
      for (int i = 0; i < 2; i++) {
        final appIndex = random.nextInt(_todayUsage.length);
        // Add between 1-5 minutes of usage
        final additionalUsage = (random.nextInt(5) + 1) * 60 * 1000;
        _todayUsage[appIndex] = AppUsageData(
          appName: _todayUsage[appIndex].appName,
          packageName: _todayUsage[appIndex].packageName,
          usageTimeInMillis: _todayUsage[appIndex].usageTimeInMillis + additionalUsage,
          appIconUrl: _todayUsage[appIndex].appIconUrl,
          date: DateTime.now(),
          isSocialMedia: _todayUsage[appIndex].isSocialMedia,
        );
      }
      
      // Sort by usage time (descending)
      _todayUsage.sort((a, b) => b.usageTimeInMillis.compareTo(a.usageTimeInMillis));
      
      // Notify listeners to update UI
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _generateWeeklyData() {
    final now = DateTime.now();
    final random = Random();
    final weekList = <AppUsageData>[];

    // Generate past week data for each app in _todayUsage
    for (var app in _todayUsage) {
      for (int i = 1; i <= 7; i++) {
        final pastDate = now.subtract(Duration(days: i));
        
        // Vary usage randomly but consistent with app patterns
        final baseUsage = app.usageTimeInMillis ~/ 1000;
        final variation = (random.nextDouble() * 0.5) - 0.25; // -25% to +25%
        final pastUsageTime = (baseUsage * (1 + variation)).toInt() * 1000;
        
        weekList.add(AppUsageData(
          appName: app.appName,
          packageName: app.packageName,
          usageTimeInMillis: pastUsageTime,
          appIconUrl: app.appIconUrl,
          date: pastDate,
          isSocialMedia: app.isSocialMedia,
        ));
      }
    }
    
    _weekUsage = weekList;
    notifyListeners();
  }

  // This method would be replaced with actual app usage data in a real app
  Future<void> fetchUsageData() async {
    // In a real implementation, this would use the app_usage package
    // for Android or other platform-specific APIs for iOS
    
    // For demo purposes, we're using mock data
    generateMockUsageData();
    notifyListeners();
  }

  // Modified method to avoid using actual app_usage package
  Future<void> getUsageStats(DateTime startDate, DateTime endDate) async {
    try {
      // Using mock data instead of actual app_usage
      generateMockUsageData();
      notifyListeners();
    } catch (e) {
      // Handle any errors
      print("Error getting app usage statistics: $e");
    }
  }
  
  // Method to be called when _fetchRealUsageData would have been called
  Future<void> _fetchMockUsageData() async {
    // Using mock data only
    generateMockUsageData();
    notifyListeners();
  }

  // Generate realistic mock app usage data
  void generateMockUsageData() {
    final random = Random();
    final DateTime now = DateTime.now();
    final List<AppUsageData> todayList = [];
    final List<AppUsageData> weekList = [];

    // Create mock data for social media apps
    _socialMediaApps.forEach((packageName, appName) {
      // Random usage time between 5 minutes and 2 hours
      final usageTime = (random.nextInt(115) + 5) * 60 * 1000; // in milliseconds
      
      todayList.add(AppUsageData(
        appName: appName,
        packageName: packageName,
        usageTimeInMillis: usageTime,
        appIconUrl: 'assets/images/$packageName.png',
        date: now,
        isSocialMedia: true,
      ));
      
      // Add past week data (7 entries per app)
      for (int i = 1; i <= 7; i++) {
        final pastDate = now.subtract(Duration(days: i));
        final pastUsageTime = (random.nextInt(115) + 5) * 60 * 1000;
        
        weekList.add(AppUsageData(
          appName: appName,
          packageName: packageName,
          usageTimeInMillis: pastUsageTime,
          appIconUrl: 'assets/images/$packageName.png',
          date: pastDate,
          isSocialMedia: true,
        ));
      }
    });

    // Add some non-social media apps
    final otherApps = {
      'com.google.android.youtube': 'YouTube',
      'com.android.chrome': 'Chrome',
      'com.spotify.music': 'Spotify',
      'com.netflix.mediaclient': 'Netflix',
      'com.amazon.mShop.android': 'Amazon',
    };
    
    otherApps.forEach((packageName, appName) {
      final usageTime = (random.nextInt(45) + 5) * 60 * 1000;
      
      todayList.add(AppUsageData(
        appName: appName,
        packageName: packageName,
        usageTimeInMillis: usageTime,
        appIconUrl: 'assets/images/$packageName.png',
        date: now,
        isSocialMedia: false,
      ));
      
      for (int i = 1; i <= 7; i++) {
        final pastDate = now.subtract(Duration(days: i));
        final pastUsageTime = (random.nextInt(45) + 5) * 60 * 1000;
        
        weekList.add(AppUsageData(
          appName: appName,
          packageName: packageName,
          usageTimeInMillis: pastUsageTime,
          appIconUrl: 'assets/images/$packageName.png',
          date: pastDate,
          isSocialMedia: false,
        ));
      }
    });
    
    // Sort by usage time (descending)
    todayList.sort((a, b) => b.usageTimeInMillis.compareTo(a.usageTimeInMillis));
    weekList.sort((a, b) => b.usageTimeInMillis.compareTo(a.usageTimeInMillis));

    _todayUsage = todayList;
    _weekUsage = weekList;
  }

  // Method to get app usage for a specific date
  List<AppUsageData> getUsageForDate(DateTime date) {
    final filtered = _weekUsage.where((app) {
      return app.date.year == date.year &&
          app.date.month == date.month &&
          app.date.day == date.day;
    }).toList();
    
    return filtered.isEmpty ? _todayUsage : filtered;
  }

  // Method to get only social media usage for a specific date
  List<AppUsageData> getSocialMediaUsageForDate(DateTime date) {
    return getUsageForDate(date)
        .where((app) => _socialMediaApps.containsKey(app.packageName))
        .toList();
  }

  // Method to get total usage time for a specific date in minutes
  int getTotalUsageMinutesForDate(DateTime date) {
    final usageData = getUsageForDate(date);
    final totalMillis = usageData.fold(
        0, (sum, app) => sum + app.usageTimeInMillis);
    return (totalMillis / (1000 * 60)).round();
  }

  // Method to get total social media usage time for a specific date in minutes
  int getSocialMediaMinutesForDate(DateTime date) {
    final usageData = getSocialMediaUsageForDate(date);
    final totalMillis = usageData.fold(
        0, (sum, app) => sum + app.usageTimeInMillis);
    return (totalMillis / (1000 * 60)).round();
  }

  // Real implementation would use this to fetch actual usage
  Future<void> getActualUsageData(BuildContext? context) async {
    try {
      // Since we don't have access to the app_usage package, we'll use mock data
      // For all platforms, fall back to mock data
      generateMockUsageData();
    } catch (e) {
      print('Failed to get app usage: $e');
      // Fall back to mock data
      generateMockUsageData();
    }
  }
} 