import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/leaderboard_service.dart';
import '../widgets/leaderboard_entry_card.dart';
import '../theme/app_theme.dart';
import '../models/leaderboard.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String _selectedGroupId = '';
  
  @override
  void initState() {
    super.initState();
    // Select the first group by default once the widget is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final leaderboardService = Provider.of<LeaderboardService>(context, listen: false);
      if (leaderboardService.groups.isNotEmpty) {
        setState(() {
          _selectedGroupId = leaderboardService.groups.first.id;
        });
      }
    });
  }
  
  @override
  Widget build(BuildContext context) {
    final leaderboardService = Provider.of<LeaderboardService>(context);
    final groups = leaderboardService.groups;
    final colorScheme = Theme.of(context).colorScheme;
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Text(
                'Leaderboard',
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
            
            // Group selector
            SizedBox(
              height: 100,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                itemCount: groups.length + 1, // +1 for the "Create New" button
                itemBuilder: (context, index) {
                  if (index == groups.length) {
                    // Create new group button
                    return _buildCreateGroupButton();
                  }
                  
                  final group = groups[index];
                  final isSelected = group.id == _selectedGroupId;
                  
                  return _buildGroupCard(group, isSelected);
                },
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Group description
            if (_selectedGroupId.isNotEmpty)
              _buildGroupDescription(
                leaderboardService.getGroupById(_selectedGroupId)!,
              ),
            
            const SizedBox(height: 16),
            
            // Leaderboard entries
            Expanded(
              child: _selectedGroupId.isNotEmpty
                  ? _buildLeaderboardEntries(_selectedGroupId)
                  : const Center(
                      child: Text('Select a group to view leaderboard'),
                    ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildGroupCard(LeaderboardGroup group, bool isSelected) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGroupId = group.id;
        });
      },
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: isSelected ? Colors.white.withOpacity(0.2) : colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                group.isPublic ? Icons.public : Icons.group,
                color: isSelected ? Colors.white : colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              group.name,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: isSelected ? Colors.white : colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              '${group.memberIds.length} members',
              style: TextStyle(
                color: isSelected
                    ? Colors.white.withOpacity(0.8)
                    : colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildCreateGroupButton() {
    final colorScheme = Theme.of(context).colorScheme;
    
    return GestureDetector(
      onTap: () {
        // Show dialog to create new group
        _showCreateGroupDialog();
      },
      child: Container(
        width: 120,
        margin: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colorScheme.primary.withOpacity(0.3),
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Create New',
              style: TextStyle(
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              'Group',
              style: TextStyle(
                color: colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildGroupDescription(LeaderboardGroup group) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            group.name,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          Text(
            group.description,
            style: TextStyle(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildLeaderboardEntries(String groupId) {
    final leaderboardService = Provider.of<LeaderboardService>(context);
    final entries = leaderboardService.getEntriesForGroup(groupId);
    
    if (entries.isEmpty) {
      return const Center(
        child: Text('No entries in this leaderboard yet'),
      );
    }
    
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 16),
      itemCount: entries.length,
      itemBuilder: (context, index) {
        final entry = entries[index];
        final isCurrentUser = entry.userId == 'defaultUser';
        
        return LeaderboardEntryCard(
          entry: entry,
          isCurrentUser: isCurrentUser,
          onTap: () {
            // Show user details or actions
          },
        );
      },
    );
  }
  
  void _showCreateGroupDialog() {
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    bool isPublic = false;
    
    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('Create New Group'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Group Name',
                        hintText: 'e.g., Study Buddies',
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        hintText: 'e.g., Friends from university',
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Checkbox(
                          value: isPublic,
                          onChanged: (value) {
                            setState(() {
                              isPublic = value ?? false;
                            });
                          },
                        ),
                        Text('Make this group public'),
                      ],
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    if (nameController.text.isNotEmpty) {
                      final leaderboardService =
                          Provider.of<LeaderboardService>(context, listen: false);
                      
                      final newGroup = LeaderboardGroup(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        name: nameController.text,
                        description: descriptionController.text,
                        creatorId: 'defaultUser',
                        isPublic: isPublic,
                        memberIds: ['defaultUser'],
                      );
                      
                      leaderboardService.addGroup(newGroup);
                      setState(() {
                        _selectedGroupId = newGroup.id;
                      });
                      
                      Navigator.of(context).pop();
                    }
                  },
                  child: Text('Create'),
                ),
              ],
            );
          },
        );
      },
    );
  }
} 