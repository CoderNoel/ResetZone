import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/leaderboard_service.dart';
import '../widgets/leaderboard_entry_card.dart';
import '../models/leaderboard.dart';
import '../utils/responsive_utils.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  String _selectedGroupId = '';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final leaderboardService = Provider.of<LeaderboardService>(context, listen: false);
      if (leaderboardService.groups.isNotEmpty) {
        setState(() {
          _selectedGroupId = leaderboardService.groups.first.id;
          _isLoading = true;
        });
        Future.delayed(const Duration(milliseconds: 800), () {
          setState(() {
            _isLoading = false;
          });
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
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Social',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 180, // Further increased height to prevent overflow
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  itemCount: groups.length + 1,
                  itemBuilder: (context, index) {
                    if (index == groups.length) {
                      return _buildCreateGroupButton();
                    }
                    final group = groups[index];
                    final isSelected = group.id == _selectedGroupId;
                    return _buildGroupCard(group, isSelected);
                  },
                ),
              ),
            ),
            SliverToBoxAdapter(child: const SizedBox(height: 8)),
            if (_selectedGroupId.isNotEmpty && !_isLoading)
              SliverToBoxAdapter(
                child: _buildGroupDescription(
                  leaderboardService.getGroupById(_selectedGroupId)!,
                ),
              ),
            SliverToBoxAdapter(child: const SizedBox(height: 8)),
            // Flatten the leaderboard content directly into main CustomScrollView
            if (_isLoading)
              SliverFillRemaining(
                child: _buildLoadingState(),
              )
            else if (_selectedGroupId.isNotEmpty)
              ..._buildLeaderboardSlivers(_selectedGroupId)
            else
              SliverFillRemaining(
                child: const Center(child: Text('Select a group to view leaderboard')),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showInviteFriendsDialog(context),
        icon: const Icon(Icons.group_add),
        label: const Text('Invite Friends'),
      ),
    );
  }

  Widget _buildGroupCard(LeaderboardGroup group, bool isSelected) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final cardWidth = screenWidth < 360 ? 180.0 : (screenWidth < 400 ? 200.0 : 220.0);
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedGroupId = group.id;
          _isLoading = true;
        });
        Future.delayed(const Duration(milliseconds: 500), () {
          setState(() {
            _isLoading = false;
          });
        });
      },
      child: Container(
        width: cardWidth,
        margin: EdgeInsets.only(right: screenWidth < 360 ? 12.0 : 16.0),
        constraints: BoxConstraints(
          maxHeight: 180.0,
          minHeight: 140.0,
        ),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primaryContainer : colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? colorScheme.primary : colorScheme.outline.withOpacity(0.3),
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Padding(
          padding: EdgeInsets.all(screenWidth < 360 ? 12.0 : 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(screenWidth < 360 ? 8.0 : 10.0),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.surfaceContainerHighest,
                      shape: BoxShape.circle,
                      boxShadow: isSelected ? [
                        BoxShadow(
                          color: colorScheme.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ] : null,
                    ),
                    child: Icon(
                      Icons.group,
                      color: isSelected ? Colors.white : colorScheme.onSurfaceVariant,
                      size: screenWidth < 360 ? 16.0 : 20.0,
                    ),
                  ),
                  SizedBox(width: screenWidth < 360 ? 8.0 : 12.0),
                  Expanded(
                    child: Text(
                      group.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: screenWidth < 360 ? 14.0 : 16.0,
                        color: isSelected ? colorScheme.onPrimaryContainer : colorScheme.onSurface,
                      ),
                      maxLines: 1,
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenWidth < 360 ? 8.0 : 12.0),
              Flexible(
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth < 360 ? 8.0 : 12.0,
                    vertical: screenWidth < 360 ? 4.0 : 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected 
                        ? colorScheme.primary.withOpacity(0.1)
                        : colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: screenWidth < 360 ? 12.0 : 14.0,
                        color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          '${group.memberIds.length}',
                          style: TextStyle(
                            fontSize: screenWidth < 360 ? 10.0 : 12.0,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                      SizedBox(width: screenWidth < 360 ? 6.0 : 8.0),
                      Icon(
                        group.isPublic ? Icons.public : Icons.lock_outlined,
                        size: screenWidth < 360 ? 12.0 : 14.0,
                        color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          group.isPublic ? 'Public' : 'Private',
                          style: TextStyle(
                            fontSize: screenWidth < 360 ? 10.0 : 12.0,
                            fontWeight: FontWeight.w500,
                            color: isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
               if (isSelected) SizedBox(height: screenWidth < 360 ? 6.0 : 8.0),
               if (isSelected)
                 Container(
                   padding: EdgeInsets.symmetric(
                     horizontal: screenWidth < 360 ? 6.0 : 8.0,
                     vertical: screenWidth < 360 ? 3.0 : 4.0,
                   ),
                   decoration: BoxDecoration(
                     color: colorScheme.primary,
                     borderRadius: BorderRadius.circular(8),
                   ),
                   child: Text(
                     'ACTIVE',
                     style: TextStyle(
                       fontSize: screenWidth < 360 ? 9.0 : 10.0,
                       fontWeight: FontWeight.w700,
                       color: Colors.white,
                       letterSpacing: 0.5,
                     ),
                   ),
                 ),
               if (isSelected && group.creatorId != 'defaultUser') SizedBox(height: screenWidth < 360 ? 4.0 : 6.0),
               if (isSelected && group.creatorId != 'defaultUser')
                 GestureDetector(
                   onTap: () => _showLeaveGroupDialog(context, group),
                   child: Text(
                     'Leave Group',
                     style: TextStyle(
                       fontSize: screenWidth < 360 ? 10.0 : 12.0,
                       color: colorScheme.error,
                       fontWeight: FontWeight.w600,
                     ),
                   ),
                 ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCreateGroupButton() {
    final colorScheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: _showCreateGroupDialog,
      child: Container(
        width: 130,
        margin: const EdgeInsets.only(right: 16, bottom: 8, top: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: colorScheme.primary.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: colorScheme.primary.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.add,
                size: 24,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Create New',
              style: TextStyle(
                fontSize: 14,
                color: colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 4),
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
      child: Card(
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          group.isPublic ? Icons.public : Icons.group_outlined,
                          size: 16,
                          color: colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            group.name,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      group.description,
                      style: TextStyle(
                        color: colorScheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (group.creatorId != 'defaultUser')
                TextButton(
                  onPressed: () => _showLeaveGroupDialog(context, group),
                  child: const Text('Leave'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // New method that returns a list of slivers instead of a CustomScrollView
  List<Widget> _buildLeaderboardSlivers(String groupId) {
    final leaderboardService = Provider.of<LeaderboardService>(context);
    final entries = leaderboardService.getEntriesForGroup(groupId);
    final colorScheme = Theme.of(context).colorScheme;

    if (entries.isEmpty) {
      return [
        SliverFillRemaining(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerHighest.withOpacity(0.3),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.emoji_events_outlined,
                    size: 48,
                    color: colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'No entries in this leaderboard yet',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32.0),
                  child: Text(
                    'Invite friends to join this group and start competing',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: () => _showInviteFriendsDialog(context),
                  child: const Text('Invite Friends'),
                ),
              ],
            ),
          ),
        ),
      ];
    }

    // Find best and worst performers
    LeaderboardEntry? bestPerformer;
    LeaderboardEntry? worstPerformer;
    final sortedEntries = List<LeaderboardEntry>.from(entries)
      ..sort((a, b) => a.totalUsageMinutes.compareTo(b.totalUsageMinutes));
    if (sortedEntries.isNotEmpty) {
      bestPerformer = sortedEntries.first;
      worstPerformer = sortedEntries.last;
    }

    List<Widget> slivers = [];

    // Highlights section
    if (bestPerformer != null && worstPerformer != null) {
      slivers.add(
        SliverToBoxAdapter(
          child: _buildHighlightedPerformers(bestPerformer, worstPerformer),
        ),
      );
    }
    
    // Leaderboard header
    slivers.add(
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Text(
            'Leaderboard',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
      ),
    );
    
    // Leaderboard entries
    slivers.add(
      SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final entry = sortedEntries[index];
            final isCurrentUser = entry.userId == 'defaultUser';
            final updatedEntry = LeaderboardEntry(
              userId: entry.userId,
              userName: entry.userName,
              userAvatarUrl: entry.userAvatarUrl,
              totalUsageMinutes: entry.totalUsageMinutes,
              rank: index + 1,
              dailyGoalMinutes: entry.dailyGoalMinutes,
              consecutiveDaysOnTrack: entry.consecutiveDaysOnTrack,
            );
            return LeaderboardEntryCard(
              entry: updatedEntry,
              isCurrentUser: isCurrentUser,
              onTap: () => _showUserDetailsBottomSheet(context, updatedEntry),
            );
          },
          childCount: sortedEntries.length,
        ),
      ),
    );
    
    // Bottom padding to account for floating action button
    slivers.add(
      SliverToBoxAdapter(
        child: SizedBox(height: 88),
      ),
    );

    return slivers;
  }

  Widget _buildLoadingState() {
    return const Center(
      child: CircularProgressIndicator(),
    );
  }

  void _showUserDetailsBottomSheet(BuildContext context, LeaderboardEntry entry) {
    final colorScheme = Theme.of(context).colorScheme;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    child: Icon(
                      Icons.person,
                      color: colorScheme.primary,
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.userName,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          'Rank #${entry.rank}',
                          style: TextStyle(
                            color: _getRankColor(entry.rank, colorScheme),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildStatisticTile(
                'Daily Screen Time',
                '${entry.totalUsageMinutes} min',
                Icons.smartphone,
                colorScheme.tertiary,
              ),
              _buildStatisticTile(
                'Daily Goal',
                '${entry.dailyGoalMinutes} min',
                Icons.flag,
                colorScheme.primary,
              ),
              _buildStatisticTile(
                'Streak',
                '${entry.consecutiveDaysOnTrack} days',
                Icons.local_fire_department,
                colorScheme.error,
              ),
              const SizedBox(height: 16),
              if (entry.userId != 'defaultUser')
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Challenge sent to ${entry.userName}!'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                  icon: const Icon(Icons.flag_outlined),
                  label: const Text('Challenge'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 45),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticTile(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
                Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Create New Group',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: nameController,
                        decoration: InputDecoration(
                          labelText: 'Group Name',
                          hintText: 'e.g., Study Buddies',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          hintText: 'e.g., Friends from university',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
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
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Make this group public',
                                  style: const TextStyle(fontSize: 16),
                                ),
                                Text(
                                  'Anyone can find and join this group',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text('Cancel'),
                          ),
                          const SizedBox(width: 16),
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
                                  _isLoading = true;
                                });
                                Navigator.of(context).pop();
                                Future.delayed(const Duration(milliseconds: 500), () {
                                  setState(() {
                                    _isLoading = false;
                                  });
                                });
                              }
                            },
                            child: const Text('Create'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showLeaveGroupDialog(BuildContext context, LeaderboardGroup group) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Leave Group'),
        content: Text('Are you sure you want to leave "${group.name}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final leaderboardService = Provider.of<LeaderboardService>(context, listen: false);
              leaderboardService.leaveGroup(group.id);
              if (leaderboardService.groups.isNotEmpty) {
                setState(() {
                  _selectedGroupId = leaderboardService.groups.first.id;
                });
              } else {
                setState(() {
                  _selectedGroupId = '';
                });
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('You left "${group.name}"'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }

  void _showInviteFriendsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.share,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Invite Friends',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                          ),
                          Text(
                            'Share your progress with friends',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                _buildInviteOption('Copy Link', Icons.link),
                _buildInviteOption('WhatsApp', Icons.chat),
                _buildInviteOption('Email', Icons.email),
                _buildInviteOption('More Options', Icons.more_horiz),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(double.infinity, 45),
                  ),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInviteOption(String title, IconData icon) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      contentPadding: EdgeInsets.zero,
      onTap: () {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Invitation link copied!'),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }

  Color _getRankColor(int rank, ColorScheme colorScheme) {
    switch (rank) {
      case 1:
        return const Color(0xFFFFD700); // Gold
      case 2:
        return const Color(0xFFC0C0C0); // Silver
      case 3:
        return const Color(0xFFCD7F32); // Bronze
      default:
        return colorScheme.primary;
    }
  }

  Widget _buildHighlightedPerformers(LeaderboardEntry bestPerformer, LeaderboardEntry worstPerformer) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  colorScheme.primary,
                  colorScheme.primaryContainer,
                ],
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.centerLeft,
            child: Row(
              children: [
                Icon(
                  Icons.stars_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  'Today\'s Highlights',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: _buildHighlightCard(
                    context: context,
                    name: bestPerformer.userName,
                    value: '${bestPerformer.totalUsageMinutes} min',
                    label: 'Least Screen Time',
                    icon: Icons.emoji_events_rounded,
                    isPositive: true,
                    onTap: () => _showUserDetailsBottomSheet(context, bestPerformer),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildHighlightCard(
                    context: context,
                    name: worstPerformer.userName,
                    value: '${worstPerformer.totalUsageMinutes} min',
                    label: 'Most Screen Time',
                    icon: Icons.warning_rounded,
                    isPositive: false,
                    onTap: () => _showUserDetailsBottomSheet(context, worstPerformer),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHighlightCard({
    required BuildContext context,
    required String name,
    required String value,
    required String label,
    required IconData icon,
    required bool isPositive,
    required VoidCallback onTap,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    
    // Simplified and more reliable color scheme
    final primaryColor = isPositive 
        ? Colors.green // Simple green
        : Colors.red; // Simple red
    
    final bgColor = isPositive
        ? Colors.green.withOpacity(0.1) // Light green background
        : Colors.red.withOpacity(0.1); // Light red background
    
    // Use high contrast colors for text - always dark for readability
    final textColor = Colors.black87;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: primaryColor.withOpacity(0.3),
            width: 1,
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              name,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: textColor, // Always black for visibility
                  ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: primaryColor,
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                    fontSize: 20,
                  ),
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ],
        ),
      ),
    );
  }
}
