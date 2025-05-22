import 'package:flutter/material.dart';

class NameInputDialog extends StatefulWidget {
  final String initialName;
  final String title;
  final String message;
  final String buttonText;
  
  const NameInputDialog({
    super.key, 
    this.initialName = '',
    this.title = 'Enter Your Name',
    this.message = 'Please enter your name so we can personalize your experience.',
    this.buttonText = 'Continue',
  });

  @override
  State<NameInputDialog> createState() => _NameInputDialogState();
}

class _NameInputDialogState extends State<NameInputDialog> {
  late final TextEditingController _nameController;
  bool _isValid = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _validateInput();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _validateInput() {
    setState(() {
      _isValid = _nameController.text.trim().isNotEmpty;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return AlertDialog(
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.message),
          const SizedBox(height: 16),
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
              border: OutlineInputBorder(),
            ),
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            onChanged: (_) => _validateInput(),
          ),
        ],
      ),
      actions: [
        if (widget.initialName.isNotEmpty)
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        FilledButton(
          onPressed: _isValid 
              ? () => Navigator.of(context).pop(_nameController.text.trim())
              : null,
          child: Text(widget.buttonText),
        ),
      ],
    );
  }
} 