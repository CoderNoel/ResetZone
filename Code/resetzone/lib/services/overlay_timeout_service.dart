import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/timeout_overlay_widget.dart';
import 'user_preferences_service.dart';
import '../models/break_stats.dart';

class OverlayTimeoutService extends ChangeNotifier {
  // 默认超时时间（分钟）
  static const int DEFAULT_TIMEOUT_MINUTES = 30;
  
  // 用户是否已经超时
  bool _isTimedOut = false;
  
  // 当前会话开始时间
  DateTime _sessionStartTime = DateTime.now();
  
  // 定时器用于检查超时
  Timer? _timeoutCheckTimer;
  
  // 当前超时时间设置（分钟）
  int _timeoutMinutes = DEFAULT_TIMEOUT_MINUTES;
  
  // 叠加状态
  bool _isOverlayVisible = false;
  
  // 休息统计
  int _totalBreaksTaken = 0;
  int _breaksTakenToday = 0;
  int _consecutiveBreaks = 0;
  int _totalBreakTimeMinutes = 0;
  int _totalPointsEarned = 0;
  DateTime _lastBreakDate = DateTime.now();
  
  // 成就列表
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
  
  // 获取当前会话已经持续的分钟数
  int get sessionDurationMinutes {
    return DateTime.now().difference(_sessionStartTime).inMinutes;
  }
  
  // 剩余分钟数
  int get remainingMinutes {
    final elapsed = sessionDurationMinutes;
    return elapsed >= _timeoutMinutes ? 0 : _timeoutMinutes - elapsed;
  }
  
  // 构造函数
  OverlayTimeoutService() {
    // 开始计时器，每分钟检查一次
    _startTimeoutCheck();
    // 加载休息统计数据
    _loadBreakStatistics();
    // 初始化成就系统
    _initAchievements();
  }
  
  // 从用户首选项加载超时设置
  void loadTimeoutSettings(UserPreferencesService userPrefs) {
    _timeoutMinutes = userPrefs.appUsageTimeoutMinutes;
    notifyListeners();
  }
  
  // 设置超时分钟数
  void setTimeoutMinutes(int minutes) {
    _timeoutMinutes = minutes;
    notifyListeners();
  }
  
  // 重置会话计时器
  void resetSessionTimer() {
    _sessionStartTime = DateTime.now();
    _isTimedOut = false;
    notifyListeners();
  }
  
