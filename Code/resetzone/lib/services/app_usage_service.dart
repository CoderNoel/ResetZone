import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/app_usage_data.dart';
import 'package:usage_stats/usage_stats.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:android_intent_plus/android_intent.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Data Mode enum to control whether we use real or sample data
enum DataMode {
  realData, // Use actual usage data from the device
  sampleData, // Use pre-generated sample data
}

class AppUsageService extends ChangeNotifier {
  // Realistic sample app usage data for focused students during exam prep
  List<AppUsageData> _todayUsage = [
    // Educational and productivity apps (higher usage during exam prep)
    AppUsageData(
      appName: 'Notion',
      packageName: 'notion.id',
      usageTimeInMillis: 3600000, // 1 hour - note-taking and organization
      appIconUrl: 'notion',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'Google Docs',
      packageName: 'com.google.android.apps.docs.editors.docs',
      usageTimeInMillis: 2700000, // 45 minutes - study documents
      appIconUrl: 'google_docs',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'Khan Academy',
      packageName: 'org.khanacademy.android',
      usageTimeInMillis: 1800000, // 30 minutes - learning videos
      appIconUrl: 'khan_academy',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'Quizlet',
      packageName: 'com.quizlet.quizletandroid',
      usageTimeInMillis: 1500000, // 25 minutes - flashcards and study
      appIconUrl: 'quizlet',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'Spotify',
      packageName: 'com.spotify.music',
      usageTimeInMillis: 2400000, // 40 minutes - study music/focus playlists
      appIconUrl: 'spotify',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'Forest',
      packageName: 'cc.forestapp',
      usageTimeInMillis: 1200000, // 20 minutes - focus timer app
      appIconUrl: 'forest',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    // Communication apps (moderate usage)
    AppUsageData(
      appName: 'Gmail',
      packageName: 'com.google.android.gm',
      usageTimeInMillis: 900000, // 15 minutes - checking important emails
      appIconUrl: 'gmail',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'WhatsApp',
      packageName: 'com.whatsapp',
      usageTimeInMillis: 1200000, // 20 minutes - study group coordination
      appIconUrl: 'whatsapp',
      date: DateTime.now(),
      isSocialMedia: true,
    ),
    // Limited social media (realistic for focused students)
    AppUsageData(
      appName: 'Instagram',
      packageName: 'com.instagram.android',
      usageTimeInMillis: 1200000, // 20 minutes - reduced from 1 hour
      appIconUrl: 'instagram',
      date: DateTime.now(),
      isSocialMedia: true,
    ),
    AppUsageData(
      appName: 'YouTube',
      packageName: 'com.google.android.youtube',
      usageTimeInMillis: 1800000, // 30 minutes - educational videos
      appIconUrl: 'youtube',
      date: DateTime.now(),
      isSocialMedia: true,
    ),
    // Utility apps
    AppUsageData(
      appName: 'Chrome',
      packageName: 'com.android.chrome',
      usageTimeInMillis: 900000, // 15 minutes - research and quick searches
      appIconUrl: 'chrome',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
    AppUsageData(
      appName: 'Maps',
      packageName: 'com.google.android.apps.maps',
      usageTimeInMillis: 300000, // 5 minutes - getting to library/study spots
      appIconUrl: 'maps',
      date: DateTime.now(),
      isSocialMedia: false,
    ),
  ];

  List<AppUsageData> _weekUsage = [];

  // Social media and communication apps to track
  final Map<String, String> _socialMediaApps = {
    'com.instagram.android': 'Instagram',
    'com.zhiliaoapp.musically': 'TikTok',
    'com.snapchat.android': 'Snapchat',
    'com.whatsapp': 'WhatsApp',
    'org.telegram.messenger': 'Telegram',
    'com.discord': 'Discord',
    'com.google.android.youtube': 'YouTube',
    'com.reddit.frontpage': 'Reddit',
    'com.tencent.mm': 'WeChat',
    'jp.naver.line.android': 'Line',
    'com.ss.android.ugc.trill': 'TikTok',
    'com.facebook.orca': 'Messenger',
    'com.viber.voip': 'Viber',
    'kik.android': 'Kik',
    'com.tumblr': 'Tumblr',
    'tv.twitch.android.app': 'Twitch',
    'com.clubhouse.app': 'Clubhouse',
    'com.vkontakte.android': 'VK',
  };

  // Samsung-specific packages to track
  final Map<String, String> _samsungApps = {
    'com.sec.android.app.samsungapps': 'Galaxy Store',
    'com.samsung.android.themestore': 'Galaxy Themes',
    'com.samsung.android.game.gamehome': 'Game Launcher',
    'com.samsung.android.oneconnect': 'SmartThings',
    'com.samsung.android.app.contacts': 'Contacts',
    'com.samsung.android.dialer': 'Phone',
    'com.samsung.android.messaging': 'Messages',
    'com.samsung.android.email.provider': 'Email',
    'com.samsung.android.calendar': 'Calendar',
    'com.samsung.android.app.notes': 'Notes',
    'com.samsung.android.wellbeing': 'Digital Wellbeing',
    'com.samsung.android.forest': 'Digital Wellbeing',
    'com.samsung.android.app.routines': 'Routines',
    'com.samsung.android.bixby.agent': 'Bixby',
    'com.samsung.android.app.galaxyfinder': 'Galaxy Finder',
    'com.samsung.android.app.camera.sticker.facearavatar.preload': 'AR Avatar',
    'com.samsung.android.honeyboard': 'Samsung Keyboard',
    'com.samsung.android.app.cocktailbarservice': 'Edge Panels',
    'com.sec.android.app.shealth': 'Samsung Health',
    'com.samsung.android.rubin.app': 'Samsung Members',
    'com.samsung.android.service.health': 'Samsung Health Service',
    'com.samsung.android.app.watchmanager': 'Galaxy Wearable',
    'com.samsung.android.galaxy': 'Galaxy S25',
    'com.samsung.android.app.social': 'Samsung Social',
    'com.samsung.android.sm.devicesecurity': 'Device Security',
    'com.samsung.android.app.dressroom': 'Galaxy Theme Service',
    'com.samsung.android.mdx': 'Media and Devices',
    'com.samsung.android.mdecservice': 'Call & Message Continuity',
  };

  // Map to store installed app names (populated dynamically)
  final Map<String, String> _installedAppNames = {};

  // Getters
  List<AppUsageData> get todayUsage => _todayUsage;
  List<AppUsageData> get weekUsage => _weekUsage;

  List<AppUsageData> get socialMediaUsage =>
      _todayUsage.where((app) => app.isSocialMedia).toList();

  // Calculate total usage in minutes
  int get totalUsageMinutesToday {
    int totalMillis = _todayUsage.fold(
      0,
      (sum, app) => sum + app.usageTimeInMillis,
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

  Timer? _refreshTimer;
  Timer? _backgroundSyncTimer; // New timer for background sync
  bool _hasPermission = false;
  bool _isSamsungDevice = false;
  bool _isS25Ultra = false;

  // Data mode control
  DataMode _dataMode = DataMode.realData; // Default to real data mode

  // Getter for current data mode
  DataMode get dataMode => _dataMode;

  // Check if using real data
  bool get isUsingRealData => _dataMode == DataMode.realData;

  AppUsageService() {
    // Initialize with mock data until we get real data
    _generateWeeklyData();

    // Load saved data mode preference
    _loadDataModePreference();

    // Request usage stats permission and start tracking
    _initializeRealTimeTracking();
  }

  // Load saved data mode preference
  Future<void> _loadDataModePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final useSampleData = prefs.getBool('use_sample_data') ?? false;
      _dataMode = useSampleData ? DataMode.sampleData : DataMode.realData;
      notifyListeners();
    } catch (e) {
      print('Error loading data mode preference: $e');
    }
  }

  // Toggle between real and sample data modes
  Future<void> toggleDataMode() async {
    // Switch the mode
    _dataMode =
        (_dataMode == DataMode.realData)
            ? DataMode.sampleData
            : DataMode.realData;

    try {
      // Save the preference
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('use_sample_data', _dataMode == DataMode.sampleData);
    } catch (e) {
      print('Error saving data mode preference: $e');
    }

    // If switching to sample data, generate mock data
    if (_dataMode == DataMode.sampleData) {
      // Cancel real-time updates if active
      _refreshTimer?.cancel();
      _backgroundSyncTimer?.cancel();

      // Generate mock data
      generateMockUsageData();
      _generateWeeklyData();
    } else {
      // Switching to real data mode
      // Start real-time tracking if we have permission
      if (_hasPermission) {
        // Setup refresh timer for real-time updates
        final refreshInterval =
            _isS25Ultra
                ? const Duration(seconds: 30)
                : const Duration(minutes: 1);

        _refreshTimer = Timer.periodic(refreshInterval, (timer) async {
          await fetchRealUsageData();
        });

        // Setup background sync timer
        _backgroundSyncTimer = Timer.periodic(const Duration(minutes: 15), (
          timer,
        ) async {
          print('Background sync: Fetching usage stats');
          await _updateWeeklyData();
        });

        // Fetch initial real data
        await fetchRealUsageData();
      } else {
        // Try to request permission again
        _hasPermission = await _requestUsagePermission();
        if (!_hasPermission) {
          // If still no permission, fall back to sample data
          _dataMode = DataMode.sampleData;
          generateMockUsageData();
        }
      }
    }

    notifyListeners();
  }

  // Initialize real-time tracking
  Future<void> _initializeRealTimeTracking() async {
    // Load installed app information
    await _loadInstalledApps();

    // Check if this is a Samsung device
    _isSamsungDevice = await _checkIfSamsungDevice();

    // Check specifically for S25 Ultra
    _isS25Ultra = await _checkIfS25Ultra();

    // Request permission
    _hasPermission = await _requestUsagePermission();

    if (_hasPermission && _dataMode == DataMode.realData) {
      // Get initial data
      await fetchRealUsageData();

      // Setup refresh timer to update data more frequently (real-time)
      // Reduced to 30 seconds for S25 Ultra for near real-time updates
      final refreshInterval =
          _isS25Ultra
              ? const Duration(seconds: 30)
              : const Duration(minutes: 1);

      _refreshTimer = Timer.periodic(refreshInterval, (timer) async {
        await fetchRealUsageData();
      });

      // Setup background sync timer (replacing workmanager)
      _backgroundSyncTimer = Timer.periodic(const Duration(minutes: 15), (
        timer,
      ) async {
        print('Background sync: Fetching usage stats');
        await _updateWeeklyData();
      });
    } else if (_dataMode == DataMode.sampleData || !_hasPermission) {
      // If using sample data mode or no permission, use simulated data
      startSimulatedTracking();
    }
  }

  // Load information about installed apps
  Future<void> _loadInstalledApps() async {
    try {
      // Use usage stats to get app information instead of device_apps
      final DateTime endDate = DateTime.now();
      final DateTime startDate = DateTime.now().subtract(
        const Duration(days: 7),
      );

      final usageStats = await UsageStats.queryUsageStats(startDate, endDate);

      // Extract app names from usage stats
      for (var usageInfo in usageStats) {
        if (usageInfo.packageName != null &&
            !usageInfo.packageName!.startsWith('android.')) {
          _installedAppNames[usageInfo.packageName!] = _extractAppName(
            usageInfo.packageName!,
          );
        }
      }

      // Add known social media apps
      _installedAppNames.addAll(_socialMediaApps);

      // Add known Samsung apps
      _installedAppNames.addAll(_samsungApps);
    } catch (e) {
      print('Error loading installed apps: $e');
    }
  }

  // Check if the device is a Samsung phone
  Future<bool> _checkIfSamsungDevice() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;
      return androidInfo.manufacturer.toLowerCase() == 'samsung';
    } catch (e) {
      print('Error checking device manufacturer: $e');
      return false;
    }
  }

