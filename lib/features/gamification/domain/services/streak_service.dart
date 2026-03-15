import '../../data/models/user_progress_model.dart';
import '../../data/repositories/gamification_repository.dart';

/// Service for streak tracking with timezone awareness and streak freeze mechanics
class StreakService {
  final GamificationRepository _repository;

  StreakService(this._repository);

  /// Update streak after task completion
  Future<StreakUpdateResult> updateStreak() async {
    final progress = await _repository.getUserProgress();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // First completion ever
    if (progress.lastTaskCompletionDate == null) {
      final updated = progress.copyWith(
        currentStreak: 1,
        longestStreak: 1,
        lastTaskCompletionDate: today,
        updatedAt: now,
      );
      await _repository.updateUserProgress(updated);
      
      return StreakUpdateResult(
        newStreak: 1,
        wasIncremented: true,
        usedStreakFreeze: false,
        isNewRecord: true,
      );
    }
    
    final lastCompletion = progress.lastTaskCompletionDate!;
    final lastDate = DateTime(lastCompletion.year, lastCompletion.month, lastCompletion.day);
    final daysDifference = today.difference(lastDate).inDays;
    
    // Same day - no change
    if (daysDifference == 0) {
      return StreakUpdateResult(
        newStreak: progress.currentStreak,
        wasIncremented: false,
        usedStreakFreeze: false,
        isNewRecord: false,
      );
    }
    
    // Next day - increment streak
    if (daysDifference == 1) {
      final newStreak = progress.currentStreak + 1;
      final isNewRecord = newStreak > progress.longestStreak;
      
      final updated = progress.copyWith(
        currentStreak: newStreak,
        longestStreak: isNewRecord ? newStreak : progress.longestStreak,
        lastTaskCompletionDate: today,
        updatedAt: now,
      );
      await _repository.updateUserProgress(updated);
      
      return StreakUpdateResult(
        newStreak: newStreak,
        wasIncremented: true,
        usedStreakFreeze: false,
        isNewRecord: isNewRecord,
        milestoneReached: _checkMilestone(newStreak),
      );
    }
    
    // Missed day(s) - try to use streak freeze
    if (daysDifference >= 2) {
      final freezeUsed = await _tryUseStreakFreeze();
      
      if (freezeUsed) {
        // Streak preserved!
        final updated = progress.copyWith(
          lastTaskCompletionDate: today,
          updatedAt: now,
        );
        await _repository.updateUserProgress(updated);
        
        return StreakUpdateResult(
          newStreak: progress.currentStreak,
          wasIncremented: false,
          usedStreakFreeze: true,
          isNewRecord: false,
        );
      } else {
        // No freeze available - reset streak
        final wasPhoenix = progress.currentStreak >= 14; // Lost 14+ day streak
        
        final updated = progress.copyWith(
          currentStreak: 1,
          lastTaskCompletionDate: today,
          updatedAt: now,
        );
        await _repository.updateUserProgress(updated);
        
        return StreakUpdateResult(
          newStreak: 1,
          wasIncremented: false,
          usedStreakFreeze: false,
          streakBroken: true,
          wasPhoenixEligible: wasPhoenix,
          isNewRecord: false,
        );
      }
    }
    
    // Should never reach here
    return StreakUpdateResult(
      newStreak: progress.currentStreak,
      wasIncremented: false,
      usedStreakFreeze: false,
      isNewRecord: false,
    );
  }

  /// Try to consume a streak freeze from inventory
  Future<bool> _tryUseStreakFreeze() async {
    final freezeItem = await _repository.getInventoryItem('consumable_streak_freeze');
    
    if (freezeItem != null && freezeItem.quantity > 0) {
      await _repository.useConsumable('consumable_streak_freeze');
      return true;
    }
    
    return false;
  }

  /// Check if streak reached a milestone
  int? _checkMilestone(int streak) {
    const milestones = [3, 7, 14, 30, 60, 100];
    if (milestones.contains(streak)) {
      return streak;
    }
    return null;
  }

  /// Get streak status for UI display
  Future<StreakStatus> getStreakStatus() async {
    final progress = await _repository.getUserProgress();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    if (progress.lastTaskCompletionDate == null) {
      return StreakStatus(
        currentStreak: 0,
        longestStreak: progress.longestStreak,
        isActive: false,
        daysUntilReset: 0,
      );
    }
    
    final lastDate = DateTime(
      progress.lastTaskCompletionDate!.year,
      progress.lastTaskCompletionDate!.month,
      progress.lastTaskCompletionDate!.day,
    );
    final daysDifference = today.difference(lastDate).inDays;
    
    return StreakStatus(
      currentStreak: progress.currentStreak,
      longestStreak: progress.longestStreak,
      isActive: daysDifference <= 1,
      daysUntilReset: daysDifference >= 2 ? 0 : 1 - daysDifference,
      lastCompletionDate: progress.lastTaskCompletionDate,
    );
  }
}

/// Result of streak update
class StreakUpdateResult {
  final int newStreak;
  final bool wasIncremented;
  final bool usedStreakFreeze;
  final bool isNewRecord;
  final bool streakBroken;
  final bool wasPhoenixEligible; // For "Phoenix" achievement
  final int? milestoneReached;

  StreakUpdateResult({
    required this.newStreak,
    required this.wasIncremented,
    required this.usedStreakFreeze,
    required this.isNewRecord,
    this.streakBroken = false,
    this.wasPhoenixEligible = false,
    this.milestoneReached,
  });
}

/// Current streak status
class StreakStatus {
  final int currentStreak;
  final int longestStreak;
  final bool isActive;
  final int daysUntilReset;
  final DateTime? lastCompletionDate;

  StreakStatus({
    required this.currentStreak,
    required this.longestStreak,
    required this.isActive,
    required this.daysUntilReset,
    this.lastCompletionDate,
  });
}
