import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/hobby_suggestion.dart';

class UserPreferencesService extends ChangeNotifier {
  SharedPreferences? _prefs;
  User? _currentUser;
  List<String> _selectedInterests = [];
  int _pauseIntervalMinutes = 20;
  int _dailyUsageGoalMinutes = 120;
  bool _enableNotifications = true;
  bool _enableLeaderboards = true;
  bool _enableHobbyReminders = true;
  int _appUsageTimeoutMinutes = 30;
  bool _enableTimeoutReminders = true;
  bool _isFirstLaunch = true;
  bool _isInitialized = false;
  
  // Daily usage goal in minutes
  int _weeklyUsageGoalMinutes = 840; // 14 hours
  
  // App-specific goals
  final Map<String, int> _appSpecificGoalMinutes = {
    'com.instagram.android': 30,
    'com.zhiliaoapp.musically': 30,
    'com.twitter.android': 20,
    'com.facebook.katana': 15,
    'com.google.android.youtube': 45,
  };
  
  // User Settings
  bool _enableUsageNotifications = true;
  bool _enableDailyReport = true;
  bool _enableAppBlocker = true;
  bool _enableFocusMode = false;
  String _focusModeStartTime = '22:00';
  String _focusModeEndTime = '07:00';
  int _focusModeDurationMinutes = 540; // 9 hours
  
  // Points system
  int _userPoints = 250;
  int _streakDays = 5;
  int _challengesCompleted = 3;
  int _unlockedRewards = 2;
  
  User? get currentUser => _currentUser;
  List<String> get selectedInterests => _selectedInterests;
  int get pauseIntervalMinutes => _pauseIntervalMinutes;
  int get dailyUsageGoalMinutes => _dailyUsageGoalMinutes;
  bool get enableNotifications => _enableNotifications;
  bool get enableLeaderboards => _enableLeaderboards;
  bool get enableHobbyReminders => _enableHobbyReminders;
  int get weeklyUsageGoalMinutes => _weeklyUsageGoalMinutes;
  Map<String, int> get appSpecificGoalMinutes => _appSpecificGoalMinutes;
  bool get enableUsageNotifications => _enableUsageNotifications;
  bool get enableDailyReport => _enableDailyReport;
  bool get enableAppBlocker => _enableAppBlocker;
  bool get enableFocusMode => _enableFocusMode;
  String get focusModeStartTime => _focusModeStartTime;
  String get focusModeEndTime => _focusModeEndTime;
  int get focusModeDurationMinutes => _focusModeDurationMinutes;
  int get userPoints => _userPoints;
  int get streakDays => _streakDays;
  int get challengesCompleted => _challengesCompleted;
  int get unlockedRewards => _unlockedRewards;
  int get appUsageTimeoutMinutes => _appUsageTimeoutMinutes;
  bool get enableTimeoutReminders => _enableTimeoutReminders;
  bool get isFirstLaunch => _isFirstLaunch;
  bool get isInitialized => _isInitialized;

  // Create a singleton instance
  static final UserPreferencesService _instance = UserPreferencesService._internal();
  
  factory UserPreferencesService() {
    return _instance;
  }

