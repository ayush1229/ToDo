import 'package:sqflite/sqflite.dart';

/// High-speed cache for aggregate counts
/// Avoids expensive aggregate queries
class UserStatsModel {
  final int? id; // Should always be 1 (single row)
  final int totalTasksCompleted;
  final int totalFocusSessions;
  final int totalFocusMinutes;
  
  // Category counts
  final int workTasksCompleted;
  final int fitnessTasksCompleted;
  final int homeTasksCompleted;
  final int personalTasksCompleted;
  final int shoppingTasksCompleted;
  final int learningTasksCompleted;
  
  // Time-of-day counts
  final int earlyBirdTasks; // Before 9am
  final int lunchSprintTasks; // 12pm-2pm
  final int nightOwlTasks; // After 11pm
  
  // Quality metrics
  final int highPriorityTasksCompleted;
  final int tasksCompletedOnTime; // Not overdue
  final int overdueTasks;
  
  final DateTime updatedAt;

  UserStatsModel({
    this.id = 1,
    this.totalTasksCompleted = 0,
    this.totalFocusSessions = 0,
    this.totalFocusMinutes = 0,
    this.workTasksCompleted = 0,
    this.fitnessTasksCompleted = 0,
    this.homeTasksCompleted = 0,
    this.personalTasksCompleted = 0,
    this.shoppingTasksCompleted = 0,
    this.learningTasksCompleted = 0,
    this.earlyBirdTasks = 0,
    this.lunchSprintTasks = 0,
    this.nightOwlTasks = 0,
    this.highPriorityTasksCompleted = 0,
    this.tasksCompletedOnTime = 0,
    this.overdueTasks = 0,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'totalTasksCompleted': totalTasksCompleted,
      'totalFocusSessions': totalFocusSessions,
      'totalFocusMinutes': totalFocusMinutes,
      'workTasksCompleted': workTasksCompleted,
      'fitnessTasksCompleted': fitnessTasksCompleted,
      'homeTasksCompleted': homeTasksCompleted,
      'personalTasksCompleted': personalTasksCompleted,
      'shoppingTasksCompleted': shoppingTasksCompleted,
      'learningTasksCompleted': learningTasksCompleted,
      'earlyBirdTasks': earlyBirdTasks,
      'lunchSprintTasks': lunchSprintTasks,
      'nightOwlTasks': nightOwlTasks,
      'highPriorityTasksCompleted': highPriorityTasksCompleted,
      'tasksCompletedOnTime': tasksCompletedOnTime,
      'overdueTasks': overdueTasks,
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from database map
  factory UserStatsModel.fromMap(Map<String, dynamic> map) {
    return UserStatsModel(
      id: map['id'] as int?,
      totalTasksCompleted: (map['totalTasksCompleted'] as int?) ?? 0,
      totalFocusSessions: (map['totalFocusSessions'] as int?) ?? 0,
      totalFocusMinutes: (map['totalFocusMinutes'] as int?) ?? 0,
      workTasksCompleted: (map['workTasksCompleted'] as int?) ?? 0,
      fitnessTasksCompleted: (map['fitnessTasksCompleted'] as int?) ?? 0,
      homeTasksCompleted: (map['homeTasksCompleted'] as int?) ?? 0,
      personalTasksCompleted: (map['personalTasksCompleted'] as int?) ?? 0,
      shoppingTasksCompleted: (map['shoppingTasksCompleted'] as int?) ?? 0,
      learningTasksCompleted: (map['learningTasksCompleted'] as int?) ?? 0,
      earlyBirdTasks: (map['earlyBirdTasks'] as int?) ?? 0,
      lunchSprintTasks: (map['lunchSprintTasks'] as int?) ?? 0,
      nightOwlTasks: (map['nightOwlTasks'] as int?) ?? 0,
      highPriorityTasksCompleted: (map['highPriorityTasksCompleted'] as int?) ?? 0,
      tasksCompletedOnTime: (map['tasksCompletedOnTime'] as int?) ?? 0,
      overdueTasks: (map['overdueTasks'] as int?) ?? 0,
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  // CopyWith for incremental updates
  UserStatsModel copyWith({
    int? totalTasksCompleted,
    int? totalFocusSessions,
    int? totalFocusMinutes,
    int? workTasksCompleted,
    int? fitnessTasksCompleted,
    int? homeTasksCompleted,
    int? personalTasksCompleted,
    int? shoppingTasksCompleted,
    int? learningTasksCompleted,
    int? earlyBirdTasks,
    int? lunchSprintTasks,
    int? nightOwlTasks,
    int? highPriorityTasksCompleted,
    int? tasksCompletedOnTime,
    int? overdueTasks,
    DateTime? updatedAt,
  }) {
    return UserStatsModel(
      id: id,
      totalTasksCompleted: totalTasksCompleted ?? this.totalTasksCompleted,
      totalFocusSessions: totalFocusSessions ?? this.totalFocusSessions,
      totalFocusMinutes: totalFocusMinutes ?? this.totalFocusMinutes,
      workTasksCompleted: workTasksCompleted ?? this.workTasksCompleted,
      fitnessTasksCompleted: fitnessTasksCompleted ?? this.fitnessTasksCompleted,
      homeTasksCompleted: homeTasksCompleted ?? this.homeTasksCompleted,
      personalTasksCompleted: personalTasksCompleted ?? this.personalTasksCompleted,
      shoppingTasksCompleted: shoppingTasksCompleted ?? this.shoppingTasksCompleted,
      learningTasksCompleted: learningTasksCompleted ?? this.learningTasksCompleted,
      earlyBirdTasks: earlyBirdTasks ?? this.earlyBirdTasks,
      lunchSprintTasks: lunchSprintTasks ?? this.lunchSprintTasks,
      nightOwlTasks: nightOwlTasks ?? this.nightOwlTasks,
      highPriorityTasksCompleted: highPriorityTasksCompleted ?? this.highPriorityTasksCompleted,
      tasksCompletedOnTime: tasksCompletedOnTime ?? this.tasksCompletedOnTime,
      overdueTasks: overdueTasks ?? this.overdueTasks,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // SQL table creation
  static String get createTableSql => '''
    CREATE TABLE user_stats (
      id INTEGER PRIMARY KEY,
      totalTasksCompleted INTEGER NOT NULL DEFAULT 0,
      totalFocusSessions INTEGER NOT NULL DEFAULT 0,
      totalFocusMinutes INTEGER NOT NULL DEFAULT 0,
      workTasksCompleted INTEGER NOT NULL DEFAULT 0,
      fitnessTasksCompleted INTEGER NOT NULL DEFAULT 0,
      homeTasksCompleted INTEGER NOT NULL DEFAULT 0,
      personalTasksCompleted INTEGER NOT NULL DEFAULT 0,
      shoppingTasksCompleted INTEGER NOT NULL DEFAULT 0,
      learningTasksCompleted INTEGER NOT NULL DEFAULT 0,
      earlyBirdTasks INTEGER NOT NULL DEFAULT 0,
      lunchSprintTasks INTEGER NOT NULL DEFAULT 0,
      nightOwlTasks INTEGER NOT NULL DEFAULT 0,
      highPriorityTasksCompleted INTEGER NOT NULL DEFAULT 0,
      tasksCompletedOnTime INTEGER NOT NULL DEFAULT 0,
      overdueTasks INTEGER NOT NULL DEFAULT 0,
      updatedAt TEXT NOT NULL
    )
  ''';
}
