import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/user_preferences_service.dart';
import '../services/intervention_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userPrefs = Provider.of<UserPreferencesService>(context);
    final interventionService = Provider.of<InterventionService>(context);
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Settings',
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
            
            Expanded(
              child: ListView(
                children: [
                  // User profile section
                  _buildSectionHeader(context, 'Profile'),
                  _buildProfileTile(context, userPrefs),
                  const Divider(),
                  
                  // Usage goals section
                  _buildSectionHeader(context, 'Usage Goals'),
                  _buildDailyGoalTile(context, userPrefs),
                  _buildPauseIntervalTile(context, interventionService),
                  const Divider(),
                  
                  // Notifications section
                  _buildSectionHeader(context, 'Notifications'),
                  _buildSwitchTile(
                    context,
                    'Enable Notifications',
                    'Get reminders for breaks and usage limits',
                    userPrefs.enableNotifications,
                    (value) => userPrefs.setEnableNotifications(value),
                  ),
                  _buildSwitchTile(
                    context,
                    'Hobby Reminders',
                    'Get suggestions for offline activities',
                    userPrefs.enableHobbyReminders,
                    (value) => userPrefs.setEnableHobbyReminders(value),
                  ),
                  const Divider(),
                  
                  // Social features section
                  _buildSectionHeader(context, 'Social Features'),
                  _buildSwitchTile(
                    context,
                    'Enable Leaderboards',
                    'Compare your usage with friends',
                    userPrefs.enableLeaderboards,
                    (value) => userPrefs.setEnableLeaderboards(value),
                  ),
                  const Divider(),
                  
                  // About section
                  _buildSectionHeader(context, 'About'),
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: const Text('About ResetZone'),
                    subtitle: const Text('v1.0.0'),
                    onTap: () {
                      _showAboutDialog(context);
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.privacy_tip_outlined),
                    title: const Text('Privacy Policy'),
                    onTap: () {
                      // Open privacy policy
                    },
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: AppTheme.primaryColor,
          fontWeight: FontWeight.w600,
          fontSize: 14,
        ),
      ),
    );
  }
  
  Widget _buildProfileTile(BuildContext context, UserPreferencesService userPrefs) {
    final user = userPrefs.currentUser;
    
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
        child: Icon(
          Icons.person,
          color: AppTheme.primaryColor,
        ),
      ),
      title: Text(user?.name ?? 'User'),
      subtitle: Text(user?.email ?? 'user@example.com'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        // Open profile edit screen
      },
    );
  }
  
  Widget _buildDailyGoalTile(BuildContext context, UserPreferencesService userPrefs) {
    return ListTile(
      leading: Icon(
        Icons.timer_outlined,
        color: AppTheme.primaryColor,
      ),
      title: const Text('Daily Usage Goal'),
      subtitle: Text('${userPrefs.dailyUsageGoalMinutes} minutes'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        _showDailyGoalDialog(context, userPrefs);
      },
    );
  }
  
  Widget _buildPauseIntervalTile(BuildContext context, InterventionService interventionService) {
    return ListTile(
      leading: Icon(
        Icons.pause_circle_outline,
        color: AppTheme.primaryColor,
      ),
      title: const Text('Pause Interval'),
      subtitle: Text('Every ${interventionService.pauseIntervalMinutes} minutes'),
      trailing: const Icon(Icons.chevron_right),
      onTap: () {
        _showPauseIntervalDialog(context, interventionService);
      },
    );
  }
  
  Widget _buildSwitchTile(
    BuildContext context,
    String title,
    String subtitle,
    bool value,
    Function(bool) onChanged,
  ) {
    return SwitchListTile(
      title: Text(title),
      subtitle: Text(subtitle),
      value: value,
      onChanged: onChanged,
      activeColor: AppTheme.primaryColor,
    );
  }
  
  void _showDailyGoalDialog(BuildContext context, UserPreferencesService userPrefs) {
    final currentValue = userPrefs.dailyUsageGoalMinutes;
    int newValue = currentValue;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set Daily Usage Goal'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose your target daily screen time limit in minutes.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      if (newValue > 30) {
                        newValue -= 30;
                      }
                    },
                    icon: const Icon(Icons.remove),
                  ),
                  const SizedBox(width: 16),
                  StatefulBuilder(
                    builder: (context, setState) {
                      return Text(
                        '$newValue min',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: () {
                      newValue += 30;
                    },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Slider(
                value: newValue.toDouble(),
                min: 30,
                max: 360,
                divisions: 11,
                label: '$newValue min',
                onChanged: (value) {
                  newValue = value.round();
                },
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
            ElevatedButton(
              onPressed: () {
                userPrefs.setDailyUsageGoalMinutes(newValue);
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
  
  void _showPauseIntervalDialog(BuildContext context, InterventionService interventionService) {
    final currentValue = interventionService.pauseIntervalMinutes;
    int newValue = currentValue;
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Set Pause Interval'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Choose how often you want to be reminded to take a break.',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: () {
                      if (newValue > 5) {
                        newValue -= 5;
                      }
                    },
                    icon: const Icon(Icons.remove),
                  ),
                  const SizedBox(width: 16),
                  StatefulBuilder(
                    builder: (context, setState) {
                      return Text(
                        '$newValue min',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 16),
                  IconButton(
                    onPressed: () {
                      newValue += 5;
                    },
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Slider(
                value: newValue.toDouble(),
                min: 5,
                max: 60,
                divisions: 11,
                label: '$newValue min',
                onChanged: (value) {
                  newValue = value.round();
                },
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
            ElevatedButton(
              onPressed: () {
                interventionService.setPauseIntervalMinutes(newValue);
                Navigator.of(context).pop();
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }
  
  void _showAboutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('About ResetZone'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                'assets/images/logo.png',
                height: 80,
              ),
              const SizedBox(height: 16),
              const Text(
                'ResetZone',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text('Version 1.0.0'),
              const SizedBox(height: 16),
              const Text(
                'ResetZone helps students build healthier screen habits through gentle, personalized interventions.',
              ),
              const SizedBox(height: 16),
              const Text(
                '© 2024 Team 02',
                style: TextStyle(fontSize: 12),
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
} 