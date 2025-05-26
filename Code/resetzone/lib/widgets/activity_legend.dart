import 'package:flutter/material.dart';
import 'day_activity_clock.dart';

class ActivityLegend extends StatelessWidget {
  const ActivityLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    final activities = [
      _ActivityLegendItem(
        category: ActivityCategory.sleep,
        color: Colors.indigo.shade300,
        label: 'Sleep',
        icon: Icons.bedtime,
      ),
      _ActivityLegendItem(
        category: ActivityCategory.work,
        color: colorScheme.primary,
        label: 'Work',
        icon: Icons.work_outline,
      ),
      _ActivityLegendItem(
        category: ActivityCategory.study,
        color: Colors.blue.shade400,
        label: 'Study',
        icon: Icons.school_outlined,
      ),
      _ActivityLegendItem(
        category: ActivityCategory.exercise,
        color: Colors.green.shade400,
        label: 'Exercise',
        icon: Icons.fitness_center,
      ),
      _ActivityLegendItem(
        category: ActivityCategory.social,
        color: colorScheme.secondary,
        label: 'Social Media',
        icon: Icons.phone_android,
      ),
      _ActivityLegendItem(
        category: ActivityCategory.meals,
        color: Colors.orange.shade300,
        label: 'Meals',
        icon: Icons.restaurant,
      ),
      _ActivityLegendItem(
        category: ActivityCategory.commute,
        color: Colors.brown.shade300,
        label: 'Commute',
        icon: Icons.directions_car,
      ),
      _ActivityLegendItem(
        category: ActivityCategory.personal,
        color: colorScheme.tertiary,
        label: 'Personal',
        icon: Icons.person_outline,
      ),
    ];

    return Card(
      elevation: 0,
      color: colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.palette_outlined,
                  color: colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  'Activity Legend',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: activities.map((activity) => _buildLegendItem(
                context,
                activity.color,
                activity.label,
                activity.icon,
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegendItem(
    BuildContext context,
    Color color,
    String label,
    IconData icon,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Icon(
            icon,
            color: color,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w500,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ActivityLegendItem {
  final ActivityCategory category;
  final Color color;
  final String label;
  final IconData icon;

  _ActivityLegendItem({
    required this.category,
    required this.color,
    required this.label,
    required this.icon,
  });
} 