  // Check specifically for Samsung S25 Ultra
  Future<bool> _checkIfS25Ultra() async {
    try {
      DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      AndroidDeviceInfo androidInfo = await deviceInfo.androidInfo;

      // The model name contains S25 Ultra
      final isS25Ultra =
          androidInfo.model.toLowerCase().contains('s25') &&
          androidInfo.model.toLowerCase().contains('ultra');

      if (isS25Ultra) {
        print('Detected Samsung S25 Ultra - enabling optimized tracking');
      }

      return isS25Ultra;
    } catch (e) {
      print('Error checking for S25 Ultra: $e');
      return false;
    }
  }

  // Request usage stats permission
  Future<bool> _requestUsagePermission() async {
    try {
      // Initialize UsageStats
      await UsageStats.grantUsagePermission();

      // Enhanced permission handling for Samsung devices on Android 15
      if (_isSamsungDevice) {
        try {
          // First try through permission_handler for Android 15 compatibility
          if (_isS25Ultra) {
            // For S25 Ultra, we need to use the permission_handler
            final status = await Permission.systemAlertWindow.status;
            if (status.isDenied) {
              await Permission.systemAlertWindow.request();
            }

            // Request package usage stats permission through settings
            const AndroidIntent intent = AndroidIntent(
              action: 'android.settings.USAGE_ACCESS_SETTINGS',
            );
            await intent.launch();

            // Give the user time to enable permissions
            await Future.delayed(const Duration(seconds: 5));

            print('Requested usage stats permission for S25 Ultra');
          } else {
            // For other Samsung devices
            const AndroidIntent intent = AndroidIntent(
              action: 'android.settings.USAGE_ACCESS_SETTINGS',
            );
            await intent.launch();

            // Give the user time to enable permissions
            await Future.delayed(const Duration(seconds: 3));
          }
        } catch (e) {
          print('Failed to open settings: $e');
        }
      }

      // Check if we can get usage stats
      final testStats = await UsageStats.queryUsageStats(
        DateTime.now().subtract(const Duration(hours: 1)),
        DateTime.now(),
      );

      // For S25 Ultra, we need a more thorough check
      if (_isS25Ultra && testStats.isEmpty) {
        // Try one more time with a different approach
        // This instructs the user to enable the permission manually
        print('Need manual permission for S25 Ultra');

        const AndroidIntent intent = AndroidIntent(
          action: 'android.settings.APPLICATION_DETAILS_SETTINGS',
          data: 'package:com.example.resetzone',
        );
        await intent.launch();

        // Give more time for S25 Ultra
        await Future.delayed(const Duration(seconds: 7));

        // Check again
        final secondTryStats = await UsageStats.queryUsageStats(
          DateTime.now().subtract(const Duration(hours: 1)),
          DateTime.now(),
        );

        return secondTryStats.isNotEmpty;
      }

      return testStats.isNotEmpty;
    } catch (e) {
      print('Error requesting usage permission: $e');
      return false;
    }
  }

