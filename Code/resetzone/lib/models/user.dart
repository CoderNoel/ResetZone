class User {
  final String id;
  final String name;
  final String email;
  final String avatarUrl;
  final List<String> interests;
  final int dailyUsageGoalMinutes;
  final Map<String, int> appTimeSettings; // Map of app package names to allowed minutes

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.avatarUrl,
    this.interests = const [],
    this.dailyUsageGoalMinutes = 120,
    this.appTimeSettings = const {},
  });

  // Create a copy of the user with some fields updated
  User copyWith({
    String? id,
    String? name,
    String? email,
    String? avatarUrl,
    List<String>? interests,
    int? dailyUsageGoalMinutes,
    Map<String, int>? appTimeSettings,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      interests: interests ?? this.interests,
      dailyUsageGoalMinutes: dailyUsageGoalMinutes ?? this.dailyUsageGoalMinutes,
      appTimeSettings: appTimeSettings ?? this.appTimeSettings,
    );
  }
} 