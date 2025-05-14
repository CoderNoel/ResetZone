import 'package:flutter/material.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({Key? key}) : super(key: key);

  final _mockLeaders = const [
    {'name': 'Alice', 'minutes': 45},
    {'name': 'Bob', 'minutes': 60},
    {'name': 'Charlie', 'minutes': 75},
    {'name': 'You', 'minutes': 80},
  ];

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _mockLeaders.length,
        itemBuilder: (context, index) {
          final entry = _mockLeaders[index];
          return ListTile(
            leading: CircleAvatar(child: Text('#${index + 1}')),
            title: Text(entry['name'] as String),
            trailing: Text('${entry['minutes']} min'),
          );
        },
      ),
    );
  }
} 