  UserPreferencesService._internal();

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    _prefs = await SharedPreferences.getInstance();
    await _loadPreferences();
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> _loadPreferences() async {
    if (_prefs == null) return;
    
    // Check if this is the first launch by looking for the flag
    _isFirstLaunch = !(_prefs!.getBool('has_launched_before') ?? false);
    
    // Load user data
    final userJson = _prefs!.getString('user_data');
    if (userJson != null && userJson.isNotEmpty) {
      try {
        final userData = jsonDecode(userJson) as Map<String, dynamic>;
        _currentUser = User(
          id: userData['id'] ?? 'defaultUser',
          name: userData['name'] ?? '',
          email: userData['email'] ?? 'user@example.com',
          avatarUrl: userData['avatarUrl'] ?? 'assets/images/default_avatar.png',
          interests: List<String>.from(userData['interests'] ?? []),
          dailyUsageGoalMinutes: userData['dailyUsageGoalMinutes'] ?? 120,
          appTimeSettings: Map<String, int>.from(userData['appTimeSettings'] ?? {}),
        );
        _selectedInterests = _currentUser!.interests;
        
        // If user exists and has a name, it's not the first launch
        if (_currentUser!.name.isNotEmpty && _isFirstLaunch) {
          _isFirstLaunch = false;
          await _prefs!.setBool('has_launched_before', true);
        }
      } catch (e) {
        // If there's an error parsing user data, create a default user
        _currentUser = User(
          id: 'defaultUser',
          name: '',
          email: 'user@example.com',
          avatarUrl: 'assets/images/default_avatar.png',
        );
      }
    } else {
      // Create a default user if none exists
      _currentUser = User(
        id: 'defaultUser',
        name: '',
        email: 'user@example.com',
        avatarUrl: 'assets/images/default_avatar.png',
      );
    }

    // Load other settings
    _pauseIntervalMinutes = _prefs!.getInt('pause_interval_minutes') ?? 20;
    _dailyUsageGoalMinutes = _prefs!.getInt('daily_usage_goal_minutes') ?? 120;
    _enableNotifications = _prefs!.getBool('enable_notifications') ?? true;
    _enableLeaderboards = _prefs!.getBool('enable_leaderboards') ?? true;
    _enableHobbyReminders = _prefs!.getBool('enable_hobby_reminders') ?? true;
    _selectedInterests = _prefs!.getStringList('selected_interests') ?? [];
    _weeklyUsageGoalMinutes = _prefs!.getInt('weekly_usage_goal_minutes') ?? 840;
    _enableUsageNotifications = _prefs!.getBool('enable_usage_notifications') ?? true;
    _enableDailyReport = _prefs!.getBool('enable_daily_report') ?? true;
    _enableAppBlocker = _prefs!.getBool('enable_app_blocker') ?? true;
    _enableFocusMode = _prefs!.getBool('enable_focus_mode') ?? false;
    _focusModeStartTime = _prefs!.getString('focus_mode_start_time') ?? '22:00';
    _focusModeEndTime = _prefs!.getString('focus_mode_end_time') ?? '07:00';
    _focusModeDurationMinutes = _prefs!.getInt('focus_mode_duration_minutes') ?? 540;
    _userPoints = _prefs!.getInt('user_points') ?? 250;
    _streakDays = _prefs!.getInt('streak_days') ?? 5;
    _challengesCompleted = _prefs!.getInt('challenges_completed') ?? 3;
    _unlockedRewards = _prefs!.getInt('unlocked_rewards') ?? 2;
    _appUsageTimeoutMinutes = _prefs!.getInt('app_usage_timeout_minutes') ?? 30;
    _enableTimeoutReminders = _prefs!.getBool('enable_timeout_reminders') ?? true;
  }

  Future<void> saveUser(User user) async {
    if (_prefs == null) return;
    
    _currentUser = user;
    
    final userJson = jsonEncode({
      'id': user.id,
      'name': user.name,
      'email': user.email,
      'avatarUrl': user.avatarUrl,
      'interests': user.interests,
      'dailyUsageGoalMinutes': user.dailyUsageGoalMinutes,
      'appTimeSettings': user.appTimeSettings,
    });
    
    await _prefs!.setString('user_data', userJson);
    notifyListeners();
  }

  Future<void> updateUserName(String name) async {
    if (_currentUser != null) {
      final updatedUser = _currentUser!.copyWith(name: name);
      await saveUser(updatedUser);
    }
  }

  Future<void> setFirstLaunchComplete() async {
    if (_prefs == null) return;
    
    _isFirstLaunch = false;
    await _prefs!.setBool('has_launched_before', true);
    notifyListeners();
  }

  // Method to reset onboarding for testing purposes
  Future<void> resetOnboarding() async {
    if (_prefs == null) return;
    
    _isFirstLaunch = true;
    await _prefs!.setBool('has_launched_before', false);
    
    // Also clear user name to trigger onboarding
    if (_currentUser != null) {
      final resetUser = _currentUser!.copyWith(name: '');
      await saveUser(resetUser);
    }
    
    notifyListeners();
  }

  Future<void> updateInterests(List<String> interests) async {
    if (_prefs == null) return;
    
    _selectedInterests = interests;
    await _prefs!.setStringList('selected_interests', interests);
    
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(interests: interests);
      await saveUser(_currentUser!);
    }
    
