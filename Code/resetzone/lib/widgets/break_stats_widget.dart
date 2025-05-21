import 'package:flutter/material.dart';
import '../models/break_stats.dart';

class BreakStatsWidget extends StatelessWidget {
  final BreakStats stats;
  final List<BreakAchievement> achievements;

  const BreakStatsWidget({
    super.key, 
    required this.stats, 
    required this.achievements,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Break statistics title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Text(
            'Break Statistics',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),

        // Break statistics card
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Today\'s Data',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildStatRow(
                    context, 
                    'Breaks Taken Today', 
                    '${stats.breaksTakenToday} times', 
                    Icons.repeat,
                  ),
                  const SizedBox(height: 12),
                  _buildStatRow(
                    context, 
                    'Consecutive Days', 
                    '${stats.consecutiveBreaks} days', 
                    Icons.calendar_month,
                  ),
                  const Divider(height: 32),
                  Row(
                    children: [
                      Icon(
                        Icons.history,
                        color: theme.colorScheme.secondary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Historical Data',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  _buildStatRow(
                    context, 
                    'Total Breaks', 
                    '${stats.totalBreaksTaken} times', 
                    Icons.access_time,
                  ),
                  const SizedBox(height: 12),
                  _buildStatRow(
                    context, 
                    'Total Break Time', 
                    '${stats.totalBreakTimeMinutes} minutes', 
                    Icons.timer,
                  ),
                  const SizedBox(height: 12),
                  _buildStatRow(
                    context, 
                    'Points Earned', 
                    '${stats.totalPointsEarned} points', 
                    Icons.stars,
                  ),
                ],
              ),
            ),
          ),
        ),

        // Achievements title
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
          child: Row(
            children: [
              Text(
                'Break Achievements',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              const Spacer(),
              Text(
                '${achievements.where((a) => a.isUnlocked).length}/${achievements.length}',
                style: TextStyle(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 16),
            ],
          ),
        ),

        // Achievements list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemCount: achievements.length,
            itemBuilder: (context, index) {
              final achievement = achievements[index];
              return _buildAchievementCard(context, achievement);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStatRow(BuildContext context, String label, String value, IconData icon) {
    final theme = Theme.of(context);
    
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: theme.colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 12),
        Text(
          label,
          style: theme.textTheme.bodyLarge,
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  Widget _buildAchievementCard(BuildContext context, BreakAchievement achievement) {
    final theme = Theme.of(context);
    final bool isUnlocked = achievement.isUnlocked;
    
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Card(
        elevation: 0,
        color: isUnlocked 
            ? theme.colorScheme.primaryContainer.withOpacity(0.7)
            : theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUnlocked
                          ? theme.colorScheme.primary.withOpacity(0.2)
                          : theme.colorScheme.onSurfaceVariant.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      IconData(
                        int.parse('e${achievement.iconName.hashCode.toString().substring(0, 3)}', radix: 16),
                        fontFamily: 'MaterialIcons',
                      ),
                      color: isUnlocked
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          achievement.title,
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isUnlocked
                                ? theme.colorScheme.onPrimaryContainer
                                : theme.colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          achievement.description,
                          style: TextStyle(
                            fontSize: 12,
                            color: isUnlocked
                                ? theme.colorScheme.onPrimaryContainer.withOpacity(0.8)
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  isUnlocked
                      ? Icon(
                          Icons.verified,
                          color: theme.colorScheme.primary,
                        )
                      : Column(
                          children: [
                            Text(
                              '+${achievement.pointsReward}',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Icon(
                              Icons.stars,
                              size: 16,
                              color: theme.colorScheme.primary,
                            ),
                          ],
                        ),
                ],
              ),
              if (!isUnlocked) ...[
                const SizedBox(height: 12),
                ClipRounded(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: achievement.progress / achievement.targetValue,
                    backgroundColor: theme.colorScheme.surfaceContainer,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      theme.colorScheme.primary,
                    ),
                    minHeight: 8,
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    '${achievement.progress}/${achievement.targetValue}',
                    style: TextStyle(
                      fontSize: 12,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class ClipRounded extends StatelessWidget {
  final Widget child;
  final BorderRadius borderRadius;

  const ClipRounded({
    super.key,
    required this.child,
    required this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: child,
    );
  }
} 