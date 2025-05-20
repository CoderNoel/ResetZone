class AppUsageData {
  final String appName;
  final String packageName;
  final int usageTimeInMillis;
  final String appIconUrl;
  final DateTime date;
  final bool isSocialMedia;

  AppUsageData({
    required this.appName,
    required this.packageName,
    required this.usageTimeInMillis,
    required this.appIconUrl,
    required this.date,
    this.isSocialMedia = false,
  });

  // Get usage time in minutes
  int get usageTimeInMinutes => (usageTimeInMillis / (1000 * 60)).round();
  
  // Get usage time in hours
  double get usageTimeInHours => usageTimeInMillis / (1000 * 60 * 60);

  // Get formatted usage time as string (e.g., "2h 15m")
  String get formattedUsageTime {
    final hours = (usageTimeInMillis / (1000 * 60 * 60)).floor();
    final minutes = ((usageTimeInMillis % (1000 * 60 * 60)) / (1000 * 60)).floor();
    
    if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }
} 