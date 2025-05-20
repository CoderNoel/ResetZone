import 'dart:math';
import 'package:flutter/material.dart';
import '../models/leaderboard.dart';

class LeaderboardService extends ChangeNotifier {
  final List<LeaderboardGroup> _groups = [];
  final Map<String, List<LeaderboardEntry>> _entriesByGroup = {};
  
  List<LeaderboardGroup> get groups => _groups;
  
  LeaderboardService() {
    _generateMockData();
  }
  
  List<LeaderboardEntry> getEntriesForGroup(String groupId) {
    return _entriesByGroup[groupId] ?? [];
  }
  
  void _generateMockData() {
    // Create mock leaderboard groups
    final studyGroup = LeaderboardGroup(
      id: '1',
      name: 'Study Buddies',
      description: 'Friends from university trying to reduce screen time',
      creatorId: 'defaultUser',
      memberIds: ['defaultUser', 'user1', 'user2', 'user3', 'user4'],
      createdAt: DateTime.now().subtract(const Duration(days: 30)),
      iconUrl: 'assets/images/study_group.png',
    );
    
    final familyGroup = LeaderboardGroup(
      id: '2',
      name: 'Family Challenge',
      description: 'Family members competing for least screen time',
      creatorId: 'user2',
      memberIds: ['defaultUser', 'user5', 'user6', 'user7'],
      createdAt: DateTime.now().subtract(const Duration(days: 15)),
      iconUrl: 'assets/images/family_group.png',
    );
    
    final publicGroup = LeaderboardGroup(
      id: '3',
      name: 'Brisbane Students',
      description: 'Students in Brisbane area competing',
      creatorId: 'user8',
      memberIds: ['defaultUser', 'user9', 'user10', 'user11', 'user12', 'user13'],
      createdAt: DateTime.now().subtract(const Duration(days: 7)),
      iconUrl: 'assets/images/public_group.png',
      isPublic: true,
    );
    
    _groups.addAll([studyGroup, familyGroup, publicGroup]);
    
    // Create mock entries for each group
    final random = Random();
    
    // Study group entries
    final studyEntries = [
      LeaderboardEntry(
        userId: 'defaultUser',
        userName: 'You',
        userAvatarUrl: 'assets/images/default_avatar.png',
        totalUsageMinutes: random.nextInt(60) + 30,
        rank: 2,
        dailyGoalMinutes: 120,
        consecutiveDaysOnTrack: 5,
      ),
      LeaderboardEntry(
        userId: 'user1',
        userName: 'Alex',
        userAvatarUrl: 'assets/images/avatar1.png',
        totalUsageMinutes: random.nextInt(30) + 20,
        rank: 1,
        dailyGoalMinutes: 90,
        consecutiveDaysOnTrack: 7,
      ),
      LeaderboardEntry(
        userId: 'user2',
        userName: 'Jamie',
        userAvatarUrl: 'assets/images/avatar2.png',
        totalUsageMinutes: random.nextInt(90) + 60,
        rank: 3,
        dailyGoalMinutes: 120,
        consecutiveDaysOnTrack: 3,
      ),
      LeaderboardEntry(
        userId: 'user3',
        userName: 'Taylor',
        userAvatarUrl: 'assets/images/avatar3.png',
        totalUsageMinutes: random.nextInt(120) + 90,
        rank: 4,
        dailyGoalMinutes: 90,
        consecutiveDaysOnTrack: 0,
      ),
      LeaderboardEntry(
        userId: 'user4',
        userName: 'Jordan',
        userAvatarUrl: 'assets/images/avatar4.png',
        totalUsageMinutes: random.nextInt(150) + 120,
        rank: 5,
        dailyGoalMinutes: 150,
        consecutiveDaysOnTrack: 1,
      ),
    ];
    
    // Family group entries
    final familyEntries = [
      LeaderboardEntry(
        userId: 'defaultUser',
        userName: 'You',
        userAvatarUrl: 'assets/images/default_avatar.png',
        totalUsageMinutes: random.nextInt(60) + 30,
        rank: 3,
        dailyGoalMinutes: 120,
        consecutiveDaysOnTrack: 5,
      ),
      LeaderboardEntry(
        userId: 'user5',
        userName: 'Mom',
        userAvatarUrl: 'assets/images/avatar5.png',
        totalUsageMinutes: random.nextInt(30) + 15,
        rank: 1,
        dailyGoalMinutes: 60,
        consecutiveDaysOnTrack: 14,
      ),
      LeaderboardEntry(
        userId: 'user6',
        userName: 'Dad',
        userAvatarUrl: 'assets/images/avatar6.png',
        totalUsageMinutes: random.nextInt(40) + 20,
        rank: 2,
        dailyGoalMinutes: 90,
        consecutiveDaysOnTrack: 10,
      ),
      LeaderboardEntry(
        userId: 'user7',
        userName: 'Sibling',
        userAvatarUrl: 'assets/images/avatar7.png',
        totalUsageMinutes: random.nextInt(180) + 120,
        rank: 4,
        dailyGoalMinutes: 180,
        consecutiveDaysOnTrack: 0,
      ),
    ];
    
    // Public group entries (only showing top 5)
    final publicEntries = [
      LeaderboardEntry(
        userId: 'user9',
        userName: 'TopStudent',
        userAvatarUrl: 'assets/images/avatar9.png',
        totalUsageMinutes: random.nextInt(30) + 10,
        rank: 1,
        dailyGoalMinutes: 60,
        consecutiveDaysOnTrack: 21,
      ),
      LeaderboardEntry(
        userId: 'user10',
        userName: 'Achiever',
        userAvatarUrl: 'assets/images/avatar10.png',
        totalUsageMinutes: random.nextInt(45) + 15,
        rank: 2,
        dailyGoalMinutes: 90,
        consecutiveDaysOnTrack: 15,
      ),
      LeaderboardEntry(
        userId: 'defaultUser',
        userName: 'You',
        userAvatarUrl: 'assets/images/default_avatar.png',
        totalUsageMinutes: random.nextInt(60) + 30,
        rank: 3,
        dailyGoalMinutes: 120,
        consecutiveDaysOnTrack: 5,
      ),
      LeaderboardEntry(
        userId: 'user11',
        userName: 'Studious',
        userAvatarUrl: 'assets/images/avatar11.png',
        totalUsageMinutes: random.nextInt(90) + 45,
        rank: 4,
        dailyGoalMinutes: 120,
        consecutiveDaysOnTrack: 3,
      ),
      LeaderboardEntry(
        userId: 'user12',
        userName: 'FocusedMind',
        userAvatarUrl: 'assets/images/avatar12.png',
        totalUsageMinutes: random.nextInt(120) + 60,
        rank: 5,
        dailyGoalMinutes: 150,
        consecutiveDaysOnTrack: 2,
      ),
    ];
    
    // Add entries to map
    _entriesByGroup['1'] = studyEntries;
    _entriesByGroup['2'] = familyEntries;
    _entriesByGroup['3'] = publicEntries;
  }
  
