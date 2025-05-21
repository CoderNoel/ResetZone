import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class UsageProgressRing extends StatelessWidget {
  final int usedMinutes;
  final int goalMinutes;
  final double size;
  final bool showText;
  final Widget? centerWidget;
  final VoidCallback? onTap;
  
  const UsageProgressRing({
    super.key,
    required this.usedMinutes,
    required this.goalMinutes,
    this.size = 140,
    this.showText = true,
    this.centerWidget,
    this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final percentage = goalMinutes > 0 
        ? (usedMinutes / goalMinutes).clamp(0.0, 1.0)
        : 0.0;
        
    final isOverGoal = usedMinutes > goalMinutes;
    
    final colorScheme = Theme.of(context).colorScheme;
    
    final progressColor = isOverGoal 
        ? colorScheme.error
        : usedMinutes > (goalMinutes * 0.8)
            ? colorScheme.tertiary
            : colorScheme.primary;
    
    return GestureDetector(
      onTap: onTap,
      child: CircularPercentIndicator(
        radius: size / 2,
        lineWidth: 14.0,
        percent: percentage,
        backgroundColor: colorScheme.surfaceContainerHighest,
        progressColor: progressColor,
        circularStrokeCap: CircularStrokeCap.round,
        animation: true,
        animationDuration: 1000,
        center: centerWidget ?? (showText 
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$usedMinutes',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    color: isOverGoal ? colorScheme.error : colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'min',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'of $goalMinutes min goal',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ) 
          : null
        ),
      ),
    );
  }
} 