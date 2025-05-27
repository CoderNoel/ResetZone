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
                dayProgress * 2 * pi - pi / 2,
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
                  const SizedBox(height: 4),
                  if (currentActivity != null) ...[
                    Text(
                      'Currently',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                    Text(
                      _getActivityLabel(currentActivity.category),
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: currentActivity.color,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ] else ...[
                    Text(
                      'Free Time',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                  if (nextActivity != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Next: ${_getActivityLabel(nextActivity.category)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    Text(
                      timeFormat.format(nextActivity.startTime),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: nextActivity.color,
                        fontSize: 10,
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

    // Add sleep periods (assuming 11 PM - 7 AM)
    final today = DateTime.now();
    final sleepStart = DateTime(today.year, today.month, today.day - 1, 23, 0);
    final sleepEnd = DateTime(today.year, today.month, today.day, 7, 0);

    if (sleepEnd.isAfter(DateTime.now().subtract(const Duration(days: 1)))) {
      segments.add(
        ActivitySegment(
          category: ActivityCategory.sleep,
          startTime: sleepStart,
          endTime: sleepEnd,
          label: 'Sleep',
          color: Colors.indigo.shade300,
        ),
      );
    }

    // Convert calendar events to activity segments
    for (final event in widget.events) {
      final category = _categorizeEvent(event);
      segments.add(
        ActivitySegment(
          category: category,
          startTime: event.startTime,
          endTime: event.endTime,
          label: event.title,
          color: _getCategoryColor(category, colorScheme),
        ),
      );
    }

    // Add screen time segments (distributed throughout the day)
    if (widget.totalScreenMinutes > 0 && widget.appUsageData != null) {
      _addScreenTimeSegments(segments, colorScheme);
    }

    // Sort segments by start time
    segments.sort((a, b) => a.startTime.compareTo(b.startTime));

    return segments;
  }

  void _addScreenTimeSegments(
    List<ActivitySegment> segments,
    ColorScheme colorScheme,
  ) {
    // Add social media and entertainment as distinct segments
    final socialMediaTime =
        widget.appUsageData
            ?.where((app) => app.isSocialMedia)
            .fold<int>(0, (sum, app) => sum + app.usageTimeInMinutes) ??
        0;

    if (socialMediaTime > 0) {
      // Distribute social media usage across typical usage periods
      final usagePeriods = [
        [8, 0, 30], // Morning scroll
        [12, 30, 20], // Lunch break
        [18, 0, 40], // Evening
        [21, 0, socialMediaTime - 90], // Night
      ];

      for (final period in usagePeriods) {
        if (period[2] > 0) {
          final start = DateTime(
            DateTime.now().year,
            DateTime.now().month,
            DateTime.now().day,
            period[0],
            period[1],
          );
          final end = start.add(Duration(minutes: period[2]));

          segments.add(
            ActivitySegment(
              category: ActivityCategory.social,
              startTime: start,
              endTime: end,
              label: 'Social Media',
              color: colorScheme.secondary,
            ),
          );
        }
      }
    }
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
        content.contains('homework') ||
        content.contains('assignment')) {
      return ActivityCategory.study;
    }

    if (content.contains('work') ||
        content.contains('meeting') ||
        content.contains('office')) {
      return ActivityCategory.work;
    }

    if (content.contains('lunch') ||
        content.contains('dinner') ||
        content.contains('breakfast') ||
        content.contains('meal') ||
        content.contains('eat')) {
      return ActivityCategory.meals;
    }

    if (content.contains('commute') ||
        content.contains('drive') ||
        content.contains('bus') ||
        content.contains('train') ||
        content.contains('travel')) {
      return ActivityCategory.commute;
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

    // Draw a prominent current time indicator line
    final timeIndicatorPaint =
        Paint()
          ..color = Colors.red.withOpacity(0.8)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round;

    final timeAngle = dayProgress * 2 * pi - pi / 2;
    final startRadius = radius - 20;
    final endRadius = radius + 15;

    final startPoint = Offset(
      center.dx + startRadius * cos(timeAngle),
      center.dy + startRadius * sin(timeAngle),
    );

    final endPoint = Offset(
      center.dx + endRadius * cos(timeAngle),
      center.dy + endRadius * sin(timeAngle),
    );

    canvas.drawLine(startPoint, endPoint, timeIndicatorPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
