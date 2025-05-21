import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/user_preferences_service.dart';
import '../services/overlay_timeout_service.dart';
import '../models/hobby_suggestion.dart';
import 'dart:math';

class BreakActivityScreen extends StatefulWidget {
  const BreakActivityScreen({super.key});

  @override
  State<BreakActivityScreen> createState() => _BreakActivityScreenState();
}

class _BreakActivityScreenState extends State<BreakActivityScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  
  // Break countdown (seconds)
  int _breakTimeRemaining = 300; // 5 minutes
  bool _breakCompleted = false;
  bool _rewardClaimed = false;
  int _rewardPoints = 0;
  
  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    );
    
    _controller.forward();
    
    // Start countdown
    _startBreakTimer();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  void _startBreakTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() {
          _breakTimeRemaining -= 1;
          if (_breakTimeRemaining > 0) {
            _startBreakTimer();
          } else {
            _completeBreak();
          }
        });
      }
    });
  }
  
  void _completeBreak() {
    setState(() {
      _breakCompleted = true;
    });
    
    // Record break completion and get rewards
    if (!_rewardClaimed) {
      final timeoutService = Provider.of<OverlayTimeoutService>(context, listen: false);
      final userPrefs = Provider.of<UserPreferencesService>(context, listen: false);
      
      // Record break data
      timeoutService.recordBreakTaken(5); // 5 minutes
      
      // Calculate reward points
      _rewardPoints = timeoutService.calculateBreakRewardPoints();
      
      // Add points to user account
      userPrefs.addPoints(_rewardPoints);
      
      // Update state
      setState(() {
        _rewardClaimed = true;
      });
      
      // Show reward dialog
      _showRewardDialog(context, _rewardPoints);
    }
  }
  
  void _showRewardDialog(BuildContext context, int points) {
    final theme = Theme.of(context);
    
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.emoji_events,
                    size: 48,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Congratulations!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You completed your break and earned:',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.stars,
                      color: Colors.amber,
                      size: 28,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '+$points points',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Awesome!'),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    });
  }
  
  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '$minutes:${remainingSeconds.toString().padLeft(2, '0')}';
  }
  
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userPrefs = Provider.of<UserPreferencesService>(context);
    
    // Get random break activity suggestion
    final hobbySuggestion = userPrefs.getRandomPersonalizedHobbySuggestion() 
      ?? defaultHobbySuggestions[Random().nextInt(defaultHobbySuggestions.length)];
    
    return WillPopScope(
      onWillPop: () async {
        if (_breakCompleted) {
          return true;
        }
        
        // If break not completed, show confirmation dialog
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('End Break?'),
            content: const Text('Your break time is not over yet. Are you sure you want to return to the app now?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Continue Break'),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('End Break'),
              ),
            ],
          ),
        );
        
        return shouldPop ?? false;
      },
      child: Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                theme.colorScheme.primaryContainer,
                theme.colorScheme.surfaceContainerLow,
              ],
            ),
          ),
          child: SafeArea(
            child: FadeTransition(
              opacity: _animation,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Break Time',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            if (_breakCompleted) {
                              Navigator.pop(context);
                            } else {
                              showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('End Break?'),
                                  content: const Text('Your break time is not over yet. Are you sure you want to return to the app now?'),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.pop(context, false),
                                      child: const Text('Continue Break'),
                                    ),
                                    FilledButton(
                                      onPressed: () {
                                        Navigator.pop(context, true);
                                        Navigator.pop(context);
                                      },
                                      child: const Text('End Break'),
                                    ),
                                  ],
                                ),
                              );
                            }
                          },
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                height: 120,
                                width: 120,
                                child: CircularProgressIndicator(
                                  value: _breakTimeRemaining / 300, // 5 minutes
                                  strokeWidth: 10,
                                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                                  color: _breakCompleted ? Colors.green : theme.colorScheme.primary,
                                ),
                              ),
                              Column(
                                children: [
                                  Text(
                                    _breakCompleted ? 'Done!' : _formatDuration(_breakTimeRemaining),
                                    style: theme.textTheme.headlineMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    _breakCompleted ? 'Break Complete' : 'Time Remaining',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            _breakCompleted
                                ? 'Congratulations on completing your break!'
                                : 'Please step away from the screen and relax your eyes and body.',
                            style: theme.textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                          if (_breakCompleted && _rewardClaimed)
                            Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.stars,
                                    color: Colors.amber,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '+$_rewardPoints points',
                                    style: TextStyle(
                                      color: theme.colorScheme.primary,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Break Suggestion',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Card(
                        elevation: 0,
                        color: theme.colorScheme.surface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.lightbulb_outline,
                                    color: theme.colorScheme.primary,
                                    size: 28,
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    hobbySuggestion.title,
                                    style: theme.textTheme.titleLarge,
                                  ),
                                ],
                              ),
                              const Divider(height: 32),
                              Expanded(
                                child: SingleChildScrollView(
                                  child: Text(
                                    hobbySuggestion.description,
                                    style: theme.textTheme.bodyLarge,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _breakCompleted
                        ? FilledButton.icon(
                            onPressed: () {
                              Navigator.pop(context);
                            },
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Return to App'),
                          )
                        : ElevatedButton.icon(
                            onPressed: () {
                              // Get new break suggestion (refresh)
                              setState(() {});
                            },
                            icon: const Icon(Icons.refresh),
                            label: const Text('Try Another Suggestion'),
                          ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
} 