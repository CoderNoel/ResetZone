import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/timeout_overlay_widget.dart';
import 'user_preferences_service.dart';
import '../models/break_stats.dart';

class OverlayTimeoutService extends ChangeNotifier {
  // Default timeout time (minutes)
  static const int DEFAULT_TIMEOUT_MINUTES = 30;
  
  // Whether user has timed out
  bool _isTimedOut = false;
  
  // Current session start time
  DateTime _sessionStartTime = DateTime.now();
  
  // Timer for checking timeout
  Timer? _timeoutCheckTimer;
  
  // Current timeout setting (minutes)
  int _timeoutMinutes = DEFAULT_TIMEOUT_MINUTES;
  
  // Overlay state
  bool _isOverlayVisible = false;
  
  // Break statistics
  int _totalBreaksTaken = 0;
  int _breaksTakenToday = 0;
  int _consecutiveBreaks = 0;
  int _totalBreakTimeMinutes = 0;
  int _totalPointsEarned = 0;
  DateTime _lastBreakDate = DateTime.now();
  
  // Achievement list
  List<BreakAchievement> _achievements = [];
  
  // Getters
  bool get isTimedOut => _isTimedOut;
  bool get isOverlayVisible => _isOverlayVisible;
  int get timeoutMinutes => _timeoutMinutes;
  DateTime get sessionStartTime => _sessionStartTime;
  int get totalBreaksTaken => _totalBreaksTaken;
  int get breaksTakenToday => _breaksTakenToday;
  int get consecutiveBreaks => _consecutiveBreaks;
  int get totalBreakTimeMinutes => _totalBreakTimeMinutes;
  int get totalPointsEarned => _totalPointsEarned;
  List<BreakAchievement> get achievements => _achievements;
  
  // Get current session duration in minutes
  int get sessionDurationMinutes {
    return DateTime.now().difference(_sessionStartTime).inMinutes;
  }
  
  // Remaining minutes
  int get remainingMinutes {
    final elapsed = sessionDurationMinutes;
    return elapsed >= _timeoutMinutes ? 0 : _timeoutMinutes - elapsed;
  }
  
  // Constructor
  OverlayTimeoutService() {
    // Start timer, check every minute
    _startTimeoutCheck();
    // Load break statistics data
    _loadBreakStatistics();
    // Initialize achievement system
    _initAchievements();
  }
  
  // Load timeout settings from user preferences
  void loadTimeoutSettings(UserPreferencesService userPrefs) {
    _timeoutMinutes = userPrefs.appUsageTimeoutMinutes;
    notifyListeners();
  }
  
  // Set timeout minutes
  void setTimeoutMinutes(int minutes) {
    _timeoutMinutes = minutes;
    notifyListeners();
  }
  
  // Reset session timer
  void resetSessionTimer() {
    _sessionStartTime = DateTime.now();
    _isTimedOut = false;
    notifyListeners();
  }
  
