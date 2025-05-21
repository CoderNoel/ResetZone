import 'package:flutter/material.dart';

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

  // Format usage time for display
  String get formattedUsageTime {
    final minutes = usageTimeInMinutes;
    if (minutes < 60) {
      return '$minutes min';
    } else {
      final hours = (minutes / 60).floor();
      final remainingMinutes = minutes % 60;
      return '$hours h ${remainingMinutes > 0 ? '$remainingMinutes min' : ''}';
    }
  }
} 