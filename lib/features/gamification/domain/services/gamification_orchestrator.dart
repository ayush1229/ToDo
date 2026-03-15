import '../../data/repositories/gamification_repository.dart';
import '../../data/models/user_progress_model.dart';
import '../../data/models/user_stats_model.dart';
import '../../data/models/xp_event_model.dart';
import '../../data/models/achievement_definition_model.dart';
import '../../../tasks/data/models/task_model.dart';
import '../../../tasks/data/models/task_category.dart';
import '../../../analytics/data/models/activity_log_model.dart';
import './xp_calculator.dart';
import './level_service.dart';
import './streak_service.dart';
import './achievement_engine.dart';
import './reward_service.dart';
import '../../presentation/widgets/gamification_result_widget.dart';

/// Orchestrates the complete gamification pipeline
class GamificationOrchestrator {
  final GamificationRepository _repository;
  final XpCalculator _xpCalculator;
  final LevelService _levelService;
  final StreakService _streakService;
  final AchievementEngine _achievementEngine;
  final RewardService _rewardService;

  GamificationOrchestrator(this._repository)
      : _xpCalculator = XpCalculator(_repository),
        _levelService = LevelService(),
        _streakService = StreakService(_repository),
        _achievementEngine = AchievementEngine(_repository),
        _rewardService = RewardService(_repository);

  /// Handle task completion - orchestrates the entire gamification flow
  Future<GamificationResult> handleTaskCompletion(TaskModel task) async {
    // 0. Check if already rewarded (Prevent XP Farming)
    if (task.id != null) {
      final alreadyRewarded = await _repository.hasTaskRewardedXp(task.id!);
      if (alreadyRewarded) {
        // Return empty result directly
        return GamificationResult(
          xpGained: 0,
          xpBreakdown: 'Task already rewarded',
          achievementsUnlocked: [],
        );
      }
    }

    // 1. Calculate XP
    final xpData = await _xpCalculator.calculateTaskXp(task);
    
    // 2. Update user progress with XP
    final progress = await _repository.getUserProgress();
    final oldLevel = progress.currentLevel;
    
    final newProgress = progress.copyWith(
      totalXp: progress.totalXp + xpData.finalXp,
      updatedAt: DateTime.now(),
    );
    await _repository.updateUserProgress(newProgress);

    // 3. Log XP event
    final xpEvent = XpEventModel(
      xpAmount: xpData.finalXp,
      source: 'task_completion',
      taskId: task.id,
      metadata: xpData.breakdown,
      createdAt: DateTime.now(),
    );
    await _repository.logXpEvent(xpEvent);

    final levelUpResult = _levelService.checkLevelUp(oldLevel, newProgress.totalXp);
    final didLevelUp = levelUpResult.didLevelUp;
    int? newLevel;
    int coinsGained = 0;
    
    if (didLevelUp) {
      final levelInfo = _levelService.getLevelInfo(newProgress.totalXp);
      newLevel = levelInfo.currentLevel;
      coinsGained = 10 * newLevel; // Simple formula: 10 coins per level
      
      // Grant level-up coins
      final updatedProgress = await _repository.getUserProgress();
      await _repository.updateUserProgress(updatedProgress.copyWith(
        currentLevel: newLevel,
        coins: updatedProgress.coins + coinsGained,
      ));
    }

    // 5. Update streak
    // 5. Update streak
    final streakResult = await _streakService.updateStreak();
    if (streakResult.wasIncremented || streakResult.usedStreakFreeze) {
      final latestProgress = await _repository.getUserProgress();
      await _repository.updateUserProgress(latestProgress.copyWith(
        currentStreak: streakResult.newStreak,
        longestStreak: streakResult.newStreak > latestProgress.longestStreak 
            ? streakResult.newStreak 
            : latestProgress.longestStreak,
        lastTaskCompletionDate: DateTime.now(),
      ));
    }

    // 6. Update user stats cache
    await _updateStats(task);

    // 7. Evaluate achievements
    final achievements = await _achievementEngine.evaluateAchievements(ActivityType.task_completed);
    
    // Check streak achievements separately
    if (streakResult.wasIncremented) {
      final streakAchievements = await _achievementEngine.evaluateStreakAchievements(streakResult.newStreak);
      achievements.addAll(streakAchievements);
    }

    // 8. Grant achievement rewards
    for (final achievement in achievements) {
      await _rewardService.grantAchievementRewards(achievement);
    }

    // 9. Return result
    return GamificationResult(
      xpGained: xpData.finalXp,
      xpBreakdown: xpData.breakdown,
      didLevelUp: didLevelUp,
      oldLevel: oldLevel,
      newLevel: newLevel,
      coinsGained: coinsGained,
      achievementsUnlocked: achievements,
      streakIncreased: streakResult.wasIncremented,
      newStreak: streakResult.newStreak,
    );
  }

