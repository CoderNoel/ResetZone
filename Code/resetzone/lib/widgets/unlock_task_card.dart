import 'package:flutter/material.dart';
import '../services/intervention_service.dart';
import '../theme/app_theme.dart';

class UnlockTaskCard extends StatelessWidget {
  final UnlockTask task;
  final VoidCallback? onComplete;
  final VoidCallback? onSkip;
  final bool showSkip;
  
  const UnlockTaskCard({
    super.key,
    required this.task,
    this.onComplete,
    this.onSkip,
    this.showSkip = false,
  });
  
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _getTypeColor(task.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    _getTypeIcon(task.type),
                    color: _getTypeColor(task.type),
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${task.durationSeconds} seconds',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              task.description,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (showSkip && onSkip != null)
                  OutlinedButton(
                    onPressed: onSkip,
                    child: const Text('Skip'),
                  ),
                if (showSkip && onSkip != null)
                  const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onComplete,
                    child: const Text('Start Task'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  IconData _getTypeIcon(UnlockTaskType type) {
    switch (type) {
      case UnlockTaskType.breathing:
        return Icons.air;
      case UnlockTaskType.memory:
        return Icons.memory;
      case UnlockTaskType.logic:
        return Icons.calculate;
      case UnlockTaskType.reflection:
        return Icons.self_improvement;
    }
  }
  
  Color _getTypeColor(UnlockTaskType type) {
    switch (type) {
      case UnlockTaskType.breathing:
        return const Color(0xFF8E9FFC); // Light blue
      case UnlockTaskType.memory:
        return const Color(0xFFFFB74D); // Orange
      case UnlockTaskType.logic:
        return const Color(0xFF4DB6AC); // Teal
      case UnlockTaskType.reflection:
        return const Color(0xFF9575CD); // Purple
    }
  }
} 