  // 启动超时检查定时器
  void _startTimeoutCheck() {
    _timeoutCheckTimer?.cancel();
    _timeoutCheckTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      _checkForTimeout();
    });
  }
  
  // 检查是否超时
  void _checkForTimeout() {
    final elapsed = DateTime.now().difference(_sessionStartTime).inMinutes;
    
    if (elapsed >= _timeoutMinutes && !_isTimedOut) {
      _isTimedOut = true;
      notifyListeners();
    }
  }
  
  // 显示超时叠加层
  void showOverlay(BuildContext context) {
    if (_isOverlayVisible) return;
    
    _isOverlayVisible = true;
    
    // 使用 OverlayEntry 显示叠加层
    final overlayEntry = OverlayEntry(
      builder: (context) => TimeoutOverlayWidget(
        onDismiss: () => hideOverlay(),
        onContinue: () {
          // 用户选择继续使用，重置计时器
          resetSessionTimer();
          hideOverlay();
        },
        onExit: () {
          // 用户选择退出，隐藏叠加层
          hideOverlay();
          // 可以添加额外的退出逻辑，如导航到休息页面等
        },
      ),
    );
    
    Overlay.of(context).insert(overlayEntry);
    
    // 保存 OverlayEntry 以供后续移除
    _currentOverlay = overlayEntry;
    
    notifyListeners();
  }
  
  // 隐藏叠加层
  void hideOverlay() {
    if (!_isOverlayVisible) return;
    
    _currentOverlay?.remove();
    _currentOverlay = null;
    _isOverlayVisible = false;
    
    notifyListeners();
  }
  
  // 检查是否应该显示叠加层
  bool shouldShowOverlay() {
    return _isTimedOut && !_isOverlayVisible;
  }
  
  // 当前显示的叠加层
  OverlayEntry? _currentOverlay;
  
  // 记录休息数据
  void recordBreakTaken(int breakDurationMinutes) {
    _totalBreaksTaken++;
    _totalBreakTimeMinutes += breakDurationMinutes;
    
    // 检查是否是今天的首次休息
    final today = DateTime.now();
    final lastBreakDay = DateTime(_lastBreakDate.year, _lastBreakDate.month, _lastBreakDate.day);
    final todayDate = DateTime(today.year, today.month, today.day);
    
    if (todayDate.isAtSameMomentAs(lastBreakDay)) {
      // 同一天内的休息
      _breaksTakenToday++;
    } else {
      // 新的一天
      _breaksTakenToday = 1;
      
      // 检查连续休息
      if (todayDate.difference(lastBreakDay).inDays == 1) {
        // 连续休息多一天
        _consecutiveBreaks++;
      } else {
        // 休息链中断
        _consecutiveBreaks = 1;
      }
    }
    
    _lastBreakDate = today;
    
    // 计算获得的积分
    final points = calculateBreakRewardPoints();
    _totalPointsEarned += points;
    
    // 更新成就进度
    _updateAchievements();
    
    // 保存统计数据
    _saveBreakStatistics();
    
    // 通知监听器数据已更改
    notifyListeners();
  }
  
  // 初始化成就系统
  void _initAchievements() {
    _achievements = defaultBreakAchievements.map((achievement) {
      // 根据当前统计数据计算进度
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
  
  // 更新成就进度
  void _updateAchievements() {
    for (int i = 0; i < _achievements.length; i++) {
      final achievement = _achievements[i];
      int progress = 0;
      
      // 根据成就ID计算当前进度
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
      
      // 检查是否是新解锁的成就
      if (isUnlocked && !achievement.isUnlocked) {
        // 这里可以添加解锁成就的奖励逻辑
        _totalPointsEarned += achievement.pointsReward;
      }
      
      // 更新成就状态
      _achievements[i] = achievement.copyWith(
        progress: progress,
        isUnlocked: isUnlocked,
      );
    }
  }
  
  // 获取休息统计数据
  BreakStats getBreakStats() {
    return BreakStats(
      totalBreaksTaken: _totalBreaksTaken,
      breaksTakenToday: _breaksTakenToday,
      consecutiveBreaks: _consecutiveBreaks,
      totalBreakTimeMinutes: _totalBreakTimeMinutes,
      totalPointsEarned: _totalPointsEarned,
    );
  }
  
  // 获取已解锁的成就
  List<BreakAchievement> getUnlockedAchievements() {
    return _achievements.where((a) => a.isUnlocked).toList();
  }
  
  // 获取进行中的成就
  List<BreakAchievement> getInProgressAchievements() {
    return _achievements.where((a) => !a.isUnlocked).toList();
  }
  
  // 加载休息统计数据
  Future<void> _loadBreakStatistics() async {
    // 这里可以从SharedPreferences加载数据
    // 目前使用默认值
  }
  
  // 保存休息统计数据
  Future<void> _saveBreakStatistics() async {
    // 这里可以保存到SharedPreferences
    // 暂时不实现
  }
  
  // 计算用户应获得的积分奖励
  int calculateBreakRewardPoints() {
    // 基础积分
    int points = 5;
    
    // 连续休息奖励 (每连续休息一天多1分)
    points += (_consecutiveBreaks > 1) ? (_consecutiveBreaks - 1) : 0;
    
    // 频率奖励 (当天第N次休息多N分)
    points += (_breaksTakenToday > 1) ? (_breaksTakenToday - 1) : 0;
    
    return points;
  }
  
  @override
  void dispose() {
    _timeoutCheckTimer?.cancel();
    super.dispose();
  }
} 