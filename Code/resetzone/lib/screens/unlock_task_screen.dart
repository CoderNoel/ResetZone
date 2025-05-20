import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/intervention_service.dart';
import '../services/user_preferences_service.dart';
import '../widgets/unlock_task_card.dart';
import '../theme/app_theme.dart';

class UnlockTaskScreen extends StatefulWidget {
  final String appPackageName;
  final String appName;
  
  const UnlockTaskScreen({
    super.key,
    required this.appPackageName,
    required this.appName,
  });

  @override
  State<UnlockTaskScreen> createState() => _UnlockTaskScreenState();
}

class _UnlockTaskScreenState extends State<UnlockTaskScreen> {
  late UnlockTask _task;
  bool _isTaskStarted = false;
  bool _isTaskCompleted = false;
  int _remainingSeconds = 0;
  Timer? _timer;
  
  @override
  void initState() {
    super.initState();
    final interventionService = Provider.of<InterventionService>(context, listen: false);
    _task = interventionService.getRandomUnlockTask();
    _remainingSeconds = _task.durationSeconds;
  }
  
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
  
  void _startTask() {
    setState(() {
      _isTaskStarted = true;
    });
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _isTaskCompleted = true;
          _timer?.cancel();
        }
      });
    });
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Text(
                'Before using ${widget.appName}',
                style: Theme.of(context).textTheme.displaySmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Complete this quick task to continue',
                style: TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 16,
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Task card or task in progress
              if (!_isTaskStarted)
                UnlockTaskCard(
                  task: _task,
                  onComplete: _startTask,
                  onSkip: _isTaskCompleted ? () => _completeUnlock(context) : null,
                  showSkip: false,
                )
              else
                _buildTaskInProgress(),
              
              const Spacer(),
              
              // Bottom buttons
              if (_isTaskCompleted)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _completeUnlock(context),
                    child: const Text('Continue to App'),
                  ),
                ),
              
              const SizedBox(height: 16),
              
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Go Back'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildTaskInProgress() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            if (_isTaskCompleted)
              const Icon(
                Icons.check_circle,
                color: AppTheme.success,
                size: 64,
              )
            else
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: CircularProgressIndicator(
                      value: _remainingSeconds / _task.durationSeconds,
                      strokeWidth: 8,
                      backgroundColor: Colors.grey.shade200,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  Text(
                    '$_remainingSeconds',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            
            const SizedBox(height: 24),
            
            Text(
              _isTaskCompleted ? 'Task Completed!' : _getTaskInstructionText(),
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: _isTaskCompleted ? AppTheme.success : AppTheme.textPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 16),
            
            Text(
              _isTaskCompleted
                  ? 'Great job! You can now continue to the app.'
                  : _getTaskDescription(),
              style: TextStyle(
                fontSize: 16,
                color: AppTheme.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
  
  String _getTaskInstructionText() {
    switch (_task.type) {
      case UnlockTaskType.breathing:
        return 'Breathe Deeply';
      case UnlockTaskType.memory:
        return 'Focus Your Mind';
      case UnlockTaskType.logic:
        return 'Think Clearly';
      case UnlockTaskType.reflection:
        return 'Take a Moment';
    }
  }
  
  String _getTaskDescription() {
    switch (_task.type) {
      case UnlockTaskType.breathing:
        return 'Inhale slowly through your nose, hold, then exhale through your mouth.';
      case UnlockTaskType.memory:
        return 'Pay attention to your surroundings and be present in this moment.';
      case UnlockTaskType.logic:
        return 'Clear your mind and focus on why you want to use this app.';
      case UnlockTaskType.reflection:
        return 'Consider if this is how you want to spend your time right now.';
    }
  }
  
  void _completeUnlock(BuildContext context) {
    final interventionService = Provider.of<InterventionService>(context, listen: false);
    interventionService.recordAppOpened(widget.appPackageName);
    
    // In a real app, this would launch the requested app
    // For the MVP, we'll just go back to the previous screen
    Navigator.of(context).pop();
    
    // Show success message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Opening ${widget.appName}'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
} 