  // Start timeout check timer
  void _startTimeoutCheck() {
    _timeoutCheckTimer?.cancel();
    _timeoutCheckTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkForTimeout();
    });
  }
  
  // Check if timed out
  void _checkForTimeout() {
    final elapsed = DateTime.now().difference(_sessionStartTime).inMinutes;
    
    if (elapsed >= _timeoutMinutes && !_isTimedOut) {
      _isTimedOut = true;
      notifyListeners();
    }
  }
  
  // Show timeout overlay
  void showOverlay(BuildContext context) {
    if (_isOverlayVisible) return;
    
    _isOverlayVisible = true;
    
    // Use OverlayEntry to show overlay
    final overlayEntry = OverlayEntry(
      builder: (context) => TimeoutOverlayWidget(
        onDismiss: () => hideOverlay(),
        onContinue: () {
          // User chooses to continue, reset timer
          resetSessionTimer();
          hideOverlay();
        },
        onExit: () {
          // User chooses to exit, hide overlay
          hideOverlay();
          // Can add additional exit logic, like navigating to break page
        },
      ),
    );
    
    Overlay.of(context).insert(overlayEntry);
    
    // Save OverlayEntry for later removal
    _currentOverlay = overlayEntry;
    
    notifyListeners();
  }
  
  // Hide overlay
  void hideOverlay() {
    if (!_isOverlayVisible) return;
    
    _currentOverlay?.remove();
    _currentOverlay = null;
    _isOverlayVisible = false;
    
    notifyListeners();
  }
  
  // Check if overlay should be shown
  bool shouldShowOverlay() {
    return _isTimedOut && !_isOverlayVisible;
  }
  
  // Currently displayed overlay
  OverlayEntry? _currentOverlay;
  
  // Record break data
  void recordBreakTaken(int breakDurationMinutes) {
    _totalBreaksTaken++;
    _totalBreakTimeMinutes += breakDurationMinutes;
    
    // Check if this is the first break of today
    final today = DateTime.now();
    final lastBreakDay = DateTime(_lastBreakDate.year, _lastBreakDate.month, _lastBreakDate.day);
    final todayDate = DateTime(today.year, today.month, today.day);
    
    if (todayDate.isAtSameMomentAs(lastBreakDay)) {
      // Break within the same day
      _breaksTakenToday++;
    } else {
      // New day
      _breaksTakenToday = 1;
      
      // Check consecutive breaks
      if (todayDate.difference(lastBreakDay).inDays == 1) {
        // One more day of consecutive breaks
        _consecutiveBreaks++;
      } else {
        // Break chain interrupted
        _consecutiveBreaks = 1;
      }
    }
    
    _lastBreakDate = today;
    
    // Calculate earned points
    final points = calculateBreakRewardPoints();
    _totalPointsEarned += points;
    
    // Update achievement progress
    _updateAchievements();
    
    // Save statistics data
    _saveBreakStatistics();
    
    // Notify listeners that data has changed
    notifyListeners();
  }
  
  // Initialize achievement system
  void _initAchievements() {
    _achievements = defaultBreakAchievements.map((achievement) {
      // Calculate progress based on current statistics
      int progress = 0;
      
      switch (achievement.id) {
        case 'break_beginner':
          progress = _totalBreaksTaken > 0 ? 1 : 0;
          break;
        case 'break_expert':
          progress = _totalBreaksTaken;
          break;
        case 'break_master':
          progress = _totalBreaksTaken;
          break;
        case 'break_streak_3':
          progress = _consecutiveBreaks;
          break;
        case 'break_streak_7':
          progress = _consecutiveBreaks;
          break;
        case 'break_time_60':
          progress = _totalBreakTimeMinutes;
          break;
        case 'break_time_300':
          progress = _totalBreakTimeMinutes;
          break;
        default:
          progress = 0;
      }
      
      final isUnlocked = progress >= achievement.targetValue;
      
      return achievement.copyWith(
        progress: progress, 
        isUnlocked: isUnlocked
      );
    }).toList();
  }
  
  // Update achievement progress
  void _updateAchievements() {
    for (int i = 0; i < _achievements.length; i++) {
      final achievement = _achievements[i];
      int progress = 0;
      
      // Calculate current progress based on achievement ID
      switch (achievement.id) {
        case 'break_beginner':
          progress = _totalBreaksTaken > 0 ? 1 : 0;
          break;
        case 'break_expert':
          progress = _totalBreaksTaken;
          break;
        case 'break_master':
          progress = _totalBreaksTaken;
          break;
        case 'break_streak_3':
          progress = _consecutiveBreaks;
          break;
        case 'break_streak_7':
          progress = _consecutiveBreaks;
          break;
        case 'break_time_60':
          progress = _totalBreakTimeMinutes;
          break;
        case 'break_time_300':
          progress = _totalBreakTimeMinutes;
          break;
        default:
          progress = 0;
      }
      
      final isUnlocked = progress >= achievement.targetValue;
      
      // Check if this is a newly unlocked achievement
      if (isUnlocked && !achievement.isUnlocked) {
        // Here you can add reward logic for unlocking achievements
        _totalPointsEarned += achievement.pointsReward;
      }
      
      // Update achievement status
      _achievements[i] = achievement.copyWith(
        progress: progress,
        isUnlocked: isUnlocked,
      );
    }
  }
  
  // Get break statistics data
  BreakStats getBreakStats() {
    return BreakStats(
      totalBreaksTaken: _totalBreaksTaken,
      breaksTakenToday: _breaksTakenToday,
      consecutiveBreaks: _consecutiveBreaks,
      totalBreakTimeMinutes: _totalBreakTimeMinutes,
      totalPointsEarned: _totalPointsEarned,
    );
  }
  
  // Get unlocked achievements
  List<BreakAchievement> getUnlockedAchievements() {
    return _achievements.where((a) => a.isUnlocked).toList();
  }
  
  // Get achievements in progress
  List<BreakAchievement> getInProgressAchievements() {
    return _achievements.where((a) => !a.isUnlocked).toList();
  }
  
  // Load break statistics data
  Future<void> _loadBreakStatistics() async {
    // Here you can load data from SharedPreferences
    // Currently using default values
  }
  
  // Save break statistics data
  Future<void> _saveBreakStatistics() async {
    // Here you can save to SharedPreferences
    // Not implemented for now
  }
  
  // Calculate the points reward the user should get
  int calculateBreakRewardPoints() {
    // Base points
    int points = 5;
    
    // Consecutive break bonus (1 additional point for each consecutive day)
    points += (_consecutiveBreaks > 1) ? (_consecutiveBreaks - 1) : 0;
    
    // Frequency bonus (N additional points for the Nth break of the day)
    points += (_breaksTakenToday > 1) ? (_breaksTakenToday - 1) : 0;
    
    return points;
  }
  
  @override
  void dispose() {
    _timeoutCheckTimer?.cancel();
    super.dispose();
  }
} 