import '../../data/models/achievement_definition_model.dart';
import '../../data/models/achievement_progress_model.dart';
import '../../data/models/user_stats_model.dart';
import '../../data/repositories/gamification_repository.dart';
import '../../../../features/analytics/data/models/activity_log_model.dart';

/// Event-based achievement evaluation engine
class AchievementEngine {
  final GamificationRepository _repository;

  AchievementEngine(this._repository);

  /// Evaluate achievements after an event
  Future<List<AchievementUnlockResult>> evaluateAchievements(ActivityType eventType) async {
    // Get all achievement definitions
    final definitions = await _repository.getAchievementDefinitions();
    
    // Get user stats cache
    final stats = await _repository.getUserStats();
    
    // Filter to relevant achievements based on event type
    final relevantDefinitions = _filterRelevantAchievements(definitions, eventType);
    
    final unlocked = <AchievementUnlockResult>[];
    
    for (final definition in relevantDefinitions) {
      final result = await _evaluateAchievement(definition, stats, eventType);
      if (result != null) {
        unlocked.add(result);
      }
    }
    
    return unlocked;
  }

  /// Filter achievements relevant to the event type
  List<AchievementDefinitionModel> _filterRelevantAchievements(
    List<AchievementDefinitionModel> definitions,
    ActivityType eventType,
  ) {
    return definitions.where((def) {
      switch (eventType) {
        case ActivityType.task_created:
          return false; // No achievements for creation
        case ActivityType.task_completed:
          return def.category == AchievementCategory.milestone ||
                 def.category == AchievementCategory.quality ||
                 def.category == AchievementCategory.category ||
                 def.category == AchievementCategory.chronology ||
                 def.category == AchievementCategory.meta;
        case ActivityType.task_deleted:
          return def.category == AchievementCategory.meta; // "Minimalist"
        case ActivityType.focus_session_completed:
          return def.category == AchievementCategory.focus;
        default:
          return false;
      }
    }).toList();
  }

  /// Evaluate single achievement
  Future<AchievementUnlockResult?> _evaluateAchievement(
    AchievementDefinitionModel definition,
    UserStatsModel stats,
    ActivityType eventType,
  ) async {
    // Get current progress
    final progress = await _repository.getAchievementProgress(definition.id);
    
    // Skip if already unlocked
    if (progress != null && progress.isUnlocked) {
      return null;
    }
    
    // Evaluate based on trigger type
    final currentCount = _getCurrentCount(definition, stats);
    final threshold = definition.threshold ?? 0;
    
    if (currentCount >= threshold) {
      // Achievement unlocked!
      final newProgress = AchievementProgressModel(
        achievementId: definition.id,
        currentProgress: currentCount,
        isUnlocked: true,
        unlockedAt: DateTime.now(),
      );
      
      await _repository.updateAchievementProgress(newProgress);
      
      return AchievementUnlockResult(
        achievementId: definition.id,
        title: definition.title,
        description: definition.description,
        rarity: definition.rarity,
        xpReward: definition.xpReward,
        coinReward: definition.coinReward,
        rewardItemId: definition.rewardItemId,
      );
    } else {
      // Update progress
      final updatedProgress = (progress ?? AchievementProgressModel(
        achievementId: definition.id,
      )).copyWith(
        currentProgress: currentCount,
      );
      
      await _repository.updateAchievementProgress(updatedProgress);
      
      return null;
    }
  }

  /// Get current count for achievement
  int _getCurrentCount(AchievementDefinitionModel definition, UserStatsModel stats) {
    switch (definition.triggerType) {
      case 'task_count':
        return stats.totalTasksCompleted;
      case 'focus_count':
        return stats.totalFocusSessions;
      case 'high_priority_count':
        return stats.highPriorityTasksCompleted;
      case 'on_time_count':
        return stats.tasksCompletedOnTime;
      case 'early_bird_count':
        return stats.earlyBirdTasks;
      case 'lunch_sprint_count':
        return stats.lunchSprintTasks;
      case 'night_owl_count':
        return stats.nightOwlTasks;
      case 'work_count':
        return stats.workTasksCompleted;
      case 'fitness_count':
        return stats.fitnessTasksCompleted;
      case 'home_count':
        return stats.homeTasksCompleted;
      case 'personal_count':
        return stats.personalTasksCompleted;
      case 'shopping_count':
        return stats.shoppingTasksCompleted;
      case 'learning_count':
        return stats.learningTasksCompleted;
      default:
        return 0;
    }
  }

  /// Evaluate streak achievements separately
  Future<List<AchievementUnlockResult>> evaluateStreakAchievements(int currentStreak) async {
    final definitions = await _repository.getAchievementDefinitions();
    final streakDefinitions = definitions.where(
      (def) => def.category == AchievementCategory.streak
    ).toList();
    
    final unlocked = <AchievementUnlockResult>[];
    
    for (final definition in streakDefinitions) {
      final progress = await _repository.getAchievementProgress(definition.id);
      
      if (progress != null && progress.isUnlocked) continue;
      
      final threshold = definition.threshold ?? 0;
      if (currentStreak >= threshold) {
        final newProgress = AchievementProgressModel(
          achievementId: definition.id,
          currentProgress: currentStreak,
          isUnlocked: true,
          unlockedAt: DateTime.now(),
        );
        
        await _repository.updateAchievementProgress(newProgress);
        
        unlocked.add(AchievementUnlockResult(
          achievementId: definition.id,
          title: definition.title,
          description: definition.description,
          rarity: definition.rarity,
          xpReward: definition.xpReward,
          coinReward: definition.coinReward,
          rewardItemId: definition.rewardItemId,
        ));
      }
    }
    
    return unlocked;
  }
}

/// Result of achievement unlock
class AchievementUnlockResult {
  final String achievementId;
  final String title;
  final String description;
  final AchievementRarity rarity;
  final int xpReward;
  final int coinReward;
  final String? rewardItemId;

  AchievementUnlockResult({
    required this.achievementId,
    required this.title,
    required this.description,
    required this.rarity,
    required this.xpReward,
    required this.coinReward,
    this.rewardItemId,
  });
}
