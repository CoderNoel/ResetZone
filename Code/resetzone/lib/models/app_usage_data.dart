import 'package:flutter/material.dart';

class AppUsageData {
  final String appName;
  final String packageName;
  final int usageTimeInMillis;
  final String appIconUrl;
  final DateTime date;
  final bool isSocialMedia;
  
  // New fields for enhanced tracking
  final int launchCount;       // Number of app launches
  final int notificationCount; // Number of notifications received
  final String category;       // App category (social, productivity, etc.)

  AppUsageData({
    required this.appName,
    required this.packageName,
    required this.usageTimeInMillis,
    required this.appIconUrl,
    required this.date,
    this.isSocialMedia = false,
    this.launchCount = 0,
    this.notificationCount = 0,
    this.category = '',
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
  
  // Create a copy of this AppUsageData with modified fields
  AppUsageData copyWith({
    String? appName,
    String? packageName,
    int? usageTimeInMillis,
    String? appIconUrl,
    DateTime? date,
    bool? isSocialMedia,
    int? launchCount,
    int? notificationCount,
    String? category,
  }) {
    return AppUsageData(
      appName: appName ?? this.appName,
      packageName: packageName ?? this.packageName,
      usageTimeInMillis: usageTimeInMillis ?? this.usageTimeInMillis,
      appIconUrl: appIconUrl ?? this.appIconUrl,
      date: date ?? this.date,
      isSocialMedia: isSocialMedia ?? this.isSocialMedia,
      launchCount: launchCount ?? this.launchCount,
      notificationCount: notificationCount ?? this.notificationCount,
      category: category ?? this.category,
    );
  }
} 