  /// Update user stats cache
  Future<void> _updateStats(TaskModel task) async {
    final stats = await _repository.getUserStats();
    
    // Increment total tasks
    var updatedStats = stats.copyWith(
      totalTasksCompleted: stats.totalTasksCompleted + 1,
    );

    // Increment category-specific count
    switch (task.category) {
      case TaskCategory.work:
        updatedStats = updatedStats.copyWith(
          workTasksCompleted: stats.workTasksCompleted + 1,
        );
        break;
      case TaskCategory.fitness:
        updatedStats = updatedStats.copyWith(
          fitnessTasksCompleted: stats.fitnessTasksCompleted + 1,
        );
        break;
      case TaskCategory.home:
        updatedStats = updatedStats.copyWith(
          homeTasksCompleted: stats.homeTasksCompleted + 1,
        );
        break;
      case TaskCategory.personal:
        updatedStats = updatedStats.copyWith(
          personalTasksCompleted: stats.personalTasksCompleted + 1,
        );
        break;
      case TaskCategory.shopping:
        updatedStats = updatedStats.copyWith(
          shoppingTasksCompleted: stats.shoppingTasksCompleted + 1,
        );
        break;
      case TaskCategory.learning:
        updatedStats = updatedStats.copyWith(
          learningTasksCompleted: stats.learningTasksCompleted + 1,
        );
        break;
    }

    // Check priority
    if (task.priority == TaskPriority.high || task.priority == TaskPriority.critical) {
      updatedStats = updatedStats.copyWith(
        highPriorityTasksCompleted: stats.highPriorityTasksCompleted + 1,
      );
    }

    // Check if on time (not overdue)
    if (task.dueDateTime != null && DateTime.now().isBefore(task.dueDateTime!)) {
      updatedStats = updatedStats.copyWith(
        tasksCompletedOnTime: stats.tasksCompletedOnTime + 1,
      );
    }

    // Check time of day
    final hour = DateTime.now().hour;
    if (hour < 9) {
      updatedStats = updatedStats.copyWith(
        earlyBirdTasks: stats.earlyBirdTasks + 1,
      );
    } else if (hour >= 12 && hour < 14) {
      updatedStats = updatedStats.copyWith(
        lunchSprintTasks: stats.lunchSprintTasks + 1,
      );
    } else if (hour >= 23) {
      updatedStats = updatedStats.copyWith(
        nightOwlTasks: stats.nightOwlTasks + 1,
      );
    }

    await _repository.updateUserStats(updatedStats);
  }

  /// Handle focus session completion
  Future<GamificationResult> handleFocusCompletion(int durationMinutes) async {
    // Calculate XP for focus session
    final baseXp = (durationMinutes * 2); // 2 XP per minute
    
    final progress = await _repository.getUserProgress();
    final oldLevel = progress.currentLevel;
    
    final newProgress = progress.copyWith(
      totalXp: progress.totalXp + baseXp,
      updatedAt: DateTime.now(),
    );
    await _repository.updateUserProgress(newProgress);

    // Log XP event
    final xpEvent = XpEventModel(
      xpAmount: baseXp,
      source: 'focus_session',
      metadata: 'Duration: $durationMinutes minutes',
      createdAt: DateTime.now(),
    );
    await _repository.logXpEvent(xpEvent);

    // Update stats
    final stats = await _repository.getUserStats();
    await _repository.updateUserStats(stats.copyWith(
      totalFocusSessions: stats.totalFocusSessions + 1,
    ));

    final levelUpResult = _levelService.checkLevelUp(oldLevel, newProgress.totalXp);
    final didLevelUp = levelUpResult.didLevelUp;
    int? newLevel;
    int coinsGained = 0;
    
    if (didLevelUp) {
      final levelInfo = _levelService.getLevelInfo(newProgress.totalXp);
      newLevel = levelInfo.currentLevel;
      coinsGained = 10 * newLevel; // Simple formula: 10 coins per level
      
      final updatedProgress = await _repository.getUserProgress();
      await _repository.updateUserProgress(updatedProgress.copyWith(
        currentLevel: newLevel,
        coins: updatedProgress.coins + coinsGained,
      ));
    }

    // Evaluate focus achievements
    final achievements = await _achievementEngine.evaluateAchievements(ActivityType.focus_session_completed);
    
    for (final achievement in achievements) {
      await _rewardService.grantAchievementRewards(achievement);
    }

    return GamificationResult(
      xpGained: baseXp,
      xpBreakdown: 'Focus session: $durationMinutes min',
      didLevelUp: didLevelUp,
      oldLevel: oldLevel,
      newLevel: newLevel,
      coinsGained: coinsGained,
      achievementsUnlocked: achievements,
    );
  }
}
