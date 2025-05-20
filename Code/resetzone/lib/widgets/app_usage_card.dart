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
              // App icon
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
                  child: Icon(
                    appData.isSocialMedia 
                        ? Icons.public 
                        : Icons.apps,
                    color: appData.isSocialMedia
                        ? colorScheme.onTertiaryContainer
                        : colorScheme.onPrimaryContainer,
                    size: 24,
                  ),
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
} 