  // Open Samsung's Digital Wellbeing settings
  Future<void> openSamsungDigitalWellbeing() async {
    if (_isSamsungDevice) {
      try {
        // Try to open Samsung Digital Wellbeing
        const AndroidIntent intent = AndroidIntent(
          action: 'android.intent.action.VIEW',
          data: 'com.samsung.android.wellbeing',
        );
        await intent.launch();
      } catch (e) {
        print('Error opening Samsung Digital Wellbeing: $e');
        // Fallback to generic Digital Wellbeing
        const AndroidIntent intent = AndroidIntent(
          action: 'android.settings.DIGITAL_WELLBEING_SETTINGS',
        );
        await intent.launch();
      }
    }
  }

  // Helper method to safely extract totalTimeInForeground from UsageInfo
  int _getTimeInForeground(UsageInfo info) {
    // First try direct access to totalTimeInForeground
    if (info.totalTimeInForeground != null) {
      // If it's a number, return it
      if (info.totalTimeInForeground is int) {
        return info.totalTimeInForeground as int;
      }

      // If it's a String, try to parse it
      if (info.totalTimeInForeground is String) {
        try {
          return int.parse(info.totalTimeInForeground as String);
        } catch (e) {
          // Parsing failed
        }
      }
    }

    // Alternative: calculate from timestamps if available
    if (info.firstTimeStamp != null && info.lastTimeStamp != null) {
      try {
        final first = DateTime.fromMillisecondsSinceEpoch(
          int.parse(info.firstTimeStamp!),
        );
        final last = DateTime.fromMillisecondsSinceEpoch(
          int.parse(info.lastTimeStamp!),
        );
        return last.difference(first).inMilliseconds;
      } catch (e) {
        // Timestamp parsing failed
      }
    }

    // Default to 0 if all else fails
    return 0;
  }

