import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/tasks/data/repositories/task_repository.dart';
import '../../features/tags/data/repositories/tag_repository.dart';
import '../../features/settings/data/repositories/settings_repository.dart';
import '../../features/analytics/data/repositories/analytics_repository.dart';
import '../../features/gamification/data/repositories/gamification_repository.dart';
import 'local_storage_service.dart';

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final db = ref.watch(localStorageServiceProvider).value;
  if (db == null) throw Exception('Database not initialized');
  return TaskRepository(db);
});

final tagRepositoryProvider = Provider<TagRepository>((ref) {
  final db = ref.watch(localStorageServiceProvider).value;
  if (db == null) throw Exception('Database not initialized');
  return TagRepository(db);
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final db = ref.watch(localStorageServiceProvider).value;
  if (db == null) throw Exception('Database not initialized');
  return SettingsRepository(db);
});

final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  final db = ref.watch(localStorageServiceProvider).value;
  if (db == null) throw Exception('Database not initialized');
  return AnalyticsRepository(db);
});

final gamificationRepositoryProvider = Provider<GamificationRepository>((ref) {
  final db = ref.watch(localStorageServiceProvider).value;
  if (db == null) throw Exception('Database not initialized');
  return GamificationRepository(db);
});
