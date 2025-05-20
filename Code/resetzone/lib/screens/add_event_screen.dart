import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/calendar_event.dart';

class AddEventScreen extends StatefulWidget {
  final DateTime initialDate;
  final Function(CalendarEvent) onEventAdded;
  
  const AddEventScreen({
    super.key,
    required this.initialDate, 
    required this.onEventAdded,
  });

  @override
  State<AddEventScreen> createState() => _AddEventScreenState();
}

class _AddEventScreenState extends State<AddEventScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late DateTime _startDate;
  late DateTime _endDate;
  bool _isProductiveActivity = true;
  String _selectedColor = '#6750A4'; // Default primary color
  
  final List<String> _colorOptions = [
    '#6750A4', // Purple (primary)
    '#4CAF50', // Green
    '#03A9F4', // Blue
    '#FF9800', // Orange
    '#E91E63', // Pink
    '#9C27B0', // Deep Purple
    '#3F51B5', // Indigo
    '#009688', // Teal
  ];
  
  @override
  void initState() {
    super.initState();
    
    // Initialize with provided date
    _startDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
      DateTime.now().hour,
      0,
    );
    
    // Set end time to 1 hour after start time
    _endDate = _startDate.add(const Duration(hours: 1));
  }
  
  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  
  void _saveEvent() {
    if (_formKey.currentState!.validate()) {
      final newEvent = CalendarEvent(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        startTime: _startDate,
        endTime: _endDate,
        isProductiveActivity: _isProductiveActivity,
        color: _selectedColor,
      );
      
      widget.onEventAdded(newEvent);
      Navigator.of(context).pop();
    }
  }
  
  Future<void> _selectStartTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startDate),
    );
    
    if (picked != null) {
      setState(() {
        _startDate = DateTime(
          _startDate.year,
          _startDate.month,
          _startDate.day,
          picked.hour,
          picked.minute,
        );
        
        // If end time is now before start time, adjust it
        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate.add(const Duration(hours: 1));
        }
      });
    }
  }
  
  Future<void> _selectEndTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_endDate),
    );
    
    if (picked != null) {
      final newEndTime = DateTime(
        _endDate.year,
        _endDate.month,
        _endDate.day,
        picked.hour,
        picked.minute,
      );
      
      // Ensure end time is after start time
      if (newEndTime.isAfter(_startDate)) {
        setState(() {
          _endDate = newEndTime;
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('End time must be after start time'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final timeFormat = DateFormat('h:mm a');
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Event'),
        centerTitle: false,
        actions: [
          TextButton.icon(
            onPressed: _saveEvent,
            icon: const Icon(Icons.check),
            label: const Text('SAVE'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            // Date display
            Card(
              margin: const EdgeInsets.only(bottom: 16),
              elevation: 0,
              color: colorScheme.primaryContainer.withOpacity(0.3),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      DateFormat.yMMMEd().format(widget.initialDate),
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onPrimaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
            // Title field
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Event Title',
                hintText: 'Enter event title',
                prefixIcon: Icon(Icons.title),
              ),
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a title';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 16),
            
            // Description field
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description',
                hintText: 'Enter event details',
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a description';
                }
                return null;
              },
            ),
            
            const SizedBox(height: 24),
            
            // Time selection
            Text(
              'Event Time',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            
            const SizedBox(height: 12),
            
            // Start time
            ListTile(
              leading: const Icon(Icons.schedule),
              title: const Text('Start Time'),
              subtitle: Text(timeFormat.format(_startDate)),
              trailing: FilledButton.tonal(
                onPressed: _selectStartTime,
                child: const Text('Select'),
              ),
            ),
            
            // End time
            ListTile(
              leading: const Icon(Icons.schedule_outlined),
              title: const Text('End Time'),
              subtitle: Text(timeFormat.format(_endDate)),
              trailing: FilledButton.tonal(
                onPressed: _selectEndTime,
                child: const Text('Select'),
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Productive activity toggle
            SwitchListTile(
              title: const Text('Productive Activity'),
              subtitle: const Text('Count this event as productive time'),
              value: _isProductiveActivity,
              secondary: Icon(
                _isProductiveActivity ? Icons.check_circle : Icons.check_circle_outline,
                color: _isProductiveActivity ? colorScheme.primary : null,
              ),
              onChanged: (value) {
                setState(() {
                  _isProductiveActivity = value;
                });
              },
            ),
            
            const SizedBox(height: 24),
            
            // Color selection
            Text(
              'Event Color',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            
            const SizedBox(height: 12),
            
            Wrap(
              spacing: 12,
              children: _colorOptions.map((colorHex) {
                final color = Color(int.parse(colorHex.substring(1), radix: 16) + 0xFF000000);
                final isSelected = _selectedColor == colorHex;
                
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedColor = colorHex;
                    });
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected ? colorScheme.onSurface : Colors.transparent,
                        width: 2,
                      ),
                      boxShadow: [
                        if (isSelected)
                          BoxShadow(
                            color: colorScheme.shadow.withOpacity(0.2),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                      ],
                    ),
                    child: isSelected
                        ? Icon(
                            Icons.check,
                            color: ThemeData.estimateBrightnessForColor(color) == Brightness.dark
                                ? Colors.white
                                : Colors.black,
                          )
                        : null,
                  ),
                );
              }).toList(),
            ),
            
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
} 