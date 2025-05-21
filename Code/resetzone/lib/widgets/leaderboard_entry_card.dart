import 'package:flutter/material.dart';
import 'package:percent_indicator/linear_percent_indicator.dart';
import '../models/leaderboard.dart';

class LeaderboardEntryCard extends StatelessWidget {
  final LeaderboardEntry entry;
  final bool isCurrentUser;
  final VoidCallback? onTap;
  
  const LeaderboardEntryCard({
    super.key,
    required this.entry,
    this.isCurrentUser = false,
    this.onTap,
  });
  
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      elevation: isCurrentUser ? 2 : 0,
      color: isCurrentUser 
          ? colorScheme.primaryContainer.withOpacity(0.4)
          : colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: isCurrentUser 
            ? BorderSide(color: colorScheme.primary, width: 1.5)
            : entry.rank <= 3
                ? BorderSide(color: _getRankColor(entry.rank, colorScheme).withOpacity(0.5), width: 1)
                : BorderSide(color: colorScheme.outlineVariant.withOpacity(0.3), width: 0.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              // Rank circle with better styling based on position
              _buildRankIndicator(entry.rank, colorScheme, context),
              const SizedBox(width: 16),
              
              // Avatar
              CircleAvatar(
                radius: 20,
                backgroundColor: isCurrentUser
                    ? colorScheme.primary.withOpacity(0.1)
                    : colorScheme.surfaceContainerHighest,
                child: Icon(
                  Icons.person,
                  color: isCurrentUser 
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                  size: 18,
                ),
              ),
              const SizedBox(width: 16),
              
              // User info and progress
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          entry.userName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isCurrentUser ? colorScheme.primary : colorScheme.onSurface,
                          ),
                        ),
                        _buildUsageDisplay(entry, colorScheme, context),
                      ],
                    ),
                    const SizedBox(height: 8),
                    LinearPercentIndicator(
                      lineHeight: 8.0,
                      percent: entry.progressPercentage,
                      backgroundColor: Colors.grey.shade200,
                      progressColor: _getProgressColor(entry, colorScheme),
                      barRadius: const Radius.circular(8),
                      padding: EdgeInsets.zero,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${entry.dailyGoalMinutes} min goal',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                        if (entry.consecutiveDaysOnTrack > 0)
                          _buildStreakIndicator(entry.consecutiveDaysOnTrack, colorScheme, context),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  // Enhanced rank indicator
  Widget _buildRankIndicator(int rank, ColorScheme colorScheme, BuildContext context) {
    if (rank <= 3) {
      // Top 3 ranks get special styling
      return Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                colors: [
                  _getRankColor(rank, colorScheme).withOpacity(0.7),
                  _getRankColor(rank, colorScheme).withOpacity(0.1),
                ],
                radius: 0.85,
              ),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: _getRankColor(rank, colorScheme),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: _getRankColor(rank, colorScheme).withOpacity(0.3),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: Text(
                '#$rank',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      );
    } else {
      // Standard ranks
      return Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest,
          shape: BoxShape.circle,
        ),
        child: Center(
          child: Text(
            '#$rank',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }
  }
  
  // Enhanced usage display
  Widget _buildUsageDisplay(LeaderboardEntry entry, ColorScheme colorScheme, BuildContext context) {
    final color = entry.isOnTrack ? colorScheme.tertiary : colorScheme.error;
    
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${entry.totalUsageMinutes} min',
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
  
  // Enhanced streak indicator
  Widget _buildStreakIndicator(int days, ColorScheme colorScheme, BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: colorScheme.tertiaryContainer.withOpacity(0.4),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.local_fire_department,
            color: colorScheme.tertiary,
            size: 14,
          ),
          const SizedBox(width: 4),
          Text(
            '$days ${days == 1 ? 'day' : 'days'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: colorScheme.onTertiaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
  
  Color _getRankColor(int rank, ColorScheme colorScheme) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return colorScheme.primary;
    }
  }
  
  Color _getProgressColor(LeaderboardEntry entry, ColorScheme colorScheme) {
    if (!entry.isOnTrack) {
      return colorScheme.error;
    }
    
    // Better coloring based on progress percent
    final progress = entry.progressPercentage;
    if (progress < 0.3) {
      return colorScheme.tertiary; // Best
    } else if (progress < 0.6) {
      return colorScheme.primary; // Good
    } else if (progress < 0.8) {
      return colorScheme.secondary; // Fair
    } else {
      return Colors.orange; // Close to limit
    }
  }
} 