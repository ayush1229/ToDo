import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';

// Import seed data
import '../../features/gamification/data/seed/achievement_seeds.dart';
import '../../features/gamification/data/seed/reward_item_seeds.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  static Database? _database;

  factory DatabaseService() => _instance;

  DatabaseService._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'todoapp.db');

    return await openDatabase(
      path,
      version: 8, // Upgraded for activity log enhancements
      onCreate: _createDb,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE settings ADD COLUMN hasSeenOnboarding INTEGER NOT NULL DEFAULT 0');
    }
    
    if (oldVersion < 3) {
      // GAMIFICATION SCHEMA MIGRATION
      await _addGamificationSchema(db);
    }
    
    if (oldVersion < 4) {
      // TAG SEEDING MIGRATION
      await _seedTags(db);
    }

    if (oldVersion < 5) {
      // Missing column fix for user_stats (totalFocusMinutes)
      try {
        await db.execute('ALTER TABLE user_stats ADD COLUMN totalFocusMinutes INTEGER NOT NULL DEFAULT 0');
        print('✅ Added missing column totalFocusMinutes to user_stats');
      } catch (e) {
        print('⚠️ Column totalFocusMinutes might already exist: $e');
      }
    }

    if (oldVersion < 6) {
      // Missing column fix for user_stats (overdueTasks)
      try {
        await db.execute('ALTER TABLE user_stats ADD COLUMN overdueTasks INTEGER NOT NULL DEFAULT 0');
        print('✅ Added missing column overdueTasks to user_stats');
      } catch (e) {
        print('⚠️ Column overdueTasks might already exist: $e');
      }
    }

    if (oldVersion < 7) {
      // Add hasDueTime column for tasks
      try {
        await db.execute('ALTER TABLE tasks ADD COLUMN hasDueTime INTEGER NOT NULL DEFAULT 0');
        print('✅ Added hasDueTime column to tasks');
      } catch (e) {
        print('⚠️ Column hasDueTime might already exist: $e');
      }
    }

    if (oldVersion < 8) {
      // Add taskTitle and taskDescription to activity_logs
      try {
        await db.execute('ALTER TABLE activity_logs ADD COLUMN taskTitle TEXT');
        await db.execute('ALTER TABLE activity_logs ADD COLUMN taskDescription TEXT');
        print('✅ Added taskTitle and taskDescription columns to activity_logs');
      } catch (e) {
        print('⚠️ Columns might already exist: $e');
      }
    }
  }

  Future<void> _createDb(Database db, int version) async {
    // Tasks Table
    await db.execute('''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        priority INTEGER NOT NULL DEFAULT 1,
        dueDateTime TEXT,
        hasDueTime INTEGER NOT NULL DEFAULT 0,
        completedAt TEXT,
        snoozeUntil TEXT,
        createdAt TEXT NOT NULL,
        updatedAt TEXT NOT NULL,
        recurrenceRule TEXT,
        category INTEGER NOT NULL DEFAULT 3
      )
    ''');

    // Tags Table
    await db.execute('''
      CREATE TABLE tags(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL UNIQUE,
        colorValue INTEGER NOT NULL
      )
    ''');

    // Task-Tags Join Table
    await db.execute('''
      CREATE TABLE task_tags(
        taskId INTEGER NOT NULL,
        tagId INTEGER NOT NULL,
        PRIMARY KEY (taskId, tagId),
        FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE,
        FOREIGN KEY (tagId) REFERENCES tags (id) ON DELETE CASCADE
      )
    ''');

    // Reminders Table
    await db.execute('''
      CREATE TABLE reminders(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taskId INTEGER NOT NULL,
        scheduledAt TEXT NOT NULL,
        isTriggered INTEGER NOT NULL DEFAULT 0,
        isSnoozed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (taskId) REFERENCES tasks (id) ON DELETE CASCADE
      )
    ''');

    // Activity Logs Table
    await db.execute('''
      CREATE TABLE activity_logs(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        taskId INTEGER,
        taskTitle TEXT,
        taskDescription TEXT,
        value INTEGER
      )
    ''');

    // Analytics Snapshots Table
    await db.execute('''
      CREATE TABLE analytics_snapshots(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        tasksCompleted INTEGER NOT NULL DEFAULT 0,
        tasksCreated INTEGER NOT NULL DEFAULT 0,
        focusMinutes INTEGER NOT NULL DEFAULT 0,
        xpEarned INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Gamification Table (Single row expected usually, or per user)
    await db.execute('''
      CREATE TABLE gamification(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        currentXp INTEGER NOT NULL DEFAULT 0,
        currentLevel INTEGER NOT NULL DEFAULT 1,
        currentStreak INTEGER NOT NULL DEFAULT 0,
        lastTaskCompletionDate TEXT,
        unlockedAchievements TEXT, -- JSON List
        unlockedThemes TEXT -- JSON List
      )
    ''');

    // Settings Table (Single row expected)
    await db.execute('''
      CREATE TABLE settings(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        isDarkMode INTEGER NOT NULL DEFAULT 0,
        reduceMotion INTEGER NOT NULL DEFAULT 0,
        enableHaptics INTEGER NOT NULL DEFAULT 1,
        enableSounds INTEGER NOT NULL DEFAULT 1,
        enableConfetti INTEGER NOT NULL DEFAULT 1,
        defaultTheme TEXT NOT NULL DEFAULT 'system',
        hasSeenOnboarding INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Create gamification schema for new databases
    await _addGamificationSchema(db);
    
    // Seed tags
    await _seedTags(db);
  }

  Future<void> _addGamificationSchema(Database db) async {
    print('🎮 Adding gamification schema...');

    // Drop old simple gamification table if it exists
    await db.execute('DROP TABLE IF EXISTS gamification');

    // User Progress (single row, id=1)
    await db.execute('''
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
    ''');

    // XP Events Log
    await db.execute('''
      CREATE TABLE xp_events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        xpAmount INTEGER NOT NULL,
        source TEXT NOT NULL,
        taskId INTEGER,
        achievementId INTEGER,
        metadata TEXT,
        createdAt TEXT NOT NULL
      )
    ''');
    await db.execute('CREATE INDEX idx_xp_events_created_at ON xp_events(createdAt)');

    // User Stats Cache
    await db.execute('''
      CREATE TABLE user_stats (
        id INTEGER PRIMARY KEY,
        totalTasksCompleted INTEGER NOT NULL DEFAULT 0,
        totalFocusSessions INTEGER NOT NULL DEFAULT 0,
        totalFocusMinutes INTEGER NOT NULL DEFAULT 0,
        highPriorityTasksCompleted INTEGER NOT NULL DEFAULT 0,
        tasksCompletedOnTime INTEGER NOT NULL DEFAULT 0,
        overdueTasks INTEGER NOT NULL DEFAULT 0,
        earlyBirdTasks INTEGER NOT NULL DEFAULT 0,
        lunchSprintTasks INTEGER NOT NULL DEFAULT 0,
        nightOwlTasks INTEGER NOT NULL DEFAULT 0,
        workTasksCompleted INTEGER NOT NULL DEFAULT 0,
        fitnessTasksCompleted INTEGER NOT NULL DEFAULT 0,
        homeTasksCompleted INTEGER NOT NULL DEFAULT 0,
        personalTasksCompleted INTEGER NOT NULL DEFAULT 0,
        shoppingTasksCompleted INTEGER NOT NULL DEFAULT 0,
        learningTasksCompleted INTEGER NOT NULL DEFAULT 0,
        updatedAt TEXT NOT NULL
      )
    ''');

    // Achievement Definitions
    await db.execute('''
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
        isHidden INTEGER NOT NULL DEFAULT 0,
        customCondition TEXT,
        iconPath TEXT
      )
    ''');

    // Reward Items
    await db.execute('''
      CREATE TABLE reward_items (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT NOT NULL,
        type INTEGER NOT NULL,
        coinPrice INTEGER NOT NULL DEFAULT 0,
        isPurchasable INTEGER NOT NULL DEFAULT 1,
        isConsumable INTEGER NOT NULL DEFAULT 0,
        metadata TEXT,
        iconPath TEXT
      )
    ''');

    // Achievement Progress
    await db.execute('''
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
    ''');

    // User Inventory
    await db.execute('''
      CREATE TABLE user_inventory (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        itemId TEXT NOT NULL,
        quantity INTEGER NOT NULL DEFAULT 1,
        isEquipped INTEGER NOT NULL DEFAULT 0,
        equippedAt TEXT,
        acquiredAt TEXT NOT NULL,
        FOREIGN KEY (itemId) REFERENCES reward_items(id)
      )
    ''');

    // Add category column to existing tasks (for migration)
    try {
      await db.execute('ALTER TABLE tasks ADD COLUMN category INTEGER DEFAULT 3');
    } catch (e) {
      // Column might already exist
      print('Column category might already exist: $e');
    }

    // Initialize default user progress
    await db.insert('user_progress', {
      'id': 1,
      'totalXp': 0,
      'currentLevel': 0,
      'coins': 0,
      'currentStreak': 0,
      'longestStreak': 0,
      'updatedAt': DateTime.now().toIso8601String(),
    });

    // Initialize default user stats
    await db.insert('user_stats', {
      'id': 1,
      'totalTasksCompleted': 0,
      'totalFocusSessions': 0,
      'highPriorityTasksCompleted': 0,
      'tasksCompletedOnTime': 0,
      'earlyBirdTasks': 0,
      'lunchSprintTasks': 0,
      'nightOwlTasks': 0,
      'workTasksCompleted': 0,
      'fitnessTasksCompleted': 0,
      'homeTasksCompleted': 0,
      'personalTasksCompleted': 0,
      'shoppingTasksCompleted': 0,
      'learningTasksCompleted': 0,
      'updatedAt': DateTime.now().toIso8601String(),
    });

    // Import and seed achievements and rewards
    await _seedGameData(db);

    print('✅ Gamification schema added successfully!');
  }

  Future<void> _seedGameData(Database db) async {
    print('⚡ Seeding achievements and rewards...');
    
    try {
      // Seed Achievement Definitions
      final achievements = AchievementSeeds.getAll();
      int achievementCount = 0;
      
      for (final achievement in achievements) {
        await db.insert(
          'achievement_definitions',
          achievement.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        achievementCount++;
      }
      
      print('  ✓ Seeded $achievementCount achievements');
      
      // Seed Reward Items
      final rewards = RewardItemSeeds.getAll();
      int rewardCount = 0;
      
      for (final reward in rewards) {
        await db.insert(
          'reward_items',
          reward.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        rewardCount++;
      }
      
      print('  ✓ Seeded $rewardCount reward items');
      print('✅ Game data seeded successfully!');
    } catch (e) {
      print('❌ Error seeding game data: $e');
      rethrow;
    }
  }

  Future<void> _seedTags(Database db) async {
    print('🏷️ Seeding tags...');
    final tags = [
      {'name': 'Work', 'colorValue': 0xFF2196F3}, // Blue
      {'name': 'Personal', 'colorValue': 0xFF4CAF50}, // Green
      {'name': 'Urgent', 'colorValue': 0xFFF44336}, // Red
      {'name': 'Home', 'colorValue': 0xFFFF9800}, // Orange
      {'name': 'Health', 'colorValue': 0xFFE91E63}, // Pink
    ];

    try {
      final batch = db.batch();
      for (final tag in tags) {
        batch.insert(
          'tags',
          tag,
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      }
      await batch.commit(noResult: true);
      print('✅ Tags seeded successfully!');
    } catch (e) {
      print('❌ Error seeding tags: $e');
    }
  }

  // Helper to close db
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
    }
  }
}
