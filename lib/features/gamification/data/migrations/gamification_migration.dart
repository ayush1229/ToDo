/// Database migration for gamification schema
/// Add this to your DatabaseHelper's onCreate and onUpgrade methods

class GamificationMigration {
  static const int GAMIFICATION_VERSION = 2;

  /// Create all gamification tables
  static Future<void> createGamificationTables(dynamic db) async {
    // Import models to get create table SQL
    // This should be called in DatabaseHelper.onCreate
    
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

    await db.execute('''
      CREATE INDEX idx_xp_events_created_at ON xp_events(createdAt)
    ''');

    await db.execute('''
      CREATE TABLE user_stats (
        id INTEGER PRIMARY KEY,
        totalTasksCompleted INTEGER NOT NULL DEFAULT 0,
        totalFocusSessions INTEGER NOT NULL DEFAULT 0,
        highPriorityTasksCompleted INTEGER NOT NULL DEFAULT 0,
        tasksCompletedOnTime INTEGER NOT NULL DEFAULT 0,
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
        isHidden INTEGER NOT NULL DEFAULT 0
      )
    ''');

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

    // Add category column to tasks table
    await db.execute('''
      ALTER TABLE tasks ADD COLUMN category INTEGER DEFAULT 3
    ''');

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

    print('✅ Gamification tables created successfully');
  }

  /// Seed achievement definitions
  static Future<void> seedAchievements(dynamic db) async {
    // Import AchievementSeeds
    // This should be called after creating tables
    
    print('⚡ Seeding achievement definitions...');
    // Achievement seeds will be inserted from AchievementSeeds.getAll()
    // See achievement_seeds.dart
  }

  /// Seed reward items
  static Future<void> seedRewardItems(dynamic db) async {
    // Import RewardItemSeeds
    // This should be called after creating tables
    
    print('⚡ Seeding reward items...');
    // Reward items will be inserted from RewardItemSeeds.getAll()
    // See reward_item_seeds.dart
  }
}
