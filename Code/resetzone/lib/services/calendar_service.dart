import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:device_calendar/device_calendar.dart';
import '../models/calendar_event.dart';

class CalendarService extends ChangeNotifier {
  final DeviceCalendarPlugin _deviceCalendarPlugin = DeviceCalendarPlugin();
  
  List<Calendar> _deviceCalendars = [];
  List<CalendarEvent> _events = [];
  List<CalendarEvent> _productiveEvents = [];
  bool _isLoading = false;
  String? _error;
  
  // Mock data for demonstration
  final List<CalendarEvent> _mockEvents = [
    CalendarEvent(
      id: '1',
      title: 'Morning Workout',
      description: 'Cardio and strength training',
      startTime: DateTime.now().subtract(const Duration(hours: 3)),
      endTime: DateTime.now().subtract(const Duration(hours: 2)),
      isProductiveActivity: true,
      color: '#4CAF50', // Green
    ),
    CalendarEvent(
      id: '2',
      title: 'Study Session',
      description: 'Mobile app development',
      startTime: DateTime.now().subtract(const Duration(hours: 1)),
      endTime: DateTime.now().add(const Duration(minutes: 30)),
      isProductiveActivity: true,
      color: '#6750A4', // Purple (primary)
    ),
    CalendarEvent(
      id: '3',
      title: 'Team Meeting',
      description: 'Weekly project sync',
      startTime: DateTime.now().add(const Duration(hours: 1)),
      endTime: DateTime.now().add(const Duration(hours: 2)),
      isProductiveActivity: true,
      color: '#03A9F4', // Blue
    ),
    CalendarEvent(
      id: '4',
      title: 'Reading Time',
      description: 'Psychology textbook chapters 5-6',
      startTime: DateTime.now().add(const Duration(hours: 3)),
      endTime: DateTime.now().add(const Duration(hours: 4)),
      isProductiveActivity: true,
      color: '#FF9800', // Orange
    ),
  ];

  // Getters
  List<Calendar> get deviceCalendars => _deviceCalendars;
  List<CalendarEvent> get events => _events;
  List<CalendarEvent> get productiveEvents => _productiveEvents;
  bool get isLoading => _isLoading;
  String? get error => _error;
  
  // Constructor
  CalendarService() {
    _initCalendarService();
  }
  
  Future<void> _initCalendarService() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      // Initialize with mock data for demonstration
      _events = List.from(_mockEvents);
      _productiveEvents = _events.where((e) => e.isProductiveActivity).toList();
      
      // Get device calendar permissions
      var permissionsGranted = await _deviceCalendarPlugin.hasPermissions();
      if (permissionsGranted.isSuccess && !permissionsGranted.data!) {
        permissionsGranted = await _deviceCalendarPlugin.requestPermissions();
        if (!permissionsGranted.isSuccess || !permissionsGranted.data!) {
          _error = 'Calendar permissions not granted';
          _isLoading = false;
          notifyListeners();
          return;
        }
      }
      
      // Try to fetch device calendars
      final calendarsResult = await _deviceCalendarPlugin.retrieveCalendars();
      if (calendarsResult.isSuccess && calendarsResult.data != null) {
        _deviceCalendars = calendarsResult.data!;
      }
      
      // In a real app, we would fetch real events from the device calendar
      // For now, we use mock data
      
      _isLoading = false;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Error initializing calendar service: $e';
      _isLoading = false;
      notifyListeners();
    }
  }
  
  // Get events for a specific day
  List<CalendarEvent> getEventsForDay(DateTime day) {
    return _events.where((event) => 
      isSameDay(event.startTime, day) || isSameDay(event.endTime, day)
    ).toList();
  }
  
  // Get productive time stats for today
  Map<String, dynamic> getTodayProductiveStats() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    final todayEvents = _events.where((e) => 
      isSameDay(e.startTime, today) && e.isProductiveActivity
    ).toList();
    
    int plannedMinutes = 0;
    int completedMinutes = 0;
    
    for (var event in todayEvents) {
      plannedMinutes += event.durationInMinutes;
      if (event.isCompleted) {
        completedMinutes += event.durationInMinutes;
      } else if (event.isHappeningNow) {
        // For ongoing events, count partial completion
        final now = DateTime.now();
        final elapsedMinutes = now.difference(event.startTime).inMinutes;
        completedMinutes += elapsedMinutes;
      }
    }
    
    return {
      'plannedMinutes': plannedMinutes,
      'completedMinutes': completedMinutes,
      'completionPercentage': plannedMinutes > 0 
          ? (completedMinutes / plannedMinutes * 100).round() 
          : 0,
      'events': todayEvents,
    };
  }
  
  // Add a new event
  Future<bool> addEvent(CalendarEvent event) async {
    try {
      // In a real app, we would save to device calendar or backend
      // For demo, just add to local list
      _events.add(event);
      if (event.isProductiveActivity) {
        _productiveEvents.add(event);
      }
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to add event: $e';
      notifyListeners();
      return false;
    }
  }
  
  // Helper to check if two dates are the same day
  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
  
  // Generate events for a specific week (for demo purposes)
  List<CalendarEvent> generateEventsForWeek(DateTime weekStart) {
    final random = Random();
    final events = <CalendarEvent>[];
    
    final productiveActivities = [
      'Study Session', 'Exercise', 'Reading', 'Meditation',
      'Project Work', 'Class', 'Learning', 'Practice',
    ];
    
    final colors = [
      '#6750A4', '#4CAF50', '#03A9F4', '#FF9800',
      '#E91E63', '#9C27B0', '#3F51B5', '#009688',
    ];
    
    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));
      
      // Generate 2-4 events per day
      final numEvents = 2 + random.nextInt(3);
      
      for (int j = 0; j < numEvents; j++) {
        final startHour = 8 + random.nextInt(12); // 8 AM to 8 PM
        final durationHours = 1 + random.nextInt(2); // 1-2 hours
        
        final activity = productiveActivities[random.nextInt(productiveActivities.length)];
        final color = colors[random.nextInt(colors.length)];
        
        events.add(CalendarEvent(
          id: 'mock${events.length + 1}',
          title: activity,
          description: 'Generated productive activity',
          startTime: DateTime(day.year, day.month, day.day, startHour),
          endTime: DateTime(day.year, day.month, day.day, startHour + durationHours),
          isProductiveActivity: true,
          color: color,
        ));
      }
    }
    
    return events;
  }
} 