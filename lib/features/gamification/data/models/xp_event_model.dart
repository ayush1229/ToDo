import 'package:sqflite/sqflite.dart';

/// Append-only log of all XP-earning events
/// Used for analytics and audit trail
class XpEventModel {
  final int? id;
  final int xpAmount;
  final String source; // 'task_completion', 'achievement_unlock', 'streak_bonus', 'daily_login'
  final int? taskId;
  final int? achievementId;
  final String? metadata; // JSON string for additional context
  final DateTime createdAt;

  XpEventModel({
    this.id,
    required this.xpAmount,
    required this.source,
    this.taskId,
    this.achievementId,
    this.metadata,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'xpAmount': xpAmount,
      'source': source,
      'taskId': taskId,
      'achievementId': achievementId,
      'metadata': metadata,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // Create from database map
  factory XpEventModel.fromMap(Map<String, dynamic> map) {
    return XpEventModel(
      id: map['id'] as int?,
      xpAmount: map['xpAmount'] as int,
      source: map['source'] as String,
      taskId: map['taskId'] as int?,
      achievementId: map['achievementId'] as int?,
      metadata: map['metadata'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  // SQL table creation
  static String get createTableSql => '''
    CREATE TABLE xp_events (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      xpAmount INTEGER NOT NULL,
      source TEXT NOT NULL,
      taskId INTEGER,
      achievementId INTEGER,
      metadata TEXT,
      createdAt TEXT NOT NULL
    )
  ''';

  // Index for fast queries by date
  static String get createIndexSql => '''
    CREATE INDEX idx_xp_events_created_at ON xp_events(createdAt)
  ''';
}