    notifyListeners();
  }
  
  Future<void> setPauseIntervalMinutes(int minutes) async {
    if (_prefs == null) return;
    
    _pauseIntervalMinutes = minutes;
    await _prefs!.setInt('pause_interval_minutes', minutes);
    notifyListeners();
  }

  Future<void> setDailyUsageGoalMinutes(int minutes) async {
    if (_prefs == null) return;
    
    _dailyUsageGoalMinutes = minutes;
    await _prefs!.setInt('daily_usage_goal_minutes', minutes);
    
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(dailyUsageGoalMinutes: minutes);
      await saveUser(_currentUser!);
    }
    
    notifyListeners();
  }

  Future<void> setEnableNotifications(bool value) async {
    if (_prefs == null) return;
    
    _enableNotifications = value;
    await _prefs!.setBool('enable_notifications', value);
    notifyListeners();
  }

  Future<void> setEnableLeaderboards(bool value) async {
    if (_prefs == null) return;
    
    _enableLeaderboards = value;
    await _prefs!.setBool('enable_leaderboards', value);
    notifyListeners();
  }

  Future<void> setEnableHobbyReminders(bool value) async {
    if (_prefs == null) return;
    
    _enableHobbyReminders = value;
    await _prefs!.setBool('enable_hobby_reminders', value);
    notifyListeners();
  }
  
  Future<void> setWeeklyUsageGoalMinutes(int minutes) async {
    if (_prefs == null) return;
    
    _weeklyUsageGoalMinutes = minutes;
    await _prefs!.setInt('weekly_usage_goal_minutes', minutes);
    notifyListeners();
  }

  void setAppSpecificGoal(String packageName, int minutes) {
    _appSpecificGoalMinutes[packageName] = minutes;
    notifyListeners();
  }
  
  void toggleUsageNotifications(bool value) {
    _enableUsageNotifications = value;
    notifyListeners();
  }
  
  void toggleDailyReport(bool value) {
    _enableDailyReport = value;
    notifyListeners();
  }
  
  void toggleAppBlocker(bool value) {
    _enableAppBlocker = value;
    notifyListeners();
  }
  
  void toggleFocusMode(bool value) {
    _enableFocusMode = value;
    notifyListeners();
  }
  
  void setFocusModeTimes(String startTime, String endTime) {
    _focusModeStartTime = startTime;
    _focusModeEndTime = endTime;
    
    // Calculate duration in minutes
    final start = _parseTimeString(startTime);
    final end = _parseTimeString(endTime);
    
    // Handle overnight periods
    if (end.isBefore(start)) {
      final tempEnd = end.add(Duration(days: 1));
      _focusModeDurationMinutes = tempEnd.difference(start).inMinutes;
    } else {
      _focusModeDurationMinutes = end.difference(start).inMinutes;
    }
    
    notifyListeners();
  }
  
  // Add points when user meets goals
  void addPoints(int points) {
    _userPoints += points;
    notifyListeners();
  }
  
  void incrementStreak() {
    _streakDays++;
    notifyListeners();
  }
  
  void resetStreak() {
    _streakDays = 0;
    notifyListeners();
  }
  
  void completeChallenge() {
    _challengesCompleted++;
    notifyListeners();
  }
  
  void unlockReward() {
    _unlockedRewards++;
    _userPoints -= 100; // Example cost
    notifyListeners();
  }
  
  // Helper to parse time strings like "HH:MM"
  DateTime _parseTimeString(String timeStr) {
    final parts = timeStr.split(':');
    final now = DateTime.now();
    return DateTime(
      now.year,
      now.month,
      now.day,
      int.parse(parts[0]),
      int.parse(parts[1]),
    );
  }

  // Get filtered hobby suggestions based on user interests
  List<HobbySuggestion> getPersonalizedHobbySuggestions() {
    if (_selectedInterests.isEmpty) {
      return defaultHobbySuggestions;
    }
    
    // Map interests to hobby tags
    final Map<String, List<String>> interestToTagsMap = {
      'Creative': ['creativity', 'art', 'music', 'writing'],
      'Mental': ['mindfulness', 'meditation', 'learning', 'reading'],
      'Relaxation': ['relax', 'mindfulness', 'meditation', 'health'],
      'Physical': ['fitness', 'exercise', 'yoga', 'outdoor'],
      'Social': ['social', 'music', 'outdoor'],
      'Practical': ['productivity', 'organization', 'learning'],
    };
    
    // Get all relevant tags for selected interests
    final Set<String> relevantTags = <String>{};
    for (final interest in _selectedInterests) {
      final tags = interestToTagsMap[interest];
      if (tags != null) {
        relevantTags.addAll(tags);
      }
    }
    
    return defaultHobbySuggestions.where((hobby) {
      return hobby.tags.any((tag) => relevantTags.contains(tag));
    }).toList();
  }

  // Get random hobby suggestion that matches user interests
  HobbySuggestion? getRandomPersonalizedHobbySuggestion() {
    final suggestions = getPersonalizedHobbySuggestions();
    if (suggestions.isEmpty) return null;
    
    suggestions.shuffle();
    return suggestions.first;
  }

  Future<void> updateSelectedInterests(List<String> interests) async {
    if (_prefs == null) return;
    
    _selectedInterests = interests;
    await _prefs!.setStringList('selected_interests', interests);
    notifyListeners();
  }

  Future<void> setAppUsageTimeoutMinutes(int minutes) async {
    if (_prefs == null) return;
    
    _appUsageTimeoutMinutes = minutes;
    await _prefs!.setInt('app_usage_timeout_minutes', minutes);
    notifyListeners();
  }
  
  Future<void> setEnableTimeoutReminders(bool enabled) async {
    if (_prefs == null) return;
    
    _enableTimeoutReminders = enabled;
    await _prefs!.setBool('enable_timeout_reminders', enabled);
    notifyListeners();
  }
} 