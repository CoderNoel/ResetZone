import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../services/mock_screen_time_service.dart';
import '../widgets/usage_ring.dart';
import '../widgets/usage_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenTimeService = Provider.of<MockScreenTimeService>(context);
    screenTimeService.startMockUpdates();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            UsageRing(totalDuration: screenTimeService.totalUsage),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: screenTimeService.todayUsage.length,
                itemBuilder: (context, index) {
                  final usage = screenTimeService.todayUsage[index];
                  return UsageCard(usage: usage);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
} 