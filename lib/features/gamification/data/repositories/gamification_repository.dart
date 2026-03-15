import 'package:sqflite/sqflite.dart';
import '../models/user_progress_model.dart';
import '../models/xp_event_model.dart';
import '../models/user_stats_model.dart';
import '../models/achievement_definition_model.dart';
import '../models/reward_item_model.dart';
import '../models/achievement_progress_model.dart';
import '../models/user_inventory_model.dart';

/// Repository for all gamification database operations
class GamificationRepository {
  final Database _db;

  GamificationRepository(this._db);

  // ========== User Progress ==========
  
  /// Get current user progress (single row)
  Future<UserProgressModel> getUserProgress() async {
    final maps = await _db.query('user_progress', where: 'id = ?', whereArgs: [1]);
    
    if (maps.isEmpty) {
      final defaultProgress = UserProgressModel();
      await _db.insert('user_progress', defaultProgress.toMap());
      return defaultProgress;
    }
    
    return UserProgressModel.fromMap(maps.first);
  }

  /// Update user progress
  Future<void> updateUserProgress(UserProgressModel progress) async {
    await _db.update(
      'user_progress',
      progress.toMap(),
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  // ========== XP Events ==========
  
  /// Log a new XP event (append-only)
  Future<int> logXpEvent(XpEventModel event) async {
    return await _db.insert('xp_events', event.toMap());
  }

  /// Check if a task has already rewarded XP
  Future<bool> hasTaskRewardedXp(int taskId) async {
    final maps = await _db.query(
      'xp_events',
      where: 'taskId = ? AND source = ?',
      whereArgs: [taskId, 'task_completion'],
      limit: 1,
    );
    return maps.isNotEmpty;
  }

  /// Get XP events within date range
  Future<List<XpEventModel>> getXpEvents({DateTime? startDate, DateTime? endDate}) async {
    String whereClause = '';
    List<dynamic> whereArgs = [];
    
    if (startDate != null && endDate != null) {
      whereClause = 'createdAt BETWEEN ? AND ?';
      whereArgs = [startDate.toIso8601String(), endDate.toIso8601String()];
    } else if (startDate != null) {
      whereClause = 'createdAt >= ?';
      whereArgs = [startDate.toIso8601String()];
    }
    
    final maps = await _db.query(
      'xp_events',
      where: whereClause.isNotEmpty ? whereClause : null,
      whereArgs: whereArgs.isNotEmpty ? whereArgs : null,
      orderBy: 'createdAt DESC',
    );
    
    return maps.map((map) => XpEventModel.fromMap(map)).toList();
  }

  /// Get today's XP events
  Future<List<XpEventModel>> getTodaysXpEvents() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    
    return getXpEvents(startDate: startOfDay, endDate: endOfDay);
  }

  /// Get XP events since a specific date (helper for analytics)
  Future<List<XpEventModel>> getXpEventsSince(DateTime startDate) async {
    return getXpEvents(startDate: startDate);
  }

  // ========== User Stats ==========
  
  /// Get current user stats
  Future<UserStatsModel> getUserStats() async {
    final maps = await _db.query('user_stats', where: 'id = ?', whereArgs: [1]);
    
    if (maps.isEmpty) {
      final defaultStats = UserStatsModel();
      await _db.insert('user_stats', defaultStats.toMap());
      return defaultStats;
    }
    
    return UserStatsModel.fromMap(maps.first);
  }

  /// Update user stats
  Future<void> updateUserStats(UserStatsModel stats) async {
    await _db.update(
      'user_stats',
      stats.toMap(),
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  // ========== Achievement Definitions ==========
  
  /// Get all achievement definitions
  Future<List<AchievementDefinitionModel>> getAchievementDefinitions() async {
    final maps = await _db.query('achievement_definitions');
    return maps.map((map) => AchievementDefinitionModel.fromMap(map)).toList();
  }

  /// Get achievement definition by ID
  Future<AchievementDefinitionModel?> getAchievementDefinition(String id) async {
    final maps = await _db.query(
      'achievement_definitions',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isEmpty) return null;
    return AchievementDefinitionModel.fromMap(maps.first);
  }

  /// Seed achievement definitions
  Future<void> seedAchievementDefinitions(List<AchievementDefinitionModel> achievements) async {
    final batch = _db.batch();
    for (final achievement in achievements) {
      batch.insert('achievement_definitions', achievement.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  // ========== Achievement Progress ==========
  
  /// Get all achievement progress
  Future<List<AchievementProgressModel>> getAllAchievementProgress() async {
    final maps = await _db.query('achievement_progress');
    return maps.map((map) => AchievementProgressModel.fromMap(map)).toList();
  }

  /// Get achievement progress
  Future<AchievementProgressModel?> getAchievementProgress(String achievementId) async {
    final maps = await _db.query(
      'achievement_progress',
      where: 'achievementId = ?',
      whereArgs: [achievementId],
    );
    
    if (maps.isEmpty) return null;
    return AchievementProgressModel.fromMap(maps.first);
  }

  /// Update achievement progress
  Future<void> updateAchievementProgress(AchievementProgressModel progress) async {
    final existing = await getAchievementProgress(progress.achievementId);
    
    if (existing == null) {
      await _db.insert('achievement_progress', progress.toMap());
    } else {
      final map = progress.toMap();
      map.remove('id'); // Don't update the ID
      await _db.update(
        'achievement_progress',
        map,
        where: 'achievementId = ?',
        whereArgs: [progress.achievementId],
      );
    }
  }

  /// Get unclaimed achievements
  Future<List<AchievementProgressModel>> getUnclaimedAchievements() async {
    final maps = await _db.query(
      'achievement_progress',
      where: 'isUnlocked = 1 AND isClaimed = 0',
    );
    return maps.map((map) => AchievementProgressModel.fromMap(map)).toList();
  }

  // ========== Reward Items ==========
  
  /// Get all reward items
  Future<List<RewardItemModel>> getAllRewardItems() async {
    final maps = await _db.query('reward_items');
    return maps.map((map) => RewardItemModel.fromMap(map)).toList();
  }

  /// Get reward item by ID
  Future<RewardItemModel?> getRewardItem(String id) async {
    final maps = await _db.query(
      'reward_items',
      where: 'id = ?',
      whereArgs: [id],
    );
    
    if (maps.isEmpty) return null;
    return RewardItemModel.fromMap(maps.first);
  }

  /// Seed reward items
  Future<void> seedRewardItems(List<RewardItemModel> items) async {
    final batch = _db.batch();
    for (final item in items) {
      batch.insert('reward_items', item.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }

  // ========== User Inventory ==========
  
  /// Get user inventory
  Future<List<UserInventoryModel>> getUserInventory() async {
    final maps = await _db.query('user_inventory');
    return maps.map((map) => UserInventoryModel.fromMap(map)).toList();
  }

  /// Get equipped items
  Future<List<UserInventoryModel>> getEquippedItems() async {
    final maps = await _db.query(
      'user_inventory',
      where: 'isEquipped = 1',
    );
    return maps.map((map) => UserInventoryModel.fromMap(map)).toList();
  }

  /// Get inventory item
  Future<UserInventoryModel?> getInventoryItem(String itemId) async {
    final maps = await _db.query(
      'user_inventory',
      where: 'itemId = ?',
      whereArgs: [itemId],
    );
    
    if (maps.isEmpty) return null;
    return UserInventoryModel.fromMap(maps.first);
  }

  /// Add to inventory
  Future<void> addToInventory(String itemId, {int quantity = 1}) async {
    final existing = await getInventoryItem(itemId);
    
    if (existing == null) {
      await _db.insert('user_inventory', UserInventoryModel(
        itemId: itemId,
        quantity: quantity,
      ).toMap());
    } else {
      await _db.update(
        'user_inventory',
        {'quantity': existing.quantity + quantity},
        where: 'itemId = ?',
        whereArgs: [itemId],
      );
    }
  }

  /// Use consumable
  Future<bool> useConsumable(String itemId) async {
    final item = await getInventoryItem(itemId);
    
    if (item == null || item.quantity <= 0) return false;
    
    if (item.quantity == 1) {
      await _db.delete(
        'user_inventory',
        where: 'itemId = ?',
        whereArgs: [itemId],
      );
    } else {
      await _db.update(
        'user_inventory',
        {'quantity': item.quantity - 1},
        where: 'itemId = ?',
        whereArgs: [itemId],
      );
    }
    
    return true;
  }

  /// Equip item
  Future<void> equipItem(String itemId, RewardItemType type) async {
    await _db.update(
      'user_inventory',
      {'isEquipped': 0, 'equippedAt': null},
      where: 'isEquipped = 1',
    );
    
    await _db.update(
      'user_inventory',
      {'isEquipped': 1, 'equippedAt': DateTime.now().toIso8601String()},
      where: 'itemId = ?',
      whereArgs: [itemId],
    );
  }

  // ========== Database Initialization ==========
  
  /// Create all tables
  static Future<void> createTables(Database db) async {
    await db.execute(UserProgressModel.createTableSql);
    await db.execute(XpEventModel.createTableSql);
    await db.execute(XpEventModel.createIndexSql);
    await db.execute(UserStatsModel.createTableSql);
    await db.execute(AchievementDefinitionModel.createTableSql);
    await db.execute(RewardItemModel.createTableSql);
    await db.execute(AchievementProgressModel.createTableSql);
    await db.execute(AchievementProgressModel.createIndexSql);
    await db.execute(UserInventoryModel.createTableSql);
    await db.execute(UserInventoryModel.createIndexSql);
  }
}
