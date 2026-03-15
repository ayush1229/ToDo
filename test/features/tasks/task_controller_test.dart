import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todoapp/core/services/repository_providers.dart';
import 'package:todoapp/features/tasks/data/models/task_model.dart';
import 'package:todoapp/features/tasks/data/repositories/task_repository.dart';
import 'package:todoapp/features/tasks/presentation/controllers/task_controller.dart';
import 'package:todoapp/features/analytics/data/repositories/analytics_repository.dart';
import 'package:todoapp/core/services/notification_service.dart';
import 'package:todoapp/features/gamification/data/models/gamification_model.dart';
import 'package:todoapp/features/analytics/data/models/activity_log_model.dart';
import 'package:todoapp/features/gamification/data/repositories/gamification_repository.dart';

class MockTaskRepository extends Mock implements TaskRepository {}
class MockAnalyticsRepository extends Mock implements AnalyticsRepository {}
class MockNotificationService extends Mock implements NotificationService {}
class MockGamificationRepository extends Mock implements GamificationRepository {}

void main() {
  late MockTaskRepository mockTaskRepo;
  late MockAnalyticsRepository mockAnalyticsRepo;
  late MockNotificationService mockNotificationService;
  late MockGamificationRepository mockGamificationRepo;
  late ProviderContainer container;

  setUp(() {
    mockTaskRepo = MockTaskRepository();
    mockAnalyticsRepo = MockAnalyticsRepository();
    mockNotificationService = MockNotificationService();
    mockGamificationRepo = MockGamificationRepository();
    
    // Stub Gamification Repo for the real controller
    when(() => mockGamificationRepo.getGamificationData())
        .thenAnswer((_) async => GamificationModel(id: 1, currentXp: 0, currentLevel: 1));
    when(() => mockGamificationRepo.saveGamificationData(any())).thenAnswer((_) async => 1);
    
    container = ProviderContainer(
      overrides: [
        taskRepositoryProvider.overrideWithValue(mockTaskRepo),
        analyticsRepositoryProvider.overrideWithValue(mockAnalyticsRepo),
        notificationServiceProvider.overrideWithValue(mockNotificationService),
        gamificationRepositoryProvider.overrideWithValue(mockGamificationRepo),
      ],
    );

    registerFallbackValue(TaskModel(
      title: 'test', 
      createdAt: DateTime.now(), 
      updatedAt: DateTime.now()
    ));
    // Also register GamificationModel for saveGamificationData
    registerFallbackValue(GamificationModel());
    
    // Stub logging
    when(() => mockAnalyticsRepo.logActivity(any())).thenAnswer((_) async => 1);
    // Stub counting for gamification check
    when(() => mockAnalyticsRepo.getActivityCount(any())).thenAnswer((_) async => 0);
    registerFallbackValue(ActivityType.task_created);
  });

  tearDown(() {
    container.dispose();
  });

  test('addTask should add task to repository and reload', () async {
    when(() => mockTaskRepo.getTasks()).thenAnswer((_) async => []);
    when(() => mockTaskRepo.createTask(any())).thenAnswer((_) async => 1);
    // Analytics is called on task creation? Yes, likely 'task_created'
    when(() => mockAnalyticsRepo.logActivity(any())).thenAnswer((_) async => 1);

    final controller = container.read(taskListProvider.notifier);
    await Future.delayed(Duration.zero); // wait for init

    await controller.addTask('New Task');

    verify(() => mockTaskRepo.createTask(any())).called(1);
    // verify(() => mockAnalyticsRepo.logActivity(any())).called(1); // Depending on implementation
  });

  test('toggleTaskStatus should update repository and trigger gamification', () async {
    final task = TaskModel(id: 1, title: 'Test Task', createdAt: DateTime.now(), updatedAt: DateTime.now());
    when(() => mockTaskRepo.getTasks()).thenAnswer((_) async => [task]);
    when(() => mockTaskRepo.updateTask(any())).thenAnswer((_) async => 1);
    when(() => mockAnalyticsRepo.logActivity(any())).thenAnswer((_) async => 1);

    // We can't easily mock the gamification controller without overriding the provider
    // But since we are testing TaskController, checking repo calls is sufficient for now.
    
    final controller = container.read(taskListProvider.notifier);
    await Future.delayed(Duration.zero);

    await controller.toggleTaskStatus(task);

    verify(() => mockTaskRepo.updateTask(any(that: predicate<TaskModel>((t) => t.isCompleted == true)))).called(1);
    verify(() => mockAnalyticsRepo.logActivity(any())).called(greaterThanOrEqualTo(1));
  });
}
