import 'dart:math';

/// Service for level progression using square root curve
/// Formula: Level = floor(0.1 × sqrt(XP_total))
class LevelService {
  /// Calculate current level from total XP
  int calculateLevel(int totalXp) {
    if (totalXp <= 0) return 0;
    return (0.1 * sqrt(totalXp)).floor();
  }

  /// Calculate XP required for a specific level
  int calculateXpForLevel(int level) {
    if (level <= 0) return 0;
    return ((level / 0.1) * (level / 0.1)).round();
  }

  /// Calculate XP required to reach next level
  int calculateXpForNextLevel(int currentLevel) {
    return calculateXpForLevel(currentLevel + 1);
  }

  /// Calculate progress percentage toward next level
  double calculateProgressToNextLevel(int totalXp) {
    final currentLevel = calculateLevel(totalXp);
    final currentLevelXp = calculateXpForLevel(currentLevel);
    final nextLevelXp = calculateXpForLevel(currentLevel + 1);
    
    final xpInCurrentLevel = totalXp - currentLevelXp;
    final xpNeededForNextLevel = nextLevelXp - currentLevelXp;
    
    if (xpNeededForNextLevel <= 0) return 0.0;
    
    return (xpInCurrentLevel / xpNeededForNextLevel).clamp(0.0, 1.0);
  }

  /// Check if XP increase causes a level up
  LevelUpResult checkLevelUp(int oldXp, int newXp) {
    final oldLevel = calculateLevel(oldXp);
    final newLevel = calculateLevel(newXp);
    
    final didLevelUp = newLevel > oldLevel;
    final levelsGained = didLevelUp ? (newLevel - oldLevel) : 0;
    
    return LevelUpResult(
      didLevelUp: didLevelUp,
      oldLevel: oldLevel,
      newLevel: newLevel,
      levelsGained: levelsGained,
      coinReward: didLevelUp ? _calculateCoinReward(levelsGained) : 0,
    );
  }

  /// Calculate coin reward for level up
  int _calculateCoinReward(int levelsGained) {
    // Base 10 coins per level, with bonus for multiple levels
    return levelsGained * 10 + (levelsGained > 1 ? levelsGained * 5 : 0);
  }

  /// Get detailed level info
  LevelInfo getLevelInfo(int totalXp) {
    final currentLevel = calculateLevel(totalXp);
    final currentLevelXp = calculateXpForLevel(currentLevel);
    final nextLevelXp = calculateXpForLevel(currentLevel + 1);
    final xpToNextLevel = nextLevelXp - totalXp;
    final progress = calculateProgressToNextLevel(totalXp);
    
    return LevelInfo(
      currentLevel: currentLevel,
      totalXp: totalXp,
      currentLevelXp: currentLevelXp,
      nextLevelXp: nextLevelXp,
      xpToNextLevel: xpToNextLevel,
      progressPercent: progress,
    );
  }
}

/// Result of level-up check
class LevelUpResult {
  final bool didLevelUp;
  final int oldLevel;
  final int newLevel;
  final int levelsGained;
  final int coinReward;

  LevelUpResult({
    required this.didLevelUp,
    required this.oldLevel,
    required this.newLevel,
    required this.levelsGained,
    required this.coinReward,
  });
}

/// Detailed level information
class LevelInfo {
  final int currentLevel;
  final int totalXp;
  final int currentLevelXp;
  final int nextLevelXp;
  final int xpToNextLevel;
  final double progressPercent;

  LevelInfo({
    required this.currentLevel,
    required this.totalXp,
    required this.currentLevelXp,
    required this.nextLevelXp,
    required this.xpToNextLevel,
    required this.progressPercent,
  });
}
