import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/calendar_event.dart';
import '../models/app_usage_data.dart';

// New enum for activity categories
enum ActivityCategory {
  sleep,
  work,
  study,
  exercise,
  social,
  entertainment,
  meals,
  commute,
  personal,
  screenTime,
  idle,
}

// Activity data model for the clock
class ActivitySegment {
  final ActivityCategory category;
  final DateTime startTime;
  final DateTime endTime;
  final String? label;
  final Color color;

  ActivitySegment({
    required this.category,
    required this.startTime,
    required this.endTime,
    this.label,
    required this.color,
  });

  int get durationInMinutes => endTime.difference(startTime).inMinutes;
  double get startPercentage =>
      (startTime.hour * 60 + startTime.minute) / (24 * 60);
  double get endPercentage => (endTime.hour * 60 + endTime.minute) / (24 * 60);
}

class DayActivityClock extends StatefulWidget {
  final int totalScreenMinutes;
  final int productiveMinutes;
  final double size;
  final List<CalendarEvent> events;
  final List<AppUsageData>? appUsageData;

  const DayActivityClock({
    super.key,
    required this.totalScreenMinutes,
    required this.productiveMinutes,
    required this.events,
    this.size = 280,
    this.appUsageData,
  });

  @override
  State<DayActivityClock> createState() => _DayActivityClockState();
}

class _DayActivityClockState extends State<DayActivityClock> {
  late Timer _timer;
  DateTime _currentTime = DateTime.now();

