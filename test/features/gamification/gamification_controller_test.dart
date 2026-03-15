import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todoapp/core/services/repository_providers.dart';
import 'package:todoapp/features/gamification/data/models/gamification_model.dart';
import 'package:todoapp/features/gamification/data/repositories/gamification_repository.dart';
import 'package:todoapp/features/gamification/presentation/controllers/gamification_controller.dart';
import 'package:todoapp/features/analytics/data/repositories/analytics_repository.dart';
import 'package:todoapp/features/analytics/data/models/activity_log_model.dart';

class MockGamificationRepository extends Mock implements GamificationRepository {}
class MockAnalyticsRepository extends Mock implements AnalyticsRepository {}

void main() {
  late MockGamificationRepository mockGamificationRepo;
  late MockAnalyticsRepository mockAnalyticsRepo;
  late ProviderContainer container;

  setUpAll(() {
    registerFallbackValue(GamificationModel());
  });

  setUp(() {
    mockGamificationRepo = MockGamificationRepository();
    mockAnalyticsRepo = MockAnalyticsRepository();
    
    container = ProviderContainer(
      overrides: [
        gamificationRepositoryProvider.overrideWithValue(mockGamificationRepo),
        analyticsRepositoryProvider.overrideWithValue(mockAnalyticsRepo),
      ],
    );


  tearDown(() {
    container.dispose();
  });

  test('Initial state should be loading then data', () async {
    final initialData = GamificationModel(id: 1, currentXp: 0, currentLevel: 1);
    when(() => mockGamificationRepo.getGamificationData()).thenAnswer((_) async => initialData);

    final controller = container.read(gamificationProvider.notifier);
    
    // Wait for async load
    await Future.delayed(Duration.zero);
    
    expect(container.read(gamificationProvider).value, isNotNull);
    expect(container.read(gamificationProvider).value!.currentXp, 0);
  });

  test('addXp should increase XP and save data', () async {
    final initialData = GamificationModel(id: 1, currentXp: 0, currentLevel: 1);
    when(() => mockGamificationRepo.getGamificationData()).thenAnswer((_) async => initialData);
    when(() => mockGamificationRepo.saveGamificationData(any())).thenAnswer((_) async => 1);

    final controller = container.read(gamificationProvider.notifier);
    await Future.delayed(Duration.zero); // Ensure loaded

    await controller.addXp(50);

    final state = container.read(gamificationProvider).value!;
    expect(state.currentXp, 50);
    verify(() => mockGamificationRepo.saveGamificationData(any())).called(1);
  });

  test('addXp should trigger level up', () async {
    final initialData = GamificationModel(id: 1, currentXp: 90, currentLevel: 1);
    when(() => mockGamificationRepo.getGamificationData()).thenAnswer((_) async => initialData);
    // Add stub for saveGamificationData since it will be called
    when(() => mockGamificationRepo.saveGamificationData(any())).thenAnswer((_) async => 1);

    final controller = container.read(gamificationProvider.notifier);
    await Future.delayed(Duration.zero);

    await controller.addXp(20); // Total 110 -> Level 2

    final state = container.read(gamificationProvider).value!;
    expect(state.currentLevel, 2);
  });

  test('checkAchievements should unlock first task achievement', () async {
    final initialData = GamificationModel(id: 1, currentXp: 0, currentLevel: 1, unlockedAchievements: []);
    when(() => mockGamificationRepo.getGamificationData()).thenAnswer((_) async => initialData);
    when(() => mockGamificationRepo.saveGamificationData(any())).thenAnswer((_) async => 1);
    
    // Mock analytics returning 1 task completed
    when(() => mockAnalyticsRepo.getActivityCount(any())).thenAnswer((_) async => 1);

    final controller = container.read(gamificationProvider.notifier);
    await Future.delayed(Duration.zero);

    await controller.checkAchievements(ActivityType.task_completed);

    final state = container.read(gamificationProvider).value!;
    expect(state.unlockedAchievements, contains('first_task'));
  });
}
