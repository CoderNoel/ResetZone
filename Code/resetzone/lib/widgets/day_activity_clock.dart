import 'dart:math';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/calendar_event.dart';

class DayActivityClock extends StatelessWidget {
  final int totalScreenMinutes;
  final int productiveMinutes;
  final double size;
  final List<CalendarEvent> events;
  
  const DayActivityClock({
    super.key,
    required this.totalScreenMinutes,
    required this.productiveMinutes,
    required this.events,
    this.size = 280,
  });

  @override
  Widget build(BuildContext context) {
    // Color scheme from theme
    final colorScheme = Theme.of(context).colorScheme;
    
    // Calculate total minutes in a day
    const totalMinutesInDay = 24 * 60;
    
    // Current time factor (position in day from 0.0 to 1.0)
    final now = DateTime.now();
    final minutesPassed = now.hour * 60 + now.minute;
    final dayProgress = minutesPassed / totalMinutesInDay;
    
    // Format time string
    final timeFormat = DateFormat('h:mm a');
    final currentTimeString = timeFormat.format(now);

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(4),
      child: Stack(
        children: [
          // Background circle
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
            ),
          ),
          
          // Productive time arcs
          CustomPaint(
            size: Size(size, size),
            painter: ClockArcPainter(
              events: events,
              dayProgress: dayProgress,
              screenTimeColor: colorScheme.tertiary,
              productiveTimeColor: colorScheme.primary,
              idleColor: Colors.transparent,
            ),
          ),
          
          // Current time indicator
          Positioned(
            top: size / 2,
            left: size / 2,
            child: Transform.translate(
              offset: _positionOnCircle(size / 2 - 12, dayProgress * 2 * pi - pi / 2),
              child: Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colorScheme.surface,
                    width: 4,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: colorScheme.shadow.withOpacity(0.3),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Center content
          Center(
            child: Container(
              width: size * 0.65,
              height: size * 0.65,
              decoration: BoxDecoration(
                color: colorScheme.surface,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    currentTimeString,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Balance',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildLegendItem(
                        context, 
                        colorScheme.primary, 
                        '$productiveMinutes min',
                        'Productive'
                      ),
                      const SizedBox(width: 12),
                      _buildLegendItem(
                        context, 
                        colorScheme.tertiary, 
                        '$totalScreenMinutes min',
                        'Screen Time'
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Hour marks
          ...List.generate(12, (index) {
            final angle = index * (pi / 6) - (pi / 2);
            return Positioned(
              top: size / 2,
              left: size / 2,
              child: Transform.translate(
                offset: _positionOnCircle(size / 2 - 12, angle),
                child: Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: index % 3 == 0 
                        ? colorScheme.onSurfaceVariant
                        : colorScheme.onSurfaceVariant.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          }),
          
          // Hour labels (for major hours)
          ...List.generate(4, (index) {
            final hours = [12, 3, 6, 9];
            final angle = hours[index] * (pi / 6) - (pi / 2);
            return Positioned(
              top: size / 2,
              left: size / 2,
              child: Transform.translate(
                offset: _positionOnCircle(size / 2 - 28, angle),
                child: Container(
                  width: 28,
                  height: 20,
                  alignment: Alignment.center,
                  child: Text(
                    '${hours[index]}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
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
  
  Offset _positionOnCircle(double radius, double angle) {
    return Offset(
      radius * cos(angle),
      radius * sin(angle),
    );
  }
  
  Widget _buildLegendItem(
    BuildContext context,
    Color color,
    String value,
    String label,
  ) {
    return Column(
      children: [
        Row(
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
            Text(
              value,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class ClockArcPainter extends CustomPainter {
  final List<CalendarEvent> events;
  final double dayProgress;
  final Color screenTimeColor;
  final Color productiveTimeColor;
  final Color idleColor;
  
  ClockArcPainter({
    required this.events,
    required this.dayProgress,
    required this.screenTimeColor,
    required this.productiveTimeColor,
    required this.idleColor,
  });
  
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 4;
    
    // Draw screen time arc
    final screenTimePaint = Paint()
      ..color = screenTimeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    
    // Screen time is represented as a percentage of the day so far
    const totalMinutesInDay = 24 * 60;
    const totalMinutesPast8am = 16 * 60; // 16 hours from 8 AM to midnight
    
    // Calculate screen time percentage (relative to active hours, not full day)
    final screenTimePerc = min(1.0, events.isEmpty
        ? 0.0
        : events.fold<int>(
            0, (sum, e) => sum + e.durationInMinutes) / totalMinutesPast8am);
    
    // Draw from -90 degrees (12 o'clock position) for screenTimePerc * 2π radians
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -pi / 2, // Start from top (12 o'clock)
      screenTimePerc * 2 * pi, // Arc angle
      false,
      screenTimePaint,
    );
    
    // Draw productive time arcs
    final productiveTimePaint = Paint()
      ..color = productiveTimeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    
    // Draw productive time segments
    for (final event in events.where((e) => e.isProductiveActivity)) {
      // Convert event times to percentage of day (0.0 to 1.0)
      final startPerc = _timeToPercentage(event.startTime);
      final endPerc = _timeToPercentage(event.endTime);
      
      // Draw the productive time arc
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -pi / 2 + startPerc * 2 * pi, // Start angle
        (endPerc - startPerc) * 2 * pi, // Arc angle
        false,
        productiveTimePaint,
      );
    }
  }

  // Convert a DateTime to a percentage of the day (0.0 to 1.0)
  double _timeToPercentage(DateTime time) {
    return (time.hour * 60 + time.minute) / (24 * 60);
  }
  
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
} 