import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class UsageRing extends StatelessWidget {
  final Duration totalDuration;

  const UsageRing({Key? key, required this.totalDuration}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final totalMinutes = totalDuration.inMinutes;
    final percent = (totalMinutes / 120).clamp(0.0, 1.0); // 2h goal

    return Column(
      children: [
        CircularPercentIndicator(
          radius: 120,
          percent: percent,
          lineWidth: 15,
          progressColor: percent > 0.75 ? Colors.red : Colors.deepPurple,
          backgroundColor: Colors.deepPurple.shade100,
          center: Text('$totalMinutes min'),
        ),
        const SizedBox(height: 8),
        const Text("Today's screen time"),
      ],
    );
  }
} 