  // Extract app name from package name
  String _extractAppName(String packageName) {
    try {
      final parts = packageName.split('.');
      if (parts.length > 1) {
        String name = parts.last;
        // Capitalize first letter
        return name.substring(0, 1).toUpperCase() + name.substring(1);
      }
      return packageName;
    } catch (e) {
      return packageName;
    }
  }

  // Map package name to app identifier for icon generation
  String _getAppIdentifier(String packageName) {
    // Map of common package names to their identifiers
    final Map<String, String> packageToIdentifier = {
      'com.instagram.android': 'instagram',
      'com.facebook.katana': 'facebook',
      'com.zhiliaoapp.musically': 'tiktok',
      'com.ss.android.ugc.trill': 'tiktok',
      'com.twitter.android': 'twitter',
      'com.snapchat.android': 'snapchat',
      'com.linkedin.android': 'linkedin',
      'com.pinterest': 'pinterest',
      'com.whatsapp': 'whatsapp',
      'org.telegram.messenger': 'telegram',
      'com.discord': 'discord',
      'com.google.android.youtube': 'youtube',
      'com.reddit.frontpage': 'reddit',
      'com.tencent.mm': 'whatsapp', // WeChat uses chat icon
      'jp.naver.line.android': 'whatsapp', // Line uses chat icon
      'com.facebook.orca': 'whatsapp', // Messenger uses chat icon
      'com.viber.voip': 'whatsapp', // Viber uses chat icon
      'kik.android': 'whatsapp', // Kik uses chat icon
      'com.tumblr': 'tumblr',
      'tv.twitch.android.app': 'twitch',
      'com.vkontakte.android': 'facebook', // VK uses similar icon
      'com.android.chrome': 'chrome',
      'com.google.android.gm': 'gmail',
      'com.spotify.music': 'spotify',
      'com.google.android.apps.maps': 'maps',
      'com.netflix.mediaclient': 'netflix',
      'com.amazon.mShop.android': 'amazon',
      'com.amazon.avod.thirdpartyclient': 'amazon', // Prime Video
      'com.amazon.mp3': 'amazon', // Amazon Music
      'com.uber.app': 'uber',
      'com.lyft': 'uber', // Use similar icon for Lyft
      'com.slack': 'slack',
      'us.zoom.videomeetings': 'zoom',
      'com.skype.raider': 'zoom', // Skype uses video call icon
      'com.microsoft.teams': 'zoom', // Teams uses video call icon
      'com.valvesoftware.android.steam.community': 'steam',
      'com.dropbox.android': 'dropbox',
      'com.google.android.apps.docs': 'dropbox', // Google Drive
      'com.microsoft.office.outlook': 'gmail', // Outlook
      'com.apple.android.music': 'spotify', // Apple Music
      'com.soundcloud.android': 'spotify', // SoundCloud
      'com.pandora.android': 'spotify', // Pandora
    };

    // Return the identifier if found, otherwise return a generic identifier
    return packageToIdentifier[packageName] ??
        _extractAppNameForIdentifier(packageName);
  }

