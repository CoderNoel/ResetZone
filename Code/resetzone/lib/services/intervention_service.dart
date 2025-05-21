import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/hobby_suggestion.dart';

enum UnlockTaskType {
  breathing,
  memory,
  logic,
  reflection,
}

class UnlockTask {
  final String id;
  final String title;
  final String description;
  final UnlockTaskType type;
  final int durationSeconds;
  
  const UnlockTask({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    required this.durationSeconds,
  });
}

class InterventionService extends ChangeNotifier {
  // Predefined unlock tasks
  final List<UnlockTask> _unlockTasks = [
    UnlockTask(
      id: 'breathing1',
      title: 'Deep Breathing',
      description: 'Take 5 deep breaths, holding each for 4 seconds',
      type: UnlockTaskType.breathing,
      durationSeconds: 30,
    ),
    UnlockTask(
      id: 'memory1',
      title: 'Memory Challenge',
      description: 'Remember the sequence of colors shown',
      type: UnlockTaskType.memory,
      durationSeconds: 20,
    ),
    UnlockTask(
      id: 'logic1',
      title: 'Quick Math',
      description: 'Solve a simple math problem',
      type: UnlockTaskType.logic,
      durationSeconds: 15,
    ),
    UnlockTask(
      id: 'reflection1',
      title: 'Pause & Reflect',
      description: 'Think about why you want to use this app right now',
      type: UnlockTaskType.reflection,
      durationSeconds: 20,
    ),
    UnlockTask(
      id: 'breathing2',
      title: '4-7-8 Breathing',
      description: 'Inhale for 4s, hold for 7s, exhale for 8s',
      type: UnlockTaskType.breathing,
      durationSeconds: 40,
    ),
  ];

  // User preferences (would be linked to the user preferences service in a full implementation)
  int _pauseIntervalMinutes = 20;
  bool _pauseNotificationsEnabled = true;
  DateTime? _lastPauseTime;
  Timer? _pauseTimer;
  final Map<String, DateTime> _appLastOpenTime = {};
  
  // Getters
  int get pauseIntervalMinutes => _pauseIntervalMinutes;
  bool get pauseNotificationsEnabled => _pauseNotificationsEnabled;
  
  InterventionService() {
    _startPauseTimer();
  }
  
  // Start timer to trigger pauses
  void _startPauseTimer() {
    _pauseTimer?.cancel();
    _pauseTimer = Timer.periodic(Duration(minutes: 1), (_) {
      _checkPauseNeeded();
    });
  }
  
  // Check if it's time for a pause intervention
  bool _checkPauseNeeded() {
    if (_lastPauseTime == null) {
      _lastPauseTime = DateTime.now();
      return false;
    }
    
    final now = DateTime.now();
    final timeSinceLastPause = now.difference(_lastPauseTime!).inMinutes;
    
    if (timeSinceLastPause >= _pauseIntervalMinutes) {
      _lastPauseTime = now;
      return true;
    }
    
    return false;
  }
  
  // Record when an app was opened
  void recordAppOpened(String packageName) {
    _appLastOpenTime[packageName] = DateTime.now();
  }
  
  // Check if an unlock task is needed for an app
  bool needsUnlockTask(String packageName) {
    // Social media apps always need unlock task
    final socialMediaApps = [
      'com.instagram.android', 'com.facebook.katana',
      'com.snapchat.android', 'com.twitter.android',
      'com.zhiliaoapp.musically',
    ];
    
    if (socialMediaApps.contains(packageName)) {
      return true;
    }
    
    // For apps that have been opened recently, require unlock
    final lastOpen = _appLastOpenTime[packageName];
    if (lastOpen != null) {
      final now = DateTime.now();
      final minutesSinceLastOpen = now.difference(lastOpen).inMinutes;
      
      // If app was closed less than 30 minutes ago, don't require task
      if (minutesSinceLastOpen < 30) {
        return false;
      }
    }
    
    // A simple random chance (20%) to require unlock task for other apps
    return Random().nextDouble() < 0.2;
  }
  
  // Get a random unlock task
  UnlockTask getRandomUnlockTask() {
    final random = Random();
    return _unlockTasks[random.nextInt(_unlockTasks.length)];
  }
  
  // Get an unlock task by ID
  UnlockTask? getUnlockTaskById(String id) {
    try {
      return _unlockTasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }
  
  // Get tasks of a specific type
  List<UnlockTask> getTasksByType(UnlockTaskType type) {
    return _unlockTasks.where((task) => task.type == type).toList();
  }
  
  // Set the pause interval duration
  void setPauseIntervalMinutes(int minutes) {
    _pauseIntervalMinutes = minutes;
    notifyListeners();
  }
  
  // Toggle pause notifications
  void togglePauseNotifications(bool enabled) {
    _pauseNotificationsEnabled = enabled;
    notifyListeners();
  }
  
  // Reset the pause timer (call after showing a pause)
  void resetPauseTimer() {
    _lastPauseTime = DateTime.now();
  }
  
  // Get time remaining until next pause (in minutes)
  int getMinutesUntilNextPause() {
    if (_lastPauseTime == null) return _pauseIntervalMinutes;
    
    final now = DateTime.now();
    final elapsedMinutes = now.difference(_lastPauseTime!).inMinutes;
    return max(0, _pauseIntervalMinutes - elapsedMinutes);
  }
  
  @override
  void dispose() {
    _pauseTimer?.cancel();
    super.dispose();
  }
} 