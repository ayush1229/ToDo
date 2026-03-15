import '../../../tasks/data/models/task_model.dart';
import '../../data/models/user_progress_model.dart';
import '../../data/models/user_inventory_model.dart';
import '../../data/repositories/gamification_repository.dart';

/// Calculates XP rewards for task completion with complex formula
/// Formula: (baseXP + bonuses - penalties) × multipliers
class XpCalculator {
  final GamificationRepository _repository;

  XpCalculator(this._repository);

  /// Calculate XP for a completed task
  Future<XpCalculationResult> calculateTaskXp(
    TaskModel task, {
    bool wasOverdue = false,
    bool hadFocusSession = false,
    int? focusMinutes,
  }) async {
    // Get current progress for streak multiplier
    final progress = await _repository.getUserProgress();
    
    // Get today's task count for daily decay
    final todaysEvents = await _repository.getTodaysXpEvents();
    final todaysTaskCount = todaysEvents.where((e) => e.source == 'task_completion').length;
    
    // Check for active XP boosters
    final inventory = await _repository.getUserInventory();
    final hasXpBooster = inventory.any((item) => 
      item.itemId.startsWith('booster_xp_') && item.quantity > 0
    );
    
    // 1. Base XP by priority
    int baseXp = _getBaseXpForPriority(task.priority);
    
    // 2. Difficulty bonus (based on estimated complexity)
    int difficultyBonus = 0;
    // Simple heuristic: tasks with descriptions are more complex
    if (task.description != null && task.description!.length > 50) {
      difficultyBonus = 5;
    }
    
    // 3. Focus bonus
    int focusBonus = 0;
    if (hadFocusSession && focusMinutes != null) {
      focusBonus = (focusMinutes / 25 * 5).round(); // 5 XP per Pomodoro (25 min)
    }
    
    // 4. Overdue penalty
    int overduePenalty = 0;
    if (wasOverdue && task.dueDateTime != null) {
      final daysOverdue = DateTime.now().difference(task.dueDateTime!).inDays;
      overduePenalty = (baseXp * 0.1 * daysOverdue).round(); // 10% per day
      overduePenalty = overduePenalty.clamp(0, (baseXp * 0.5).round()); // Max 50% penalty
    }
    
    // Calculate subtotal before multipliers
    int subtotal = baseXp + difficultyBonus + focusBonus - overduePenalty;
    subtotal = subtotal.clamp(1, double.infinity).toInt(); // Never go below 1 XP
    
    // 5. Daily decay multiplier (after 10 tasks)
    double dailyDecayMultiplier = 1.0;
    if (todaysTaskCount >= 10) {
      dailyDecayMultiplier = 0.8; // 20% reduction
    }
    
    // 6. XP booster multiplier
    double xpBoosterMultiplier = 1.0;
    if (hasXpBooster) {
      // Extract multiplier from item metadata (e.g., "2.0" for 2x booster)
      final boosterItem = inventory.firstWhere(
        (item) => item.itemId.startsWith('booster_xp_'),
        orElse: () => UserInventoryModel(itemId: 'none'),
      );
      if (boosterItem.itemId != 'none') {
        xpBoosterMultiplier = 2.0; // Default 2x, can be extracted from metadata
      }
    }
    
    // 7. Streak multiplier
    double streakMultiplier = _getStreakMultiplier(progress.currentStreak);
    
    // Final calculation
    double finalXp = subtotal * dailyDecayMultiplier * xpBoosterMultiplier * streakMultiplier;
    
    return XpCalculationResult(
      baseXp: baseXp,
      difficultyBonus: difficultyBonus,
      focusBonus: focusBonus,
      overduePenalty: overduePenalty,
      subtotal: subtotal,
      dailyDecayMultiplier: dailyDecayMultiplier,
      xpBoosterMultiplier: xpBoosterMultiplier,
      streakMultiplier: streakMultiplier,
      finalXp: finalXp.round(),
      breakdown: _buildBreakdown(
        baseXp,
        difficultyBonus,
        focusBonus,
        overduePenalty,
        subtotal,
        dailyDecayMultiplier,
        xpBoosterMultiplier,
        streakMultiplier,
        finalXp.round(),
      ),
    );
  }

  /// Get base XP for task priority
  int _getBaseXpForPriority(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return 10;
      case TaskPriority.medium:
        return 15;
      case TaskPriority.high:
        return 25;
      case TaskPriority.critical:
        return 40;
    }
  }

  /// Get streak multiplier
  double _getStreakMultiplier(int streakDays) {
    if (streakDays >= 30) return 1.5; // 50% bonus
    if (streakDays >= 14) return 1.2; // 20% bonus
    if (streakDays >= 7) return 1.1;  // 10% bonus
    return 1.0; // No bonus
  }

  /// Build human-readable breakdown
  String _buildBreakdown(
    int baseXp,
    int difficultyBonus,
    int focusBonus,
    int overduePenalty,
    int subtotal,
    double dailyDecay,
    double xpBooster,
    double streakMultiplier,
    int finalXp,
  ) {
    final parts = <String>[];
    parts.add('Base: $baseXp XP');
    if (difficultyBonus > 0) parts.add('Difficulty: +$difficultyBonus');
    if (focusBonus > 0) parts.add('Focus: +$focusBonus');
    if (overduePenalty > 0) parts.add('Overdue: -$overduePenalty');
    parts.add('Subtotal: $subtotal XP');
    if (dailyDecay != 1.0) parts.add('Daily decay: ${dailyDecay}x');
    if (xpBooster != 1.0) parts.add('XP Booster: ${xpBooster}x');
    if (streakMultiplier != 1.0) parts.add('Streak: ${streakMultiplier}x');
    parts.add('Final: $finalXp XP');
    
    return parts.join(' | ');
  }
}

/// Result of XP calculation with detailed breakdown
class XpCalculationResult {
  final int baseXp;
  final int difficultyBonus;
  final int focusBonus;
  final int overduePenalty;
  final int subtotal;
  final double dailyDecayMultiplier;
  final double xpBoosterMultiplier;
  final double streakMultiplier;
  final int finalXp;
  final String breakdown;

  XpCalculationResult({
    required this.baseXp,
    required this.difficultyBonus,
    required this.focusBonus,
    required this.overduePenalty,
    required this.subtotal,
    required this.dailyDecayMultiplier,
    required this.xpBoosterMultiplier,
    required this.streakMultiplier,
    required this.finalXp,
    required this.breakdown,
  });
}
