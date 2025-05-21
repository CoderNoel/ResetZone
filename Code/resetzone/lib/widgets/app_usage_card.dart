import 'package:flutter/material.dart';
import '../models/app_usage_data.dart';

class AppUsageCard extends StatelessWidget {
  final AppUsageData appData;
  final VoidCallback? onTap;
  
  const AppUsageCard({
    super.key, 
    required this.appData,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // App icon - using an Icon widget instead of trying to load images
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: appData.isSocialMedia
                    ? colorScheme.tertiaryContainer
                    : colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: _getAppIcon(appData.appName, colorScheme),
                ),
              ),
              const SizedBox(width: 16),
              
              // App info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      appData.appName,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      appData.isSocialMedia 
                          ? 'Social Media' 
                          : 'App',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Usage time
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    appData.formattedUsageTime,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: appData.usageTimeInMinutes > 90
                          ? colorScheme.error
                          : colorScheme.onSurface,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Today',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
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
  
  // Helper method to get appropriate icon for each app
  Widget _getAppIcon(String appName, ColorScheme colorScheme) {
    IconData iconData;
    
    switch(appName.toLowerCase()) {
      case 'instagram':
        iconData = Icons.camera_alt;
        break;
      case 'tiktok':
        iconData = Icons.music_note;
        break;
      case 'facebook':
        iconData = Icons.facebook;
        break;
      case 'whatsapp':
        iconData = Icons.chat;
        break;
      case 'youtube':
        iconData = Icons.play_circle_fill;
        break;
      case 'twitter':
        iconData = Icons.flutter_dash;
        break;
      case 'spotify':
        iconData = Icons.headphones;
        break;
      case 'chrome':
        iconData = Icons.public;
        break;
      case 'gmail':
        iconData = Icons.email;
        break;
      case 'maps':
        iconData = Icons.map;
        break;
      default:
        iconData = appData.isSocialMedia ? Icons.public : Icons.apps;
        break;
    }
    
    return Icon(
      iconData,
      color: appData.isSocialMedia
        ? colorScheme.onTertiaryContainer
        : colorScheme.onPrimaryContainer,
      size: 24,
    );
  }
} 