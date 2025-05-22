class BreakStats {
  final int totalBreaksTaken;
  final int breaksTakenToday;
  final int consecutiveBreaks;
  final int totalBreakTimeMinutes;
  final int totalPointsEarned;
  
  const BreakStats({
    required this.totalBreaksTaken,
    required this.breaksTakenToday,
    required this.consecutiveBreaks,
    required this.totalBreakTimeMinutes,
    required this.totalPointsEarned,
  });
  
  factory BreakStats.empty() {
    return const BreakStats(
      totalBreaksTaken: 0,
      breaksTakenToday: 0,
      consecutiveBreaks: 0,
      totalBreakTimeMinutes: 0,
      totalPointsEarned: 0,
    );
  }
  
  BreakStats copyWith({
    int? totalBreaksTaken,
    int? breaksTakenToday,
    int? consecutiveBreaks,
    int? totalBreakTimeMinutes,
    int? totalPointsEarned,
  }) {
    return BreakStats(
      totalBreaksTaken: totalBreaksTaken ?? this.totalBreaksTaken,
      breaksTakenToday: breaksTakenToday ?? this.breaksTakenToday,
      consecutiveBreaks: consecutiveBreaks ?? this.consecutiveBreaks,
      totalBreakTimeMinutes: totalBreakTimeMinutes ?? this.totalBreakTimeMinutes,
      totalPointsEarned: totalPointsEarned ?? this.totalPointsEarned,
    );
  }
}

// Break achievement definition
class BreakAchievement {
  final String id;
  final String title;
  final String description;
  final String iconName;
  final int pointsReward;
  final bool isUnlocked;
  final int progress;
  final int targetValue;
  
  const BreakAchievement({
    required this.id,
    required this.title,
    required this.description,
    required this.iconName,
    required this.pointsReward,
    this.isUnlocked = false,
    this.progress = 0,
    required this.targetValue,
  });
  
  BreakAchievement copyWith({
    String? id,
    String? title,
    String? description,
    String? iconName,
    int? pointsReward,
    bool? isUnlocked,
    int? progress,
    int? targetValue,
  }) {
    return BreakAchievement(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      iconName: iconName ?? this.iconName,
      pointsReward: pointsReward ?? this.pointsReward,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      progress: progress ?? this.progress,
      targetValue: targetValue ?? this.targetValue,
    );
  }
  
  double get progressPercentage => progress / targetValue;
}

// Predefined achievement list
final List<BreakAchievement> defaultBreakAchievements = [
  BreakAchievement(
    id: 'break_beginner',
    title: 'Break Beginner',
    description: 'Complete your first break',
    iconName: 'emoji_events',
    pointsReward: 10,
    targetValue: 1,
  ),
  BreakAchievement(
    id: 'break_expert',
    title: 'Break Expert',
    description: 'Complete 10 breaks',
    iconName: 'psychology',
    pointsReward: 50,
    targetValue: 10,
  ),
  BreakAchievement(
    id: 'break_master',
    title: 'Break Master',
    description: 'Complete 50 breaks',
    iconName: 'military_tech',
    pointsReward: 100,
    targetValue: 50,
  ),
  BreakAchievement(
    id: 'break_streak_3',
    title: '3-Day Streak',
    description: 'Take breaks for 3 consecutive days',
    iconName: 'repeat',
    pointsReward: 30,
    targetValue: 3,
  ),
  BreakAchievement(
    id: 'break_streak_7',
    title: 'Break Week',
    description: 'Take breaks for 7 consecutive days',
    iconName: 'date_range',
    pointsReward: 70,
    targetValue: 7,
  ),
  BreakAchievement(
    id: 'break_time_60',
    title: '1 Hour Break Time',
    description: 'Accumulate 60 minutes of break time',
    iconName: 'hourglass_bottom',
    pointsReward: 30,
    targetValue: 60,
  ),
  BreakAchievement(
    id: 'break_time_300',
    title: '5 Hours Break Time',
    description: 'Accumulate 300 minutes of break time',
    iconName: 'hourglass_top',
    pointsReward: 100,
    targetValue: 300,
  ),
]; 