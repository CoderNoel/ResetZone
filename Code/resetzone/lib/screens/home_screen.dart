import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/calendar_event.dart';
import '../services/app_usage_service.dart';
import '../services/calendar_service.dart';
import '../services/user_preferences_service.dart';
import '../widgets/app_usage_card.dart';
import '../widgets/day_activity_clock.dart';
import '../widgets/activity_legend.dart';
import '../widgets/schedule_calendar.dart';
import 'add_event_screen.dart';
import '../services/overlay_timeout_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _showAllApps = false;
  bool _showCalendarView = false;
  DateTime _selectedDay = DateTime.now();
  
  @override
  void initState() {
    super.initState();
    // No need for first launch check anymore - handled by onboarding screen
  }
  
  @override
  Widget build(BuildContext context) {
    final appUsageService = Provider.of<AppUsageService>(context);
    final userPrefs = Provider.of<UserPreferencesService>(context);
    final calendarService = Provider.of<CalendarService>(context);
    
    final usageMinutes = appUsageService.totalUsageMinutesToday;
    final goalMinutes = userPrefs.dailyUsageGoalMinutes;
    final socialMediaMinutes = appUsageService.socialMediaUsageMinutesToday;
    
    // Get user's name
    final userName = userPrefs.currentUser?.name.isNotEmpty == true
        ? userPrefs.currentUser!.name
        : 'User';
    
    // Get first initial for avatar
    final userInitial = userName.isNotEmpty ? userName[0].toUpperCase() : 'U';
    
    // Get calendar events and productive time stats
    final events = calendarService.events;
    final productiveStats = calendarService.getTodayProductiveStats();
    final productiveMinutes = productiveStats['completedMinutes'] as int;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('ResetZone'),
        actions: [
          IconButton(
            icon: Icon(
              _showCalendarView ? Icons.insights : Icons.calendar_month_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
            onPressed: () {
              setState(() {
                _showCalendarView = !_showCalendarView;
              });
            },
            tooltip: _showCalendarView ? 'Show Insights' : 'Show Calendar',
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () {
              // Show profile or settings
            },
            child: CircleAvatar(
              radius: 16,
              backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
              child: Text(
                userInitial,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: SafeArea(
        child: _showCalendarView 
            ? _buildCalendarView(context, calendarService) 
            : _buildDashboardView(
                context, 
                appUsageService, 
                userPrefs, 
                calendarService, 
                usageMinutes,
                goalMinutes, 
                socialMediaMinutes, 
                productiveMinutes, 
                events,
                userName,
              ),
      ),
    );
  }
  
  Widget _buildDashboardView(
    BuildContext context,
    AppUsageService appUsageService,
    UserPreferencesService userPrefs,
    CalendarService calendarService,
    int usageMinutes,
    int goalMinutes,
    int socialMediaMinutes,
    int productiveMinutes,
    List<CalendarEvent> events,
    String userName,
  ) {
    final theme = Theme.of(context);
    
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome card
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 0,
              color: theme.colorScheme.secondaryContainer,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome Back, $userName!',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.emoji_events_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${userPrefs.streakDays} days streak',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const SizedBox(width: 16),
                        Icon(
                          Icons.stars_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${userPrefs.userPoints} points',
                          style: theme.textTheme.bodyMedium,
                        ),
                        const Spacer(),
                        // Real Data Setup Button
                        Consumer<AppUsageService>(
                          builder: (context, appUsageService, child) {
                            if (!appUsageService.isUsingRealData) {
                              return IconButton(
                                icon: Icon(
                                  Icons.sensors,
                                  color: theme.colorScheme.primary,
                                ),
                                onPressed: () => _showRealDataSetup(context, appUsageService),
                                tooltip: 'Enable real data tracking',
                              );
                            }
                            return IconButton(
                              icon: const Icon(Icons.timer),
                              onPressed: () {
                                final overlayTimeoutService = Provider.of<OverlayTimeoutService>(
                                  context, 
                                  listen: false
                                );
                                overlayTimeoutService.showOverlay(context);
                              },
                              tooltip: 'Test timeout notification',
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // Section title
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: Text(
              'Your Day at a Glance',
              style: theme.textTheme.titleLarge,
            ),
          ),
          
          // Activity Clock
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: DayActivityClock(
                totalScreenMinutes: usageMinutes,
                productiveMinutes: productiveMinutes,
                events: events,
                appUsageData: appUsageService.todayUsage,
                size: 280,
              ),
            ),
          ),
          
          // Activity Legend
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: ActivityLegend(),
          ),
          
          // Daily Stats Cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  'Today\'s Summary',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildStatCard(
                      context,
                      'Productive Time',
                      '$productiveMinutes min',
                      Icons.trending_up,
                      Colors.green.shade400,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      context,
                      'Screen Time',
                      '$usageMinutes min',
                      Icons.smartphone,
                      theme.colorScheme.secondary,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildStatCard(
                      context,
                      'Social Media',
                      '$socialMediaMinutes min',
                      Icons.public,
                      Colors.purple.shade300,
                    ),
                    const SizedBox(width: 12),
                    _buildStatCard(
                      context,
                      'Balance Score',
                      '${_calculateBalanceScore(productiveMinutes, usageMinutes)}/100',
                      Icons.balance,
                      _getBalanceScoreColor(productiveMinutes, usageMinutes, theme),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Next event preview
          _buildNextEventPreview(context, events),
          
          // App List Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Row(
              children: [
                Text(
                  'App Usage',
                  style: theme.textTheme.titleLarge,
                ),
                const Spacer(),
                FilledButton.tonal(
                  onPressed: () {
                    setState(() {
                      _showAllApps = !_showAllApps;
                    });
                  },
                  child: Text(_showAllApps ? 'Show Social Only' : 'Show All'),
                ),
              ],
            ),
          ),
          
          // App List
          _buildAppList(
            _showAllApps
                ? appUsageService.todayUsage
                : appUsageService.socialMediaUsage,
          ),
          
          // Suggested Tasks Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Suggested Actions',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                _buildSuggestedActionCard(
                  context,
                  'Focus Mode',
                  'Enable Focus Mode to block distracting apps',
                  Icons.do_not_disturb_on_outlined,
                  () {
                    // Enable focus mode
                  },
                ),
                const SizedBox(height: 12),
                _buildSuggestedActionCard(
                  context,
                  'Complete a Challenge',
                  'Stay off Instagram for 1 hour and earn 50 points',
                  Icons.emoji_events_outlined,
                  () {
                    // Start challenge
                  },
                ),
                const SizedBox(height: 12),
                _buildSuggestedActionCard(
                  context,
                  'Plan Your Day',
                  'Add productive activities to your schedule',
                  Icons.calendar_month,
                  () {
                    setState(() {
                      _showCalendarView = true;
                    });
                  },
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }
  
  Widget _buildCalendarView(BuildContext context, CalendarService calendarService) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ScheduleCalendar(
            events: calendarService.events,
            onDaySelected: (day) {
              setState(() {
                _selectedDay = day;
              });
            },
            onEventTap: (event) {
              // Show event details
              _showEventDetails(context, event);
            },
            onAddEvent: () {
              _navigateToAddEvent(context, calendarService);
            },
          ),
        ],
      ),
    );
  }
  
  void _navigateToAddEvent(BuildContext context, CalendarService calendarService) async {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => AddEventScreen(
          initialDate: _selectedDay,
          onEventAdded: (event) async {
            await calendarService.addEvent(event);
          },
        ),
      ),
    );
  }
  
  void _showEventDetails(BuildContext context, CalendarEvent event) {
    final theme = Theme.of(context);
    final timeFormat = TimeOfDay.fromDateTime(event.startTime).format(context);
    final endTimeFormat = TimeOfDay.fromDateTime(event.endTime).format(context);
    
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: Color(int.parse(event.color.substring(1), radix: 16) + 0xFF000000),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '$timeFormat - $endTimeFormat',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              event.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              event.description,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.timer,
                        size: 18,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${event.durationInMinutes} minutes',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (event.isProductiveActivity)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.tertiary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          size: 18,
                          color: theme.colorScheme.tertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Productive',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.tertiary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.edit),
                    label: const Text('Edit'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () {
                      // Mark as done
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.check),
                    label: const Text('Mark Done'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildNextEventPreview(BuildContext context, List<CalendarEvent> events) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    
    // Get the next upcoming event
    final upcomingEvents = events
        .where((e) => e.isUpcoming)
        .toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
    
    if (upcomingEvents.isEmpty) {
      return const SizedBox.shrink();
    }
    
    final nextEvent = upcomingEvents.first;
    final timeFormat = TimeOfDay.fromDateTime(nextEvent.startTime).format(context);
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        elevation: 0,
        color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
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
                  Icon(
                    Icons.upcoming_outlined,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Coming Up Next',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Color(
                        int.parse(nextEvent.color.substring(1), radix: 16) + 0xFF000000
                      ).withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      nextEvent.isProductiveActivity ? Icons.check_circle_outline : Icons.event_note,
                      color: Color(int.parse(nextEvent.color.substring(1), radix: 16) + 0xFF000000),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          nextEvent.title,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Today at $timeFormat',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: 0,
                          backgroundColor: theme.colorScheme.surfaceContainerHighest,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            theme.colorScheme.primary,
                          ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Card(
        elevation: 0,
        color: color.withOpacity(0.1),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    color: color,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildSuggestedActionCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    VoidCallback onTap,
  ) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildAppList(List<dynamic> apps) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: apps.length,
      itemBuilder: (context, index) {
        final app = apps[index];
        return AppUsageCard(
          appData: app,
          onTap: () {
            // Show app details or settings
          },
        );
      },
    );
  }

  int _calculateBalanceScore(int productiveMinutes, int screenMinutes) {
    if (productiveMinutes == 0 && screenMinutes == 0) return 50;
    
    // Calculate ratio of productive time to total time
    final totalTime = productiveMinutes + screenMinutes;
    final productiveRatio = productiveMinutes / totalTime;
    
    // Score based on productive ratio (higher productive time = higher score)
    final baseScore = (productiveRatio * 100).round();
    
    // Bonus for maintaining good habits (productive time >= 2 hours gets bonus)
    final bonus = productiveMinutes >= 120 ? 10 : 0;
    
    // Penalty for excessive screen time (> 6 hours)
    final penalty = screenMinutes > 360 ? 20 : 0;
    
    return (baseScore + bonus - penalty).clamp(0, 100);
  }

  Color _getBalanceScoreColor(int productiveMinutes, int screenMinutes, ThemeData theme) {
    final score = _calculateBalanceScore(productiveMinutes, screenMinutes);
    
    if (score >= 80) return Colors.green.shade400;
    if (score >= 60) return Colors.orange.shade400;
    if (score >= 40) return Colors.orange.shade600;
    return Colors.red.shade400;
  }

  void _showRealDataSetup(BuildContext context, AppUsageService appUsageService) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.sensors,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 8),
              const Text('Enable Real Data Tracking'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'ResetZone can track your actual screen time from your Samsung S25 Ultra!',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 12),
              const Text(
                'Steps to enable:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text('1. Tap "Grant Permission" below'),
              const Text('2. Find and tap "ResetZone" in the list'),
              const Text('3. Toggle "Allow usage access" ON'),
              const Text('4. Return to ResetZone'),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'This allows ResetZone to show your real app usage data instead of sample data.',
                        style: TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                Navigator.of(context).pop();
                
                // Show a snackbar with instructions
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Opening Usage Access Settings...'),
                    duration: Duration(seconds: 3),
                  ),
                );
                
                // Toggle to real data mode (this will trigger permission request)
                await appUsageService.toggleDataMode();
                
                // Show confirmation after a delay
                Future.delayed(const Duration(seconds: 5), () {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          appUsageService.isUsingRealData 
                            ? '✅ Real data tracking enabled!' 
                            : 'Please enable permission in Settings for real data',
                        ),
                        backgroundColor: appUsageService.isUsingRealData 
                          ? Colors.green 
                          : Colors.orange,
                        duration: const Duration(seconds: 4),
                      ),
                    );
                  }
                });
              },
              child: const Text('Grant Permission'),
            ),
          ],
        );
      },
    );
  }
} 