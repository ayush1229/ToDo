import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/repository_providers.dart';
import '../../data/models/activity_log_model.dart';
import '../../data/models/analytics_snapshot_model.dart';

final analyticsProvider = StateNotifierProvider<AnalyticsController, AsyncValue<AnalyticsSnapshotModel?>>((ref) {
  return AnalyticsController(ref);
});

// Provider to fetch recent activity logs
final recentActivitiesProvider = FutureProvider<List<ActivityLogModel>>((ref) async {
  final repository = ref.read(analyticsRepositoryProvider);
  return await repository.getActivities(limit: 20);
});

class AnalyticsController extends StateNotifier<AsyncValue<AnalyticsSnapshotModel?>> {
  final Ref _ref;

  AnalyticsController(this._ref) : super(const AsyncValue.loading()) {
    loadLatestSnapshot();
  }

  Future<void> loadLatestSnapshot() async {
    state = const AsyncValue.loading();
    try {
      final repository = _ref.read(analyticsRepositoryProvider);
      final snapshot = await repository.getLatestSnapshot();
      state = AsyncValue.data(snapshot);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> logActivity(ActivityType type, {int? taskId, String? taskTitle, String? taskDescription, int? value}) async {
    try {
      final repository = _ref.read(analyticsRepositoryProvider);
      final log = ActivityLogModel(
        type: type,
        timestamp: DateTime.now(),
        taskId: taskId,
        taskTitle: taskTitle,
        taskDescription: taskDescription,
        value: value,
      );
      await repository.logActivity(log);
      
      // Update snapshot logic could go here (e.g. increment daily counters)
      // For now we just log. Real app would aggregate daily.
    } catch (e) {
      print('Error logging activity: $e');
    }
  }
}
