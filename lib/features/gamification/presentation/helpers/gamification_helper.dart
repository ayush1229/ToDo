import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/gamification_controller.dart';
import '../../../gamification/domain/services/gamification_orchestrator.dart';
import '../../../gamification/data/repositories/gamification_repository.dart';
import '../../../gamification/presentation/widgets/gamification_result_widget.dart';
import '../../../gamification/presentation/new_achievements_screen.dart'; // For achievementsProvider
import '../../../tasks/data/models/task_model.dart';
import '../../../../core/database/database_helper.dart';

/// Provider for gamification orchestrator
final gamificationOrchestratorProvider = FutureProvider<GamificationOrchestrator>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  final repo = GamificationRepository(db);
  return GamificationOrchestrator(repo);
});

/// Helper to show gamification result overlay
class GamificationHelper {
  static Future<void> showTaskCompletionFeedback(
    BuildContext context,
    WidgetRef ref,
    TaskModel task,
  ) async {
    // 1. Process Logic (Award XP, update state)
    // We pass the ref to allow state updates
    final result = await processTaskCompletion(ref, task);
    
    // 2. Show UI (if context is still valid and feedback exists)
    if (result.hasAnyFeedback && context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.5),
        builder: (context) => GamificationResultWidget(
          result: result,
          onComplete: () {
            Navigator.of(context).pop();
          },
        ),
      );
    }
  }

  /// Process the gamification logic (XP, State Updates) without requiring UI context
  static Future<GamificationResult> processTaskCompletion(
    WidgetRef ref,
    TaskModel task,
  ) async {
    final orchestrator = await ref.read(gamificationOrchestratorProvider.future);
    
    // Run the gamification pipeline
    final result = await orchestrator.handleTaskCompletion(task);
    
    if (!result.hasAnyFeedback) return result;

    // Optimistic Update
    final currentState = ref.read(gamificationProvider).value;
    debugPrint('🔍 Optimistic Update Check: CurrentState is ${currentState != null ? 'VALID' : 'NULL'}');
    
    if (currentState != null) {
      final newXp = currentState.currentXp + result.xpGained;
      
      final newLevel = result.newLevel ?? currentState.currentLevel;
      
      final int newStreak = result.streakIncreased ? (result.newStreak ?? currentState.currentStreak) : currentState.currentStreak;

      debugPrint('📝 Calculating new state: XP $newXp, Level $newLevel, Streak $newStreak');

      final newData = LegacyGamificationData(
        currentXp: newXp,
        currentLevel: newLevel,
        currentStreak: newStreak,
      );
      
      ref.read(gamificationProvider.notifier).updateState(newData);
    } else {
      debugPrint('⚠️ Current state is null, forcing invalidation fallback');
      ref.invalidate(gamificationProvider);
    }
    
    // Invalidate others normally
    ref.invalidate(userProgressProvider);
    ref.invalidate(achievementsProvider);
    debugPrint('🔄 Gamification providers invalidated/updated');

    return result;
  }

  static Future<void> showFocusCompletionFeedback(
    BuildContext context,
    WidgetRef ref,
    int durationMinutes,
  ) async {
    final orchestrator = await ref.read(gamificationOrchestratorProvider.future);
    
    // Run the gamification pipeline
    final result = await orchestrator.handleFocusCompletion(durationMinutes);
    
    if (!result.hasAnyFeedback) return;

    // Optimistic Update
    final currentState = ref.read(gamificationProvider).value;
    debugPrint('🔍 Optimistic Focus Check: CurrentState is ${currentState != null ? 'VALID' : 'NULL'}');

    if (currentState != null) {
      final newXp = currentState.currentXp + result.xpGained;
      final newLevel = result.newLevel ?? currentState.currentLevel;
      
      final int newStreak = result.streakIncreased ? (result.newStreak ?? currentState.currentStreak) : currentState.currentStreak;

      debugPrint('📝 Calculating new focus state: XP $newXp');

      final newData = LegacyGamificationData(
        currentXp: newXp,
        currentLevel: newLevel,
        currentStreak: newStreak,
      );
      
      ref.read(gamificationProvider.notifier).updateState(newData);
    } else {
      debugPrint('⚠️ Current state is null (Focus), forcing invalidation fallback');
      ref.invalidate(gamificationProvider);
    }

    // Invalidate others
    ref.invalidate(userProgressProvider);
    ref.invalidate(achievementsProvider);
    debugPrint('🔄 Gamification providers invalidated/updated (Focus)');
    
    // Show overlay with animations
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.black.withOpacity(0.5),
        builder: (context) => GamificationResultWidget(
          result: result,
          onComplete: () {
            Navigator.of(context).pop();
          },
        ),
      );
    }
  }
}
