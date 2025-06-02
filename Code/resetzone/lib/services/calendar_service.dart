import 'dart:math';
import 'package:flutter/material.dart';
import '../models/calendar_event.dart';

class CalendarService extends ChangeNotifier {
  // Using only mock calendars and events
  final List<String> _deviceCalendars = ['Personal', 'Work', 'School'];
  List<CalendarEvent> _events = [];
  List<CalendarEvent> _productiveEvents = [];
  bool _isLoading = false;
  String? _error;

  // Mock data for demonstration - Realistic exam prep week schedule
  List<CalendarEvent> get _mockEvents {
    final today = DateTime.now();
    final baseDate = DateTime(today.year, today.month, today.day);

    return [
      CalendarEvent(
        id: '1',
        title: 'Morning Routine',
        description: 'Early start - workout, shower, healthy breakfast',
        startTime: baseDate.add(
          const Duration(hours: 6, minutes: 30),
        ), // 6:30 AM
        endTime: baseDate.add(const Duration(hours: 7, minutes: 30)), // 7:30 AM
        isProductiveActivity: false,
        color: '#607D8B', // Blue Grey
      ),
      CalendarEvent(
        id: '2',
        title: 'Mathematics Study Block',
        description: 'Focus session: calculus and linear algebra review',
        startTime: baseDate.add(const Duration(hours: 8)), // 8:00 AM
        endTime: baseDate.add(const Duration(hours: 10)), // 10:00 AM
        isProductiveActivity: true,
        color: '#6750A4', // Purple (primary)
      ),
      CalendarEvent(
        id: '3',
        title: 'Coffee Break & Walk',
        description: 'Short break to recharge and get fresh air',
        startTime: baseDate.add(const Duration(hours: 10)), // 10:00 AM
        endTime: baseDate.add(
          const Duration(hours: 10, minutes: 15),
        ), // 10:15 AM
        isProductiveActivity: false,
        color: '#FF9800', // Orange
      ),
      CalendarEvent(
        id: '4',
        title: 'Computer Science Study',
        description: 'Data structures and algorithms practice',
        startTime: baseDate.add(
          const Duration(hours: 10, minutes: 30),
        ), // 10:30 AM
        endTime: baseDate.add(
          const Duration(hours: 12, minutes: 30),
        ), // 12:30 PM
        isProductiveActivity: true,
        color: '#9C27B0', // Purple
      ),
      CalendarEvent(
        id: '5',
        title: 'Lunch Break',
        description: 'Healthy meal and brief mental break',
        startTime: baseDate.add(
          const Duration(hours: 12, minutes: 30),
        ), // 12:30 PM
        endTime: baseDate.add(
          const Duration(hours: 13, minutes: 15),
        ), // 1:15 PM
        isProductiveActivity: false,
        color: '#FF5722', // Deep Orange
      ),
      CalendarEvent(
        id: '6',
        title: 'Library Study Session',
        description: 'Physics exam prep - focused deep work',
        startTime: baseDate.add(
          const Duration(hours: 13, minutes: 30),
        ), // 1:30 PM
        endTime: baseDate.add(const Duration(hours: 16)), // 4:00 PM
        isProductiveActivity: true,
        color: '#4CAF50', // Green
      ),
      CalendarEvent(
        id: '7',
        title: 'Study Group',
        description: 'Chemistry review session with classmates',
        startTime: baseDate.add(
          const Duration(hours: 16, minutes: 15),
        ), // 4:15 PM
        endTime: baseDate.add(
          const Duration(hours: 17, minutes: 45),
        ), // 5:45 PM
        isProductiveActivity: true,
        color: '#03A9F4', // Blue
      ),
      CalendarEvent(
        id: '8',
        title: 'Exercise Break',
        description: 'Quick gym session to clear mind and reduce stress',
        startTime: baseDate.add(const Duration(hours: 18)), // 6:00 PM
        endTime: baseDate.add(
          const Duration(hours: 18, minutes: 45),
        ), // 6:45 PM
        isProductiveActivity: false,
        color: '#FF5722', // Deep Orange
      ),
      CalendarEvent(
        id: '9',
        title: 'Dinner',
        description: 'Nutritious dinner to fuel evening study',
        startTime: baseDate.add(const Duration(hours: 19)), // 7:00 PM
        endTime: baseDate.add(
          const Duration(hours: 19, minutes: 45),
        ), // 7:45 PM
        isProductiveActivity: false,
        color: '#FF5722', // Deep Orange
      ),
      CalendarEvent(
        id: '10',
        title: 'Evening Review',
        description: 'Review notes and create flashcards for tomorrow',
        startTime: baseDate.add(const Duration(hours: 20)), // 8:00 PM
        endTime: baseDate.add(
          const Duration(hours: 21, minutes: 30),
        ), // 9:30 PM
        isProductiveActivity: true,
        color: '#E91E63', // Pink
      ),
      CalendarEvent(
        id: '11',
        title: 'Wind Down Time',
        description: 'Reading, meditation, or light entertainment before bed',
        startTime: baseDate.add(
          const Duration(hours: 21, minutes: 30),
        ), // 9:30 PM
        endTime: baseDate.add(
          const Duration(hours: 22, minutes: 30),
        ), // 10:30 PM
        isProductiveActivity: false,
        color: '#795548', // Brown
      ),
    ];
  }

  // Getters
  List<String> get deviceCalendars => _deviceCalendars;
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

      // Use only mock data instead of device calendar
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
    return _events
        .where(
          (event) =>
              isSameDay(event.startTime, day) || isSameDay(event.endTime, day),
        )
        .toList();
  }

  // Get productive time stats for today
  Map<String, dynamic> getTodayProductiveStats() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final todayEvents =
        _events
            .where(
              (e) => isSameDay(e.startTime, today) && e.isProductiveActivity,
            )
            .toList();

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
      'completionPercentage':
          plannedMinutes > 0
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
      'Study Session',
      'Exercise',
      'Reading',
      'Meditation',
      'Project Work',
      'Class',
      'Learning',
      'Practice',
    ];

    final colors = [
      '#6750A4',
      '#4CAF50',
      '#03A9F4',
      '#FF9800',
      '#E91E63',
      '#9C27B0',
      '#3F51B5',
      '#009688',
    ];

    for (int i = 0; i < 7; i++) {
      final day = weekStart.add(Duration(days: i));

      // Generate 2-4 events per day
      final numEvents = 2 + random.nextInt(3);

      for (int j = 0; j < numEvents; j++) {
        final startHour = 8 + random.nextInt(12); // 8 AM to 8 PM
        final durationHours = 1 + random.nextInt(2); // 1-2 hours

        final activity =
            productiveActivities[random.nextInt(productiveActivities.length)];
        final color = colors[random.nextInt(colors.length)];

        events.add(
          CalendarEvent(
            id: 'mock${events.length + 1}',
            title: activity,
            description: 'Generated productive activity',
            startTime: DateTime(day.year, day.month, day.day, startHour),
            endTime: DateTime(
              day.year,
              day.month,
              day.day,
              startHour + durationHours,
            ),
            isProductiveActivity: true,
            color: color,
          ),
        );
      }
    }

    return events;
  }
}