  // Helper to create identifier from package name when no mapping exists
  String _extractAppNameForIdentifier(String packageName) {
    try {
      final parts = packageName.split('.');
      if (parts.length > 1) {
        String name = parts.last.toLowerCase();
        // Remove common suffixes
        name = name.replaceAll(RegExp(r'(android|app|mobile|client)$'), '');
        return name.isNotEmpty ? name : 'apps';
      }
      return packageName.toLowerCase();
    } catch (e) {
      return 'apps';
    }
  }

  // Fetch real usage data from the device
  Future<void> fetchRealUsageData() async {
    // Skip if we're in sample data mode
    if (_dataMode == DataMode.sampleData) {
      return;
    }

    if (!_hasPermission) {
      // Try to request permission again
      _hasPermission = await _requestUsagePermission();
      if (!_hasPermission) {
        generateMockUsageData();
        notifyListeners();
        return;
      }
    }

    try {
      // Define time range - today
      final DateTime endDate = DateTime.now();
      final DateTime startDate = DateTime(
        endDate.year,
        endDate.month,
        endDate.day,
      ); // Start of day

      // Use UsageStats for screen time data
      final List<UsageInfo> usageInfoList = await UsageStats.queryUsageStats(
        startDate,
        endDate,
      );

      if (usageInfoList.isEmpty) {
        print('No usage stats returned from the device');
        generateMockUsageData(); // Fall back to mock data
        return;
      }

      // Convert to our data model
      final List<AppUsageData> realUsage = [];

      for (var usageInfo in usageInfoList) {
        // Skip null package names
        if (usageInfo.packageName == null) continue;

        // Skip system packages
        if (usageInfo.packageName!.startsWith('android.')) continue;

        // Get foreground time safely
        final timeInForeground = _getTimeInForeground(usageInfo);

        // Skip very short usages (less than 1 minute)
        if (timeInForeground < 60000) continue;

        String appName = _getReadableAppName(usageInfo.packageName!);
        bool isSocialMedia = _socialMediaApps.containsKey(
          usageInfo.packageName,
        );

        int launchCount = 0;
        if (usageInfo.firstTimeStamp != null &&
            usageInfo.lastTimeStamp != null) {
          launchCount =
              1; // Basic estimate - at least 1 launch if we have timestamps
        }

        realUsage.add(
          AppUsageData(
            appName: appName,
            packageName: usageInfo.packageName!,
            usageTimeInMillis: timeInForeground,
            appIconUrl: _getAppIdentifier(usageInfo.packageName!),
            date: DateTime.now(),
            isSocialMedia: isSocialMedia,
            launchCount: launchCount,
          ),
        );
      }

      // Sort by usage time (descending)
      if (realUsage.isNotEmpty) {
        realUsage.sort(
          (a, b) => b.usageTimeInMillis.compareTo(a.usageTimeInMillis),
        );
        _todayUsage = realUsage;
        notifyListeners();

        // Also update weekly data
        _updateWeeklyData();
      } else {
        print('No valid app usage data found');
        generateMockUsageData(); // Fall back to mock data
      }
    } catch (e) {
      print('Failed to get real app usage: $e');
      generateMockUsageData(); // Fall back to mock data
    }
  }