  @override
  void initState() {
    super.initState();
    // Update every 30 seconds for more responsive time indicator movement
    _timer = Timer.periodic(const Duration(seconds: 30), (timer) {
      setState(() {
        _currentTime = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    // Use _currentTime instead of DateTime.now() for consistent updates
    final now = _currentTime;
    final minutesPassed = now.hour * 60 + now.minute;
    final dayProgress = minutesPassed / (24 * 60);
    
    // Convert to 12-hour clock position for the time indicator
    // Since the clock face shows "12" at top and "6" at bottom, we need 12-hour positioning
    final hour12 = now.hour % 12; // Convert 24-hour to 12-hour
    final minutesIn12Hour = hour12 * 60 + now.minute;
    final progress12Hour = minutesIn12Hour / (12 * 60);

    // Generate activity segments from events and usage data
    final activitySegments = _generateActivitySegments(context);

    // Find current and next activities
    final currentActivity = _getCurrentActivity(activitySegments, now);
    final nextActivity = _getNextActivity(activitySegments, now);

    final timeFormat = DateFormat('h:mm a');
    final currentTimeString = timeFormat.format(now);

    return Container(
      width: widget.size,
      height: widget.size,
      padding: const EdgeInsets.all(4),
      child: Stack(
        children: [
          // Background circle
          Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.surfaceContainerHighest.withOpacity(0.1),
              border: Border.all(
                color: colorScheme.outline.withOpacity(0.2),
                width: 1,
              ),
            ),
          ),

          // Activity segments
          CustomPaint(
            size: Size(widget.size, widget.size),
            painter: ActivityClockPainter(
              activitySegments: activitySegments,
              dayProgress: dayProgress,
              currentTime: now,
            ),
          ),

          // Current time indicator - this now moves as time passes
          Positioned(
            top: widget.size / 2,
            left: widget.size / 2,
            child: Transform.translate(
              offset: _positionOnCircle(
                widget.size / 2 - 16,
                progress12Hour * 2 * pi - pi / 2,
              ),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colorScheme.surface, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.primary.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.access_time,
                  color: colorScheme.onPrimary,
                  size: 16,
                ),
              ),
            ),
          ),

          // Center content
          Center(
            child: Container(
              width: widget.size * 0.55,
              height: widget.size * 0.55,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    currentTimeString,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (currentActivity != null) ...[
                    Text(
                      'Currently',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 9,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        currentActivity.label ?? _getActivityLabel(currentActivity.category),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: currentActivity.color,
                          fontSize: 13,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ] else ...[
                    Text(
                      'Currently',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 9,
                      ),
                    ),
                    Text(
                      'Free Time',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  if (nextActivity != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      'Next: ${nextActivity.label ?? _getActivityLabel(nextActivity.category)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 9,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      timeFormat.format(nextActivity.startTime),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: nextActivity.color,
                        fontSize: 9,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Hour marks and labels
          ...List.generate(24, (index) {
            final angle = index * (pi / 12) - (pi / 2);
            final isMainHour = index % 6 == 0; // 12, 6 AM/PM
            final isMajorHour = index % 3 == 0; // Every 3 hours

            return Positioned(
              top: widget.size / 2,
              left: widget.size / 2,
              child: Transform.translate(
                offset: _positionOnCircle(
                  widget.size / 2 - (isMainHour ? 20 : 16),
                  angle,
                ),
                child: Container(
                  width: isMainHour ? 6 : (isMajorHour ? 4 : 2),
                  height: isMainHour ? 6 : (isMajorHour ? 4 : 2),
                  decoration: BoxDecoration(
                    color:
                        isMainHour
                            ? colorScheme.primary
                            : colorScheme.onSurfaceVariant.withOpacity(
                              isMajorHour ? 0.7 : 0.3,
                            ),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),

          // Hour labels for main hours (12, 6)
          ...List.generate(2, (index) {
            final hours = [12, 6];
            final labels = ['12', '6'];
            final angle = hours[index] * (pi / 6) - (pi / 2);
            return Positioned(
              top: widget.size / 2,
              left: widget.size / 2,
              child: Transform.translate(
                offset: _positionOnCircle(widget.size / 2 - 35, angle),
                child: Container(
                  width: 20,
                  height: 16,
                  alignment: Alignment.center,
                  child: Text(
                    labels[index],
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                      color: colorScheme.primary,
                    ),
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  List<ActivitySegment> _generateActivitySegments(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final segments = <ActivitySegment>[];
    final today = DateTime.now();

    // Add sleep periods - split overnight sleep into two segments to avoid midnight wraparound
    // First segment: 11 PM to midnight (same day)
    final sleepStart1 = DateTime(today.year, today.month, today.day - 1, 23, 0);
    final sleepEnd1 = DateTime(today.year, today.month, today.day, 0, 0);
    
    // Second segment: midnight to 8 AM (current day)
    final sleepStart2 = DateTime(today.year, today.month, today.day, 0, 0);
    final sleepEnd2 = DateTime(today.year, today.month, today.day, 8, 0);

    // Only add the current day sleep portion (midnight to 8 AM)
    segments.add(
      ActivitySegment(
        category: ActivityCategory.sleep,
        startTime: sleepStart2,
        endTime: sleepEnd2,
        label: 'Sleep',
        color: Colors.indigo.shade300,
      ),
    );

    // Convert calendar events to activity segments
    final calendarSegments = <ActivitySegment>[];
    for (final event in widget.events) {
      final category = _categorizeEvent(event);
      final segment = ActivitySegment(
        category: category,
        startTime: event.startTime,
        endTime: event.endTime,
        label: event.title,
        color: _getCategoryColor(category, colorScheme),
      );
      calendarSegments.add(segment);
      segments.add(segment);
    }

    // Add screen time segments only in gaps between calendar events
    if (widget.totalScreenMinutes > 0 && widget.appUsageData != null) {
      _addScreenTimeSegments(segments, colorScheme, calendarSegments);
    }

    // Sort segments by start time
    segments.sort((a, b) => a.startTime.compareTo(b.startTime));

    return segments;
  }

  void _addScreenTimeSegments(
    List<ActivitySegment> segments,
    ColorScheme colorScheme,
    List<ActivitySegment> calendarSegments,
  ) {
    final socialMediaTime =
        widget.appUsageData
            ?.where((app) => app.isSocialMedia)
            .fold<int>(0, (sum, app) => sum + app.usageTimeInMinutes) ??
        0;

    if (socialMediaTime > 0) {
      final today = DateTime.now();
      
      // Find gaps between calendar events where we can add screen time
      final availableSlots = _findAvailableTimeSlots(calendarSegments, today);
      
      // Distribute screen time more intelligently in available slots
      int remainingTime = socialMediaTime;
      
      for (final slot in availableSlots) {
        if (remainingTime <= 0) break;
        
        final slotDuration = slot[1].difference(slot[0]).inMinutes;
        final usageInSlot = (remainingTime > slotDuration) 
            ? slotDuration.clamp(10, 45) // Use 10-45 min per slot
            : remainingTime;
        
        if (usageInSlot >= 10) { // Only add if at least 10 minutes
          final endTime = slot[0].add(Duration(minutes: usageInSlot));
          
          segments.add(
            ActivitySegment(
              category: ActivityCategory.social,
              startTime: slot[0],
              endTime: endTime,
              label: 'Social Media',
              color: colorScheme.secondary,
            ),
          );
          
          remainingTime -= usageInSlot;
        }
      }
    }
  }

  // Helper method to find available time slots between calendar events
  List<List<DateTime>> _findAvailableTimeSlots(
    List<ActivitySegment> calendarSegments,
    DateTime today,
  ) {
    final slots = <List<DateTime>>[];
    final sortedEvents = List<ActivitySegment>.from(calendarSegments);
    sortedEvents.sort((a, b) => a.startTime.compareTo(b.startTime));
    
    // Define typical screen time periods to look for gaps
    final potentialSlots = [
      [DateTime(today.year, today.month, today.day, 8, 45), DateTime(today.year, today.month, today.day, 9, 0)], // After morning routine
      [DateTime(today.year, today.month, today.day, 10, 30), DateTime(today.year, today.month, today.day, 10, 45)], // After tutorial
      [DateTime(today.year, today.month, today.day, 15, 0), DateTime(today.year, today.month, today.day, 15, 15)], // After presentation
      [DateTime(today.year, today.month, today.day, 16, 15), DateTime(today.year, today.month, today.day, 16, 30)], // After team meeting
      [DateTime(today.year, today.month, today.day, 17, 30), DateTime(today.year, today.month, today.day, 18, 0)], // After code review
      [DateTime(today.year, today.month, today.day, 19, 0), DateTime(today.year, today.month, today.day, 19, 30)], // After dinner
      [DateTime(today.year, today.month, today.day, 21, 30), DateTime(today.year, today.month, today.day, 22, 30)], // Evening
    ];
    
    for (final potentialSlot in potentialSlots) {
      final startTime = potentialSlot[0];
      final endTime = potentialSlot[1];
      
      // Check if this slot conflicts with any calendar event
      bool hasConflict = false;
      for (final event in sortedEvents) {
        if ((startTime.isBefore(event.endTime) && endTime.isAfter(event.startTime))) {
          hasConflict = true;
          break;
        }
      }
      
      if (!hasConflict) {
        slots.add([startTime, endTime]);
      }
    }
    
    return slots;
  }

  ActivityCategory _categorizeEvent(CalendarEvent event) {
    final title = event.title.toLowerCase();
    final description = event.description.toLowerCase();
    final content = '$title $description';

    if (content.contains('gym') ||
        content.contains('workout') ||
        content.contains('exercise') ||
        content.contains('run') ||
        content.contains('fitness')) {
      return ActivityCategory.exercise;
    }

    if (content.contains('class') ||
        content.contains('lecture') ||
        content.contains('study') ||
        content.contains('tutorial') ||
        content.contains('comp') ||
        content.contains('homework') ||
        content.contains('assignment') ||
        content.contains('preparation') ||
        content.contains('prep') ||
        content.contains('rehearsal')) {
      return ActivityCategory.study;
    }

    if (content.contains('presentation') ||
        content.contains('demo') ||
        content.contains('meeting') ||
        content.contains('work') ||
        content.contains('office') ||
        content.contains('review') ||
        content.contains('debrief')) {
      return ActivityCategory.work;
    }

    if (content.contains('lunch') ||
        content.contains('dinner') ||
        content.contains('breakfast') ||
        content.contains('meal') ||
        content.contains('eat') ||
        content.contains('break')) {
      return ActivityCategory.meals;
    }

    if (content.contains('commute') ||
        content.contains('drive') ||
        content.contains('bus') ||
        content.contains('train') ||
        content.contains('travel')) {
      return ActivityCategory.commute;
    }

    if (content.contains('personal') ||
        content.contains('wind down') ||
        content.contains('relax') ||
        content.contains('routine') ||
        content.contains('sleep') ||
        content.contains('bed')) {
      return ActivityCategory.personal;
    }

    return event.isProductiveActivity
        ? ActivityCategory.work
        : ActivityCategory.personal;
  }

  Color _getCategoryColor(ActivityCategory category, ColorScheme colorScheme) {
    switch (category) {
      case ActivityCategory.sleep:
        return Colors.indigo.shade300;
      case ActivityCategory.work:
        return colorScheme.primary;
      case ActivityCategory.study:
        return Colors.blue.shade400;
      case ActivityCategory.exercise:
        return Colors.green.shade400;
      case ActivityCategory.social:
        return colorScheme.secondary;
      case ActivityCategory.entertainment:
        return Colors.purple.shade300;
      case ActivityCategory.meals:
        return Colors.orange.shade300;
      case ActivityCategory.commute:
        return Colors.brown.shade300;
      case ActivityCategory.personal:
        return colorScheme.tertiary;
      case ActivityCategory.screenTime:
        return colorScheme.error;
      case ActivityCategory.idle:
        return colorScheme.surfaceContainerHighest;
    }
  }

  String _getActivityLabel(ActivityCategory category) {
    switch (category) {
      case ActivityCategory.sleep:
        return 'Sleeping';
      case ActivityCategory.work:
        return 'Working';
      case ActivityCategory.study:
        return 'Studying';
      case ActivityCategory.exercise:
        return 'Exercise';
      case ActivityCategory.social:
        return 'Social Media';
      case ActivityCategory.entertainment:
        return 'Entertainment';
      case ActivityCategory.meals:
        return 'Meal Time';
      case ActivityCategory.commute:
        return 'Commuting';
      case ActivityCategory.personal:
        return 'Personal Time';
      case ActivityCategory.screenTime:
        return 'Screen Time';
      case ActivityCategory.idle:
        return 'Free Time';
    }
  }

  ActivitySegment? _getCurrentActivity(
    List<ActivitySegment> segments,
    DateTime now,
  ) {
    // First, prioritize calendar events (real events) that are currently happening
    final currentCalendarSegments = segments.where((segment) => 
      now.isAfter(segment.startTime) && 
      now.isBefore(segment.endTime) &&
      segment.label != null &&
      segment.label != 'Social Media' &&
      segment.category != ActivityCategory.social
    ).toList();
    
    if (currentCalendarSegments.isNotEmpty) {
      // If multiple calendar events overlap, return the most recently started one
      currentCalendarSegments.sort((a, b) => b.startTime.compareTo(a.startTime));
      return currentCalendarSegments.first;
    }
    
    // If no calendar events, fall back to any current segment including social media
    for (final segment in segments) {
      if (now.isAfter(segment.startTime) && now.isBefore(segment.endTime)) {
        return segment;
      }
    }
    return null;
  }

  ActivitySegment? _getNextActivity(
    List<ActivitySegment> segments,
    DateTime now,
  ) {
    // First, try to find calendar events (real events) that are upcoming
    final calendarSegments = segments.where((segment) => 
      segment.startTime.isAfter(now) && 
      segment.label != null && 
      segment.label != 'Social Media' &&
      segment.category != ActivityCategory.social
    ).toList();
    
    if (calendarSegments.isNotEmpty) {
      calendarSegments.sort((a, b) => a.startTime.compareTo(b.startTime));
      return calendarSegments.first;
    }
    
    // If no calendar events, fall back to any upcoming segment
    for (final segment in segments) {
      if (segment.startTime.isAfter(now)) {
        return segment;
      }
    }
    return null;
  }

  Offset _positionOnCircle(double radius, double angle) {
    return Offset(radius * cos(angle), radius * sin(angle));
  }
}

class ActivityClockPainter extends CustomPainter {
  final List<ActivitySegment> activitySegments;
  final double dayProgress;
  final DateTime currentTime;

  ActivityClockPainter({
    required this.activitySegments,
    required this.dayProgress,
    required this.currentTime,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 8;

    // Draw activity segments
    for (final segment in activitySegments) {
      _drawActivitySegment(canvas, center, radius, segment);
    }

    // Draw progress indicator for current time
    _drawTimeProgress(canvas, center, radius);
  }

  void _drawActivitySegment(
    Canvas canvas,
    Offset center,
    double radius,
    ActivitySegment segment,
  ) {
    final now = currentTime;
    final isInPast = segment.endTime.isBefore(now);
    final isOngoing =
        now.isAfter(segment.startTime) && now.isBefore(segment.endTime);
    final isInFuture = segment.startTime.isAfter(now);

    // Determine opacity and style based on time relationship
    Color segmentColor = segment.color;
    double strokeWidth = 16;

    if (isInPast) {
      // Past events: full opacity, solid
      segmentColor = segment.color;
      strokeWidth = 16;
    } else if (isOngoing) {
      // Current events: bright and bold
      segmentColor = segment.color;
      strokeWidth = 20;
    } else if (isInFuture) {
      // Future events: grayed out and thinner
      segmentColor = segment.color.withOpacity(0.4);
      strokeWidth = 12;
    }

    final paint =
        Paint()
          ..color = segmentColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;

    // Calculate angles (starting from top, going clockwise)
    final startAngle = segment.startPercentage * 2 * pi - pi / 2;
    final sweepAngle =
        (segment.endPercentage - segment.startPercentage) * 2 * pi;

    // Only draw if the segment has a meaningful duration
    if (sweepAngle > 0.001) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        sweepAngle,
        false,
        paint,
      );

      // Add a subtle pattern for future events
      if (isInFuture) {
        final dashPaint =
            Paint()
              ..color = segment.color.withOpacity(0.2)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2;

        // Draw dashed line for future events
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius + 8),
          startAngle,
          sweepAngle,
          false,
          dashPaint,
        );
      }
    }
  }

  void _drawTimeProgress(Canvas canvas, Offset center, double radius) {
    // Draw a subtle background circle for the full day
    final backgroundPaint =
        Paint()
          ..color = Colors.grey.withOpacity(0.1)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    canvas.drawCircle(center, radius + 10, backgroundPaint);

    // Draw progress arc for time elapsed today
    final progressPaint =
        Paint()
          ..color = Colors.grey.withOpacity(0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius + 10),
      -pi / 2, // Start from top
      dayProgress * 2 * pi, // Progress arc
      false,
      progressPaint,
    );

    // Note: Removed the red needle indicator as the blue circle indicator 
    // in the main widget already shows the current time correctly
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
