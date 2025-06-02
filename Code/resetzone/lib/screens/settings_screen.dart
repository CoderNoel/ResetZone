import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/user_preferences_service.dart';
import '../services/intervention_service.dart';
import '../services/app_usage_service.dart';
import '../services/overlay_timeout_service.dart';
import '../screens/profile_edit_screen.dart';
import '../screens/onboarding_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userPrefs = Provider.of<UserPreferencesService>(context);
    final interventionService = Provider.of<InterventionService>(context);
    final overlayTimeoutService = Provider.of<OverlayTimeoutService>(context);
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Settings',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
            ),
            
            // User profile section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'Profile',
                [
                  _buildProfileTile(context, userPrefs),
                ],
              ),
            ),
            
            // Usage goals section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'Usage Goals',
                [
                  _buildDailyGoalTile(context, userPrefs),
                  _buildPauseIntervalTile(context, interventionService),
                ],
              ),
            ),
            
            // Timeout section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'App Timeout Settings',
                [
                  _buildTimeoutTile(context, userPrefs, overlayTimeoutService),
                  _buildSwitchTile(
                    context,
                    'Enable Timeout Reminders',
                    'Show reminders when time limits are reached',
                    Icons.timer_off_outlined,
                    userPrefs.enableTimeoutReminders,
                    (value) => userPrefs.setEnableTimeoutReminders(value),
                  ),
                ],
              ),
            ),
            
            // Notifications section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'Notifications',
                [
                  _buildSwitchTile(
                    context,
                    'Enable Notifications',
                    'Get reminders for breaks and usage limits',
                    Icons.notifications,
                    userPrefs.enableNotifications,
                    (value) => userPrefs.setEnableNotifications(value),
                  ),
                  _buildSwitchTile(
                    context,
                    'Hobby Reminders',
                    'Get suggestions for offline activities',
                    Icons.sports_tennis,
                    userPrefs.enableHobbyReminders,
                    (value) => userPrefs.setEnableHobbyReminders(value),
                  ),
                ],
              ),
            ),
            
            // Social features section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'Social Features',
                [
                  _buildSwitchTile(
                    context,
                    'Enable Leaderboards',
                    'Compare your usage with friends',
                    Icons.leaderboard,
                    userPrefs.enableLeaderboards,
                    (value) => userPrefs.setEnableLeaderboards(value),
                  ),
                ],
              ),
            ),
            
            // Research Testing section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'Research Testing',
                [
                  _buildActionTile(
                    context,
                    'Show Onboarding',
                    'Instantly view the welcome screens for testing',
                    Icons.play_circle_outline,
                    colorScheme.tertiary,
                    () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => OnboardingScreen(
                            onComplete: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      );
                    },
                  ),
                  _buildActionTile(
                    context,
                    'Reset Onboarding State',
                    'Reset app state to show onboarding on next launch',
                    Icons.refresh,
                    colorScheme.secondary,
                    () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          title: const Text('Reset Onboarding State'),
                          content: const Text(
                            'This will reset the app to first-launch state. You\'ll see the onboarding on next app restart.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      );
                      
                      if (confirmed == true) {
                        await userPrefs.resetOnboarding();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('Onboarding state reset! Restart the app to see welcome screens.'),
                            behavior: SnackBarBehavior.floating,
                            action: SnackBarAction(
                              label: 'Show Now',
                              onPressed: () async {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => OnboardingScreen(
                                      onComplete: () {
                                        Navigator.of(context).pop();
                                      },
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        );
                      }
                    },
                  ),
                ],
              ),
            ),
            
            // About section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'About',
                [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.info_outline,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: const Text('About ResetZone'),
                    subtitle: const Text('v1.0.0'),
                    trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                    onTap: () {
                      _showAboutDialog(context);
                    },
                  ),
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.privacy_tip_outlined,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: const Text('Privacy Policy'),
                    trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                    onTap: () {
                      // Open privacy policy
                    },
                  ),
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: colorScheme.primaryContainer,
                      child: Icon(
                        Icons.help_outline,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                    title: const Text('Help & Support'),
                    trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
                    onTap: () {
                      // Open help & support
                    },
                  ),
                ],
              ),
            ),
            
            // Actions section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'Actions',
                [
                  _buildActionTile(
                    context,
                    'Export Data',
                    'Download your usage statistics',
                    Icons.download,
                    colorScheme.primary,
                    () {
                      // Export data
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Your data is being prepared for export'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    },
                  ),
                  _buildActionTile(
                    context,
                    'Reset All Data',
                    'Clear all your usage statistics and preferences',
                    Icons.delete_outline,
                    colorScheme.error,
                    () {
                      // Show delete confirmation
                      _showResetConfirmationDialog(context);
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
            
            // Data source section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'Data Source',
                [
                  ListTile(
                    title: const Text('Data Source'),
                    subtitle: const Text('Toggle between real device data or sample data'),
                    trailing: Consumer<AppUsageService>(
                      builder: (context, usageService, child) {
                        return Switch(
                          value: usageService.isUsingRealData,
                          onChanged: (value) async {
                            await usageService.toggleDataMode();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  usageService.isUsingRealData
                                      ? 'Using real device data'
                                      : 'Using sample data'
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            
            // Debug options section
            SliverToBoxAdapter(
              child: _buildSection(
                context,
                'Debug Options',
                [
                  _buildDebugOptions(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSection(BuildContext context, String title, List<Widget> children) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Container(
                    height: 1,
                    color: colorScheme.primaryContainer,
                  ),
                ),
              ],
            ),
          ),
          Card(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            elevation: 0,
            color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
            child: Column(
              children: children,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildProfileTile(BuildContext context, UserPreferencesService userPrefs) {
    final colorScheme = Theme.of(context).colorScheme;
    final user = userPrefs.currentUser;
    
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      leading: CircleAvatar(
        radius: 26,
        backgroundColor: colorScheme.primary,
        child: Text(
          user?.name.isNotEmpty == true ? user!.name.substring(0, 1).toUpperCase() : '?',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      title: Text(
        user?.name.isNotEmpty == true ? user!.name : 'Set your name',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        ),
      ),
      subtitle: Text(
        user?.email ?? 'user@example.com',
        style: TextStyle(
          fontSize: 14,
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: FilledButton.tonal(
        onPressed: () {
          // Navigate to profile edit screen
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => const ProfileEditScreen()),
          );
        },
        child: const Text('Edit'),
      ),
    );
  }
  
  Widget _buildDailyGoalTile(BuildContext context, UserPreferencesService userPrefs) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colorScheme.primaryContainer,
        child: Icon(
          Icons.timer_outlined,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
      title: const Text('Daily Usage Goal'),
      subtitle: Text(
        '${userPrefs.dailyUsageGoalMinutes} minutes',
        style: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
      onTap: () {
        _showDailyGoalDialog(context, userPrefs);
      },
    );
  }
  
  Widget _buildPauseIntervalTile(BuildContext context, InterventionService interventionService) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colorScheme.primaryContainer,
        child: Icon(
          Icons.pause_circle_outline,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
      title: const Text('Pause Interval'),
      subtitle: Text(
        'Every ${interventionService.pauseIntervalMinutes} minutes',
        style: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
      onTap: () {
        _showPauseIntervalDialog(context, interventionService);
      },
    );
  }
  
  Widget _buildTimeoutTile(BuildContext context, UserPreferencesService userPrefs, OverlayTimeoutService overlayTimeoutService) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colorScheme.primaryContainer,
        child: Icon(
          Icons.timer,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
      title: const Text('App Timeout Duration'),
      subtitle: Text(
        '${userPrefs.appUsageTimeoutMinutes} minutes',
        style: TextStyle(
          color: colorScheme.primary,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: colorScheme.onSurfaceVariant),
      onTap: () {
        _showTimeoutDialog(context, userPrefs, overlayTimeoutService);
      },
    );
  }
  
  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    bool value,
    Function(bool) onChanged,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: colorScheme.primaryContainer,
        child: Icon(
          icon,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: colorScheme.primary,
      ),
    );
  }
  
  Widget _buildActionTile(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withOpacity(0.2),
        child: Icon(
          icon,
          color: color,
        ),
      ),
      title: Text(title),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
      onTap: onTap,
    );
  }
  
  void _showDailyGoalDialog(BuildContext context, UserPreferencesService userPrefs) {
    final currentValue = userPrefs.dailyUsageGoalMinutes;
    final ValueNotifier<int> newValue = ValueNotifier(currentValue);
    final colorScheme = Theme.of(context).colorScheme;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Icon(Icons.timer_outlined, color: colorScheme.primary),
              const SizedBox(width: 12),
              const Text('Daily Usage Goal'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose your target daily screen time limit in minutes.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 32),
              ValueListenableBuilder(
                valueListenable: newValue,
                builder: (context, value, child) {
                  return Center(
                    child: Text(
                      '$value min',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder(
                valueListenable: newValue,
                builder: (context, value, child) {
                  return Slider(
                    value: value.toDouble(),
                    min: 30,
                    max: 360,
                    divisions: 11,
                    label: '$value min',
                    onChanged: (value) {
                      newValue.value = value.round();
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPresetButton(context, '1 hour', 60, newValue),
                  _buildPresetButton(context, '2 hours', 120, newValue),
                  _buildPresetButton(context, '4 hours', 240, newValue),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                userPrefs.setDailyUsageGoalMinutes(newValue.value);
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
  
  Widget _buildPresetButton(
    BuildContext context, 
    String label, 
    int minutes, 
    ValueNotifier<int> newValue,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return OutlinedButton(
      onPressed: () {
        newValue.value = minutes;
      },
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      child: Text(label),
    );
  }
  
  void _showPauseIntervalDialog(BuildContext context, InterventionService interventionService) {
    final currentValue = interventionService.pauseIntervalMinutes;
    final ValueNotifier<int> newValue = ValueNotifier(currentValue);
    final colorScheme = Theme.of(context).colorScheme;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Icon(Icons.pause_circle_outline, color: colorScheme.primary),
              const SizedBox(width: 12),
              const Text('Pause Interval'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose how often you want to be reminded to take a break.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 32),
              ValueListenableBuilder(
                valueListenable: newValue,
                builder: (context, value, child) {
                  return Center(
                    child: Text(
                      '$value min',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder(
                valueListenable: newValue,
                builder: (context, value, child) {
                  return Slider(
                    value: value.toDouble(),
                    min: 5,
                    max: 60,
                    divisions: 11,
                    label: '$value min',
                    onChanged: (value) {
                      newValue.value = value.round();
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPresetButton(context, '5 min', 5, newValue),
                  _buildPresetButton(context, '15 min', 15, newValue),
                  _buildPresetButton(context, '30 min', 30, newValue),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                interventionService.setPauseIntervalMinutes(newValue.value);
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
  
  void _showTimeoutDialog(BuildContext context, UserPreferencesService userPrefs, OverlayTimeoutService overlayTimeoutService) {
    final currentValue = userPrefs.appUsageTimeoutMinutes;
    final ValueNotifier<int> newValue = ValueNotifier(currentValue);
    final colorScheme = Theme.of(context).colorScheme;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Icon(Icons.timer, color: colorScheme.primary),
              const SizedBox(width: 12),
              const Text('App Timeout Duration'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Set how long the app can be used before showing a break reminder (minutes)',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 32),
              ValueListenableBuilder(
                valueListenable: newValue,
                builder: (context, value, child) {
                  return Center(
                    child: Text(
                      '$value minutes',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              ValueListenableBuilder(
                valueListenable: newValue,
                builder: (context, value, child) {
                  return Slider(
                    value: value.toDouble(),
                    min: 5,
                    max: 120,
                    divisions: 23,
                    label: '$value minutes',
                    onChanged: (value) {
                      newValue.value = value.round();
                    },
                  );
                },
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildPresetButton(context, '10 min', 10, newValue),
                  _buildPresetButton(context, '30 min', 30, newValue),
                  _buildPresetButton(context, '60 min', 60, newValue),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                userPrefs.setAppUsageTimeoutMinutes(newValue.value);
                overlayTimeoutService.setTimeoutMinutes(newValue.value);
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
  
  void _showResetConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: Theme.of(context).colorScheme.error),
              const SizedBox(width: 12),
              const Text('Reset All Data'),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to reset all your data?',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'This will delete all your usage statistics, preferences, and settings. This action cannot be undone.',
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                // Perform reset
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All data has been reset'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
              child: const Text('Reset'),
            ),
          ],
        );
      },
    );
  }
  
  void _showAboutDialog(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.phone_android,
                  size: 48,
                  color: colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'ResetZone',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                'Version 1.0.0',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'ResetZone helps students build healthier screen habits through gentle, personalized interventions.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              RichText(
                textAlign: TextAlign.center,
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 14,
                    color: colorScheme.onSurface,
                  ),
                  children: [
                    const TextSpan(text: 'Made with '),
                    WidgetSpan(
                      child: Icon(
                        Icons.favorite,
                        size: 16,
                        color: Colors.red,
                      ),
                    ),
                    const TextSpan(text: ' by Team Backbenchers for COMP1100'),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Noel, Idris, Jose, Junde & Junpei',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                '© 2024 Team 02',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDebugOptions() {
    return Consumer<UserPreferencesService>(
      builder: (context, userPrefs, child) {
        final colorScheme = Theme.of(context).colorScheme;
        
        return Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundColor: colorScheme.secondaryContainer,
                child: Icon(
                  Icons.refresh,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
              title: const Text('Reset Onboarding'),
              subtitle: const Text('Test the onboarding flow again'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  FilledButton.tonal(
                    onPressed: () async {
                      // Show onboarding immediately without resetting state
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => OnboardingScreen(
                            onComplete: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        ),
                      );
                    },
                    child: const Text('Show Now'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () async {
                      // Show confirmation dialog for full reset
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (context) => AlertDialog(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(24),
                          ),
                          title: const Text('Reset Onboarding'),
                          content: const Text(
                            'This will reset the onboarding state and you\'ll see the welcome screens again on the next app restart.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              child: const Text('Reset'),
                            ),
                          ],
                        ),
                      );
                      
                      if (confirmed == true) {
                        await userPrefs.resetOnboarding();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Onboarding reset! Restart the app to see the welcome screens.'),
                            behavior: SnackBarBehavior.floating,
                          ),
                        );
                      }
                    },
                    child: const Text('Reset'),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: colorScheme.tertiaryContainer,
                child: Icon(
                  Icons.info_outline,
                  color: colorScheme.onTertiaryContainer,
                ),
              ),
              title: const Text('First Launch Status'),
              subtitle: Text(
                userPrefs.isFirstLaunch ? 'First launch: YES' : 'First launch: NO',
              ),
              trailing: Text(
                userPrefs.currentUser?.name.isEmpty ?? true ? 'No name' : 'Has name',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
} 