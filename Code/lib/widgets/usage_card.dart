import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/app_usage.dart';

class UsageCard extends StatelessWidget {
  final AppUsage usage;

  const UsageCard({Key? key, required this.usage}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final minutes = usage.duration.inMinutes;
    return Card(
      child: ListTile(
        leading: const Icon(Icons.phone_android),
        title: Text(usage.appName),
        trailing: Text('$minutes min'),
        subtitle: Text(DateFormat.jm().format(DateTime.now())),
      ),
    );
  }
} 