  // Create a new leaderboard group
  void createGroup(LeaderboardGroup group) {
    _groups.add(group);
    _entriesByGroup[group.id] = [];
    notifyListeners();
  }
  
  // Join an existing group
  void joinGroup(String groupId) {
    final group = _groups.firstWhere((g) => g.id == groupId);
    if (!group.memberIds.contains('defaultUser')) {
      final updatedGroup = LeaderboardGroup(
        id: group.id,
        name: group.name,
        description: group.description,
        creatorId: group.creatorId,
        memberIds: [...group.memberIds, 'defaultUser'],
        createdAt: group.createdAt,
        iconUrl: group.iconUrl,
        isPublic: group.isPublic,
      );
      
      final index = _groups.indexWhere((g) => g.id == groupId);
      _groups[index] = updatedGroup;
      notifyListeners();
    }
  }
  
  // Leave a group
  void leaveGroup(String groupId) {
    final group = _groups.firstWhere((g) => g.id == groupId);
    if (group.memberIds.contains('defaultUser')) {
      final updatedMemberIds = group.memberIds.where((id) => id != 'defaultUser').toList();
      
      final updatedGroup = LeaderboardGroup(
        id: group.id,
        name: group.name,
        description: group.description,
        creatorId: group.creatorId,
        memberIds: updatedMemberIds,
        createdAt: group.createdAt,
        iconUrl: group.iconUrl,
        isPublic: group.isPublic,
      );
      
      final index = _groups.indexWhere((g) => g.id == groupId);
      _groups[index] = updatedGroup;
      notifyListeners();
    }
  }
  
  // Get a group by its ID
  LeaderboardGroup? getGroupById(String groupId) {
    try {
      return _groups.firstWhere((g) => g.id == groupId);
    } catch (e) {
      return null;
    }
  }
  
  // Add a new group (alias for createGroup)
  void addGroup(LeaderboardGroup group) {
    createGroup(group);
  }
} 