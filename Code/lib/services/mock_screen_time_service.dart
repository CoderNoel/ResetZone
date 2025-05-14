import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_usage.dart';

class MockScreenTimeService extends ChangeNotifier {
  final List<AppUsage> _todayUsage = [
    AppUsage(packageName: 'com.instagram.android', appName: 'Instagram', duration: Duration(minutes: 37)),
    AppUsage(packageName: 'com.snapchat.android', appName: 'Snapchat', duration: Duration(minutes: 22)),
    AppUsage(packageName: 'com.facebook.katana', appName: 'Facebook', duration: Duration(minutes: 15)),
    AppUsage(packageName: 'com.twitter.android', appName: 'Twitter', duration: Duration(minutes: 10)),
  ];

  List<AppUsage> get todayUsage => List.unmodifiable(_todayUsage);

  Duration get totalUsage => _todayUsage.fold(Duration.zero, (p, u) => p + u.duration);

  Timer? _timer;
  bool _started = false;

  void startMockUpdates() {
    if (_started) return;
    _started = true;
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      _todayUsage[0] = AppUsage(
        packageName: _todayUsage[0].packageName,
        appName: _todayUsage[0].appName,
        duration: _todayUsage[0].duration + const Duration(minutes: 1),
      );
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
} 