  // Get readable app name from package name
  String _getReadableAppName(String packageName) {
    // First check if it's a known social media app
    if (_socialMediaApps.containsKey(packageName)) {
      return _socialMediaApps[packageName]!;
    }

    // Check if it's a known Samsung app
    if (_samsungApps.containsKey(packageName)) {
      return _samsungApps[packageName]!;
    }

    // Check if we have the app name from installed apps
    if (_installedAppNames.containsKey(packageName)) {
      return _installedAppNames[packageName]!;
    }

    // Extract app name from package name as fallback
    return _extractAppName(packageName);
  }

  // Update weekly data based on real usage with improved method
  Future<void> _updateWeeklyData() async {
    try {
      final now = DateTime.now();
      final List<AppUsageData> weekList = [];

      // Get data for past 7 days day-by-day
      for (int i = 1; i <= 7; i++) {
        final date = now.subtract(Duration(days: i));
        final startDate = DateTime(date.year, date.month, date.day);
        final endDate = DateTime(date.year, date.month, date.day, 23, 59, 59);

        try {
          final List<UsageInfo> usageInfoList =
              await UsageStats.queryUsageStats(startDate, endDate);

          for (var usageInfo in usageInfoList) {
            // Skip null package names
            if (usageInfo.packageName == null) continue;

            // Skip system packages
            if (usageInfo.packageName!.startsWith('android.')) continue;

            // Get foreground time safely
            final timeInForeground = _getTimeInForeground(usageInfo);

            // Skip very short usages (less than 1 minute)
            if (timeInForeground < 60000) continue;

            String appName = _getReadableAppName(usageInfo.packageName!);
            bool isSocialMedia = _socialMediaApps.containsKey(
              usageInfo.packageName,
            );

            int launchCount = 0;
            if (usageInfo.firstTimeStamp != null &&
                usageInfo.lastTimeStamp != null) {
              launchCount =
                  1; // Basic estimate - at least 1 launch if we have timestamps
            }

            weekList.add(
              AppUsageData(
                appName: appName,
                packageName: usageInfo.packageName!,
                usageTimeInMillis: timeInForeground,
                appIconUrl: _getAppIdentifier(usageInfo.packageName!),
                date: date,
                isSocialMedia: isSocialMedia,
                launchCount: launchCount,
              ),
            );
          }
        } catch (e) {
          print('Failed to get usage for ${date.toIso8601String()}: $e');
        }
      }

      if (weekList.isNotEmpty) {
        _weekUsage = weekList;
        notifyListeners();
      } else {
        // If we fail to get real data for past days, generate some
        _generateWeeklyData();
      }
    } catch (e) {
      print('Failed to update weekly data: $e');
      // If we fail to get real data, generate some mock data
      _generateWeeklyData();
    }
  }

