import 'package:sqflite/sqflite.dart';

/// User's progress toward each achievement
class AchievementProgressModel {
  final int? id;
  final String achievementId; // References achievement_definitions.id
  final int currentProgress; // Current count toward threshold
  final bool isUnlocked;
  final bool isClaimed; // User has claimed the reward
  final DateTime? unlockedAt;
  final DateTime? claimedAt;
  final DateTime updatedAt;

  AchievementProgressModel({
    this.id,
    required this.achievementId,
    this.currentProgress = 0,
    this.isUnlocked = false,
    this.isClaimed = false,
    this.unlockedAt,
    this.claimedAt,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'achievementId': achievementId,
      'currentProgress': currentProgress,
      'isUnlocked': isUnlocked ? 1 : 0,
      'isClaimed': isClaimed ? 1 : 0,
      'unlockedAt': unlockedAt?.toIso8601String(),
      'claimedAt': claimedAt?.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from database map
  factory AchievementProgressModel.fromMap(Map<String, dynamic> map) {
    return AchievementProgressModel(
      id: map['id'] as int?,
      achievementId: map['achievementId'] as String,
      currentProgress: map['currentProgress'] as int,
      isUnlocked: (map['isUnlocked'] as int) == 1,
      isClaimed: (map['isClaimed'] as int) == 1,
      unlockedAt: map['unlockedAt'] != null
          ? DateTime.parse(map['unlockedAt'] as String)
          : null,
      claimedAt: map['claimedAt'] != null
          ? DateTime.parse(map['claimedAt'] as String)
          : null,
      updatedAt: DateTime.parse(map['updatedAt'] as String),
    );
  }

  // CopyWith for updates
  AchievementProgressModel copyWith({
    int? id,
    String? achievementId,
    int? currentProgress,
    bool? isUnlocked,
    bool? isClaimed,
    DateTime? unlockedAt,
    DateTime? claimedAt,
    DateTime? updatedAt,
  }) {
    return AchievementProgressModel(
      id: id ?? this.id,
      achievementId: achievementId ?? this.achievementId,
      currentProgress: currentProgress ?? this.currentProgress,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      isClaimed: isClaimed ?? this.isClaimed,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      claimedAt: claimedAt ?? this.claimedAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // SQL table creation
  static String get createTableSql => '''
    CREATE TABLE achievement_progress (
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      achievementId TEXT NOT NULL UNIQUE,
      currentProgress INTEGER NOT NULL DEFAULT 0,
      isUnlocked INTEGER NOT NULL DEFAULT 0,
      isClaimed INTEGER NOT NULL DEFAULT 0,
      unlockedAt TEXT,
      claimedAt TEXT,
      updatedAt TEXT NOT NULL,
      FOREIGN KEY (achievementId) REFERENCES achievement_definitions(id)
    )
  ''';

  // Index for fast queries
  static String get createIndexSql => '''
    CREATE INDEX idx_achievement_progress_unlocked ON achievement_progress(isUnlocked, isClaimed)
  ''';
}
