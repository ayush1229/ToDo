import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/gamification_repository.dart';
import '../../data/models/user_progress_model.dart';
import '../../../../core/database/database_helper.dart';

/// Provider for gamification repository
final gamificationRepositoryProviderNew = Provider<GamificationRepository>((ref) {
  final dbFuture = ref.watch(databaseProvider.future);
  // This is a workaround - in production, handle async properly
  throw UnimplementedError('Use FutureProvider or handle async initialization');
});

/// Provider for user progress data
final userProgressProvider = FutureProvider<UserProgressModel>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  final repo = GamificationRepository(db);
  return await repo.getUserProgress();
});

/// Legacy gamification provider for old simple model
/// This maintains backward compatibility with analytics screen
final gamificationProvider = StateNotifierProvider<GamificationNotifier, AsyncValue<LegacyGamificationData>>((ref) {
  return GamificationNotifier(ref);
});

class GamificationNotifier extends StateNotifier<AsyncValue<LegacyGamificationData>> {
  final Ref _ref;

  GamificationNotifier(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  Future<void> refresh() async {
    try {
      final db = await _ref.read(databaseProvider.future);
      final repo = GamificationRepository(db);
      final progress = await repo.getUserProgress();
      debugPrint('📊 gamificationProvider refetched: XP=${progress.totalXp}');
      
      if (mounted) {
        state = AsyncValue.data(LegacyGamificationData(
          currentXp: progress.totalXp,
          currentLevel: progress.currentLevel,
          currentStreak: progress.currentStreak,
        ));
      }
    } catch (e, st) {
      if (mounted) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  /// Optimistically update state
  void updateState(LegacyGamificationData newData) {
    state = AsyncValue.data(newData);
     debugPrint('🚀 Optimistic update: XP=${newData.currentXp}');
  }
}

/// Legacy data class for backward compatibility
class LegacyGamificationData {
  final int currentXp;
  final int currentLevel;
  final int currentStreak;

  LegacyGamificationData({
    required this.currentXp,
    required this.currentLevel,
    required this.currentStreak,
  });
}
