import 'package:sqflite/sqflite.dart';

/// Single-row state for overall user progress
/// Tracks XP, level, coins, and streak data
class UserProgressModel {
  final int? id; // Should always be 1 (single row)
  final int totalXp;
  final int currentLevel;
  final int coins;
  final int currentStreak;
  final int longestStreak;
  final DateTime? lastTaskCompletionDate; // For streak tracking
  final DateTime updatedAt;

  UserProgressModel({
    this.id = 1,
    this.totalXp = 0,
    this.currentLevel = 0,
    this.coins = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.lastTaskCompletionDate,
    DateTime? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now();

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'totalXp': totalXp,
      'currentLevel': currentLevel,
      'coins': coins,
      'currentStreak': currentStreak,
      'longestStreak': longestStreak,
      'lastTaskCompletionDate': lastTaskCompletionDate?.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  // Create from database map
  factory UserProgressModel.fromMap(Map<String, dynamic> map) {
    return UserProgressModel(
      id: map['id'] as int?,
      totalXp: (map['totalXp'] as int?) ?? 0,
      currentLevel: (map['currentLevel'] as int?) ?? 0,
      coins: (map['coins'] as int?) ?? 0,
      currentStreak: (map['currentStreak'] as int?) ?? 0,
      longestStreak: (map['longestStreak'] as int?) ?? 0,
      lastTaskCompletionDate: map['lastTaskCompletionDate'] != null
          ? DateTime.tryParse(map['lastTaskCompletionDate'] as String)
          : null,
      updatedAt: DateTime.tryParse(map['updatedAt'] as String) ?? DateTime.now(),
    );
  }

  // CopyWith for immutable updates
  UserProgressModel copyWith({
    int? id,
    int? totalXp,
    int? currentLevel,
    int? coins,
    int? currentStreak,
    int? longestStreak,
    DateTime? lastTaskCompletionDate,
    DateTime? updatedAt,
  }) {
    return UserProgressModel(
      id: id ?? this.id,
      totalXp: totalXp ?? this.totalXp,
      currentLevel: currentLevel ?? this.currentLevel,
      coins: coins ?? this.coins,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      lastTaskCompletionDate: lastTaskCompletionDate ?? this.lastTaskCompletionDate,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // SQL table creation
  static String get createTableSql => '''
    CREATE TABLE user_progress (
      id INTEGER PRIMARY KEY,
      totalXp INTEGER NOT NULL DEFAULT 0,
      currentLevel INTEGER NOT NULL DEFAULT 0,
      coins INTEGER NOT NULL DEFAULT 0,
      currentStreak INTEGER NOT NULL DEFAULT 0,
      longestStreak INTEGER NOT NULL DEFAULT 0,
      lastTaskCompletionDate TEXT,
      updatedAt TEXT NOT NULL
    )
  ''';
}
