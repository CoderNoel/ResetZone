class LeaderboardGroup {
  final String id;
  final String name;
  final String description;
  final String creatorId;
  final List<String> memberIds;
  final DateTime createdAt;
  final String iconUrl;
  final bool isPublic;

  LeaderboardGroup({
    required this.id,
    required this.name,
    required this.description,
    required this.creatorId,
    required this.memberIds,
    DateTime? createdAt,
    String? iconUrl,
    this.isPublic = false,
  }) : this.createdAt = createdAt ?? DateTime.now(),
       this.iconUrl = iconUrl ?? 'assets/images/custom_group.png';
}

class LeaderboardEntry {
  final String userId;
  final String userName;
  final String userAvatarUrl;
  final int totalUsageMinutes;
  final int rank;
  final int dailyGoalMinutes;
  final int consecutiveDaysOnTrack;

  LeaderboardEntry({
    required this.userId,
    required this.userName,
    required this.userAvatarUrl,
    required this.totalUsageMinutes,
    required this.rank,
    required this.dailyGoalMinutes,
    this.consecutiveDaysOnTrack = 0,
  });

  // Calculate progress percentage
  double get progressPercentage {
    if (dailyGoalMinutes == 0) return 1.0;
    return (totalUsageMinutes / dailyGoalMinutes).clamp(0.0, 1.0);
  }

  // Check if user is on track to meet their goal
  bool get isOnTrack => totalUsageMinutes <= dailyGoalMinutes;
} 