  // Simulate real-time tracking with mock data when permissions aren't available
  void startSimulatedTracking() {
    print("Using simulated data since real usage data is not available");
    // Update usage data every 30 seconds to simulate real-time tracking
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (timer) {
      final random = Random();

      // Simulate usage increases for random apps
      for (int i = 0; i < 2; i++) {
        if (_todayUsage.isEmpty) break;

        final appIndex = random.nextInt(_todayUsage.length);
        // Add between 1-5 minutes of usage
        final additionalUsage = (random.nextInt(5) + 1) * 60 * 1000;
        _todayUsage[appIndex] = AppUsageData(
          appName: _todayUsage[appIndex].appName,
          packageName: _todayUsage[appIndex].packageName,
          usageTimeInMillis:
              _todayUsage[appIndex].usageTimeInMillis + additionalUsage,
          appIconUrl: _todayUsage[appIndex].appIconUrl,
          date: DateTime.now(),
          isSocialMedia: _todayUsage[appIndex].isSocialMedia,
        );
      }

      // Sort by usage time (descending)
      _todayUsage.sort(
        (a, b) => b.usageTimeInMillis.compareTo(a.usageTimeInMillis),
      );

      // Notify listeners to update UI
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    _backgroundSyncTimer?.cancel();
    super.dispose();
  }

  // Helper methods for mock data generation for fallback scenarios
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

        weekList.add(
          AppUsageData(
            appName: app.appName,
            packageName: app.packageName,
            usageTimeInMillis: pastUsageTime,
            appIconUrl: app.appIconUrl,
            date: pastDate,
            isSocialMedia: app.isSocialMedia,
          ),
        );
      }
    }

    _weekUsage = weekList;
    notifyListeners();
  }

  // Generate mock app usage data when real data is unavailable
  void generateMockUsageData() {
    final random = Random();
    final DateTime now = DateTime.now();
    final List<AppUsageData> todayList = [];
    final List<AppUsageData> weekList = [];

    // Educational and productivity apps (higher usage during exam prep)
    final educationalApps = {
      'notion.id': 'Notion',
      'com.google.android.apps.docs.editors.docs': 'Google Docs',
      'org.khanacademy.android': 'Khan Academy',
      'com.quizlet.quizletandroid': 'Quizlet',
      'cc.forestapp': 'Forest',
      'com.google.android.apps.docs.editors.sheets': 'Google Sheets',
      'com.microsoft.office.word': 'Microsoft Word',
      'org.edx.mobile': 'edX',
    };

    educationalApps.forEach((packageName, appName) {
      // Educational apps: 15-60 minutes (focused study sessions)
      final usageTime = (random.nextInt(45) + 15) * 60 * 1000;

      todayList.add(
        AppUsageData(
          appName: appName,
          packageName: packageName,
          usageTimeInMillis: usageTime,
          appIconUrl: _getAppIdentifier(packageName),
          date: now,
          isSocialMedia: false,
        ),
      );

      // Generate past week data with consistent study patterns
      for (int i = 1; i <= 7; i++) {
        final pastDate = now.subtract(Duration(days: i));
        // Educational apps have more consistent usage (±20%)
        final variation = (random.nextDouble() * 0.4) - 0.2;
        final pastUsageTime = (usageTime * (1 + variation)).toInt();

        weekList.add(
          AppUsageData(
            appName: appName,
            packageName: packageName,
            usageTimeInMillis: pastUsageTime,
            appIconUrl: _getAppIdentifier(packageName),
            date: pastDate,
            isSocialMedia: false,
          ),
        );
      }
    });

    // Add limited social media apps (reduced usage for focused students)
    _socialMediaApps.forEach((packageName, appName) {
      // Social media: 5-25 minutes (reduced from original high usage)
      final usageTime = (random.nextInt(20) + 5) * 60 * 1000;

      todayList.add(
        AppUsageData(
          appName: appName,
          packageName: packageName,
          usageTimeInMillis: usageTime,
          appIconUrl: _getAppIdentifier(packageName),
          date: now,
          isSocialMedia: true,
        ),
      );

      // Generate past week data
      for (int i = 1; i <= 7; i++) {
        final pastDate = now.subtract(Duration(days: i));
        // More variation in social media usage (±40%)
        final variation = (random.nextDouble() * 0.8) - 0.4;
        final pastUsageTime = (usageTime * (1 + variation)).toInt();

        weekList.add(
          AppUsageData(
            appName: appName,
            packageName: packageName,
            usageTimeInMillis: pastUsageTime,
            appIconUrl: _getAppIdentifier(packageName),
            date: pastDate,
            isSocialMedia: true,
          ),
        );
      }
    });

    // Add utility and productivity apps
    final utilityApps = {
      'com.android.chrome': 'Chrome',
      'com.spotify.music': 'Spotify',
      'com.google.android.gm': 'Gmail',
      'com.google.android.apps.maps': 'Maps',
      'com.google.android.calendar': 'Google Calendar',
      'com.todoist': 'Todoist',
    };

    utilityApps.forEach((packageName, appName) {
      // Utility apps: 5-30 minutes (practical usage)
      final usageTime = (random.nextInt(25) + 5) * 60 * 1000;

      todayList.add(
        AppUsageData(
          appName: appName,
          packageName: packageName,
          usageTimeInMillis: usageTime,
          appIconUrl: _getAppIdentifier(packageName),
          date: now,
          isSocialMedia: false,
        ),
      );

      // Generate past week data with practical usage patterns
      for (int i = 1; i <= 7; i++) {
        final pastDate = now.subtract(Duration(days: i));
        // Utility apps have moderate variation (±30%)
        final variation = (random.nextDouble() * 0.6) - 0.3;
        final pastUsageTime = (usageTime * (1 + variation)).toInt();

        weekList.add(
          AppUsageData(
            appName: appName,
            packageName: packageName,
            usageTimeInMillis: pastUsageTime,
            appIconUrl: _getAppIdentifier(packageName),
            date: pastDate,
            isSocialMedia: false,
          ),
        );
      }
    });

    // Sort by usage time (descending)
    todayList.sort(
      (a, b) => b.usageTimeInMillis.compareTo(a.usageTimeInMillis),
    );
    weekList.sort((a, b) => b.usageTimeInMillis.compareTo(a.usageTimeInMillis));

    _todayUsage = todayList;
    _weekUsage = weekList;
    notifyListeners();
  }

  // Helper method for accessing data
  List<AppUsageData> getUsageForDate(DateTime date) {
    final now = DateTime.now();

    // If it's today, return today's usage
    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return _todayUsage;
    }

    // For other dates, only return data if we have specific data for that date
    final filtered =
        _weekUsage.where((app) {
          return app.date.year == date.year &&
              app.date.month == date.month &&
              app.date.day == date.day;
        }).toList();

    // Return the filtered data, or empty list if no data for that specific date
    return filtered;
  }

  // Method to get only social media usage for a specific date
  List<AppUsageData> getSocialMediaUsageForDate(DateTime date) {
    return getUsageForDate(
      date,
    ).where((app) => _socialMediaApps.containsKey(app.packageName)).toList();
  }

  // Method to get total usage time for a specific date in minutes
  int getTotalUsageMinutesForDate(DateTime date) {
    final usageData = getUsageForDate(date);
    if (usageData.isNotEmpty) {
      final totalMillis = usageData.fold(
        0,
        (sum, app) => sum + app.usageTimeInMillis,
      );
      return (totalMillis / (1000 * 60)).round();
    }

    // Generate varied mock data for dates beyond our stored data
    return _generateVariedUsageForDate(date);
  }

  // Method to get total social media usage time for a specific date in minutes
  int getSocialMediaMinutesForDate(DateTime date) {
    final usageData = getSocialMediaUsageForDate(date);
    if (usageData.isNotEmpty) {
      final totalMillis = usageData.fold(
        0,
        (sum, app) => sum + app.usageTimeInMillis,
      );
      return (totalMillis / (1000 * 60)).round();
    }

    // Generate varied social media data for dates beyond our stored data
    return _generateVariedSocialMediaForDate(date);
  }

  // Generate realistic varied usage data for any date
  int _generateVariedUsageForDate(DateTime date) {
    final random = Random(
      date.millisecondsSinceEpoch ~/ 86400000,
    ); // Seed based on date for consistency
    final now = DateTime.now();
    final daysSinceDate = now.difference(date).inDays;

    // Weekend vs weekday patterns
    final isWeekend =
        date.weekday == DateTime.saturday || date.weekday == DateTime.sunday;

    // Base usage patterns
    int baseUsage;
    if (isWeekend) {
      baseUsage =
          300 + random.nextInt(240); // Weekend: 300-540 minutes (5-9 hours)
    } else {
      baseUsage =
          180 + random.nextInt(300); // Weekday: 180-480 minutes (3-8 hours)
    }

    // Add variability based on day patterns
    final dayOfMonth = date.day;

    // Some days are naturally higher/lower usage
    if (dayOfMonth % 7 == 0) {
      // Every 7th day - "binge day"
      baseUsage = (baseUsage * 1.4).round();
    } else if (dayOfMonth % 11 == 0) {
      // Every 11th day - "low usage day"
      baseUsage = (baseUsage * 0.6).round();
    } else if (dayOfMonth % 3 == 0) {
      // Every 3rd day - slightly higher
      baseUsage = (baseUsage * 1.1).round();
    }

    // Add some random variation (±20%)
    final variation = (random.nextDouble() * 0.4) - 0.2; // -20% to +20%
    baseUsage = (baseUsage * (1 + variation)).round();

    // Ensure minimum realistic usage (at least 30 minutes)
    baseUsage = baseUsage.clamp(30, 600); // 30 minutes to 10 hours max

    // Special cases for very recent dates vs older dates
    if (daysSinceDate > 25) {
      // Older dates tend to be slightly lower
      baseUsage = (baseUsage * 0.9).round();
    }

    return baseUsage;
  }

  // Generate realistic social media usage (typically 30-60% of total usage)
  int _generateVariedSocialMediaForDate(DateTime date) {
    final totalUsage = _generateVariedUsageForDate(date);
    final random = Random(
      date.millisecondsSinceEpoch ~/ 86400000 + 1000,
    ); // Different seed

    // Social media typically represents 30-60% of total screen time
    final socialMediaRatio = 0.3 + (random.nextDouble() * 0.3); // 30-60%
    final socialMediaUsage = (totalUsage * socialMediaRatio).round();

    return socialMediaUsage.clamp(
      10,
      totalUsage,
    ); // At least 10 minutes, max total usage
  }
}
