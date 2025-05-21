import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/user.dart';
import '../services/user_preferences_service.dart';
import '../widgets/name_input_dialog.dart';

class ProfileEditScreen extends StatefulWidget {
  const ProfileEditScreen({super.key});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  late User? _user;
  
  @override
  void initState() {
    super.initState();
    _user = Provider.of<UserPreferencesService>(context, listen: false).currentUser;
  }
  
  Future<void> _updateName(BuildContext context) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => NameInputDialog(
        initialName: _user?.name ?? '',
        title: 'Update Name',
        message: 'Enter your name below:',
        buttonText: 'Save',
      ),
    );
    
    if (result != null && result.isNotEmpty) {
      final userPrefs = Provider.of<UserPreferencesService>(context, listen: false);
      await userPrefs.updateUserName(result);
      setState(() {
        _user = userPrefs.currentUser;
      });
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Name updated successfully'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Profile'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 24),
              
              // Profile Avatar
              Hero(
                tag: 'profile_avatar',
                child: CircleAvatar(
                  radius: 50,
                  backgroundColor: colorScheme.primary,
                  child: Text(
                    _user?.name.isNotEmpty == true 
                        ? _user!.name.substring(0, 1).toUpperCase()
                        : '?',
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 32),
              
              // Name
              Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: colorScheme.surfaceContainerHigh,
                child: ListTile(
                  title: const Text('Name'),
                  subtitle: Text(
                    _user?.name.isNotEmpty == true ? _user!.name : 'Not set',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: _user?.name.isNotEmpty == true
                          ? colorScheme.onSurface
                          : colorScheme.error,
                    ),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _updateName(context),
                  ),
                ),
              ),
              
              const SizedBox(height: 16),
              
              // Email - just display, no edit functionality
              Card(
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                color: colorScheme.surfaceContainerHigh,
                child: ListTile(
                  title: const Text('Email'),
                  subtitle: Text(
                    _user?.email ?? 'Not set',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 40),
              
              // Account ID info
              Text(
                'Account ID: ${_user?.id ?? 'Unknown'}',
                style: TextStyle(
                  fontSize: 12,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
} 