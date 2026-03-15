import 'package:sqflite/sqflite.dart';
import 'dart:convert';

/// Achievement template definition
/// Defines triggers, rewards, and rarity
enum AchievementRarity {
  common,
  rare,
  epic,
  legendary,
}

enum AchievementCategory {
  milestone,
  streak,
  chronology,
  quality,
  focus,
  category,
  meta,
  special,
}

class AchievementDefinitionModel {
  final String id; // e.g., 'first_task', 'streak_7'
  final String title;
  final String description;
  final AchievementRarity rarity;
  final AchievementCategory category;
  final int xpReward;
  final int coinReward;
  final String? rewardItemId; // Optional item reward
  
  // Trigger conditions (stored as JSON)
  final String triggerType; // 'task_count', 'streak', 'time_of_day', 'category_count', 'custom'
  final int? threshold; // Required count for completion
  final String? customCondition; // JSON for complex conditions
  
  final bool isHidden; // Hide until unlocked
  final String? iconPath; // Icon identifier

  AchievementDefinitionModel({
    required this.id,
    required this.title,
    required this.description,
    required this.rarity,
    required this.category,
    required this.xpReward,
    this.coinReward = 0,
    this.rewardItemId,
    required this.triggerType,
    this.threshold,
    this.customCondition,
    this.isHidden = false,
    this.iconPath,
  });

  // Convert to database map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'rarity': rarity.index,
      'category': category.index,
      'xpReward': xpReward,
      'coinReward': coinReward,
      'rewardItemId': rewardItemId,
      'triggerType': triggerType,
      'threshold': threshold,
      'customCondition': customCondition,
      'isHidden': isHidden ? 1 : 0,
      'iconPath': iconPath,
    };
  }

  // Create from database map
  factory AchievementDefinitionModel.fromMap(Map<String, dynamic> map) {
    return AchievementDefinitionModel(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String,
      rarity: AchievementRarity.values[map['rarity'] as int],
      category: AchievementCategory.values[map['category'] as int],
      xpReward: map['xpReward'] as int,
      coinReward: map['coinReward'] as int? ?? 0,
      rewardItemId: map['rewardItemId'] as String?,
      triggerType: map['triggerType'] as String,
      threshold: map['threshold'] as int?,
      customCondition: map['customCondition'] as String?,
      isHidden: (map['isHidden'] as int) == 1,
      iconPath: map['iconPath'] as String?,
    );
  }

  // SQL table creation
  static String get createTableSql => '''
    CREATE TABLE achievement_definitions (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      description TEXT NOT NULL,
      rarity INTEGER NOT NULL,
      category INTEGER NOT NULL,
      xpReward INTEGER NOT NULL,
      coinReward INTEGER NOT NULL DEFAULT 0,
      rewardItemId TEXT,
      triggerType TEXT NOT NULL,
      threshold INTEGER,
      customCondition TEXT,
      isHidden INTEGER NOT NULL DEFAULT 0,
      iconPath TEXT
    )
  ''';
}
