class CalendarEvent {
  final String id;
  final String title;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final bool isProductiveActivity;
  final String color;
  final String source; // 'device_calendar' or 'reset_zone'

  CalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.startTime,
    required this.endTime,
    this.isProductiveActivity = true,
    this.color = '#6750A4', // Default to app primary color
    this.source = 'reset_zone',
  });

  // Duration in minutes
  int get durationInMinutes => 
      endTime.difference(startTime).inMinutes;

  // Check if event is happening now
  bool get isHappeningNow {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  // Check if event is completed
  bool get isCompleted => DateTime.now().isAfter(endTime);

  // Check if event is upcoming
  bool get isUpcoming => DateTime.now().isBefore(startTime);

  // Create a copy with modified values
  CalendarEvent copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    bool? isProductiveActivity,
    String? color,
    String? source,
  }) {
    return CalendarEvent(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      isProductiveActivity: isProductiveActivity ?? this.isProductiveActivity,
      color: color ?? this.color,
      source: source ?? this.source,
    );
  }
} 