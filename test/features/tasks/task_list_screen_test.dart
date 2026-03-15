import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todoapp/features/tasks/presentation/tasks_screen.dart';
import 'package:todoapp/features/tasks/presentation/controllers/task_controller.dart';
import 'package:todoapp/features/tasks/data/models/task_model.dart';
import 'package:todoapp/features/tasks/data/repositories/task_repository.dart';
import 'package:todoapp/core/services/repository_providers.dart';
import 'package:todoapp/core/services/notification_service.dart';
import 'package:todoapp/features/analytics/data/repositories/analytics_repository.dart';
import 'package:todoapp/features/gamification/data/repositories/gamification_repository.dart';

class TestTaskListController extends TaskListController {
  TestTaskListController(super.ref, List<TaskModel> initial) {
    state = AsyncValue.data(initial);
  }
  @override
  Future<void> loadTasks() async {}
}

class MockTaskRepository extends Mock implements TaskRepository {}
class MockAnalyticsRepository extends Mock implements AnalyticsRepository {}
class MockNotificationService extends Mock implements NotificationService {}
class MockGamificationRepository extends Mock implements GamificationRepository {}


void main() {
  final mockTaskRepo = MockTaskRepository();
  final mockAnalyticsRepo = MockAnalyticsRepository();
  final mockNotificationService = MockNotificationService();
  final mockGamificationRepo = MockGamificationRepository();

  testWidgets('TaskListScreen renders tasks and add button', (WidgetTester tester) async {
    final initialTasks = [
      TaskModel(id: 1, title: 'Test Task 1', isCompleted: false),
      TaskModel(id: 2, title: 'Test Task 2', isCompleted: true),
    ];

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(mockTaskRepo),
          analyticsRepositoryProvider.overrideWithValue(mockAnalyticsRepo),
          notificationServiceProvider.overrideWithValue(mockNotificationService),
          gamificationRepositoryProvider.overrideWithValue(mockGamificationRepo),
          
          taskListProvider.overrideWith((ref) => TestTaskListController(ref, initialTasks)),
        ],
        child: const MaterialApp(
          home: TaskListScreen(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('My Tasks'), findsOneWidget);
    expect(find.text('Test Task 1'), findsOneWidget);
    expect(find.text('Test Task 2'), findsOneWidget);
    
    // Floating Action Button
    expect(find.byIcon(Icons.add), findsOneWidget);
  });
  
  testWidgets('Tapping FAB opens Add Task dialog', (WidgetTester tester) async {
      await tester.pumpWidget(
      ProviderScope(
        overrides: [
          taskRepositoryProvider.overrideWithValue(mockTaskRepo),
          analyticsRepositoryProvider.overrideWithValue(mockAnalyticsRepo),
          notificationServiceProvider.overrideWithValue(mockNotificationService),
          gamificationRepositoryProvider.overrideWithValue(mockGamificationRepo),
          taskListProvider.overrideWith((ref) => TestTaskListController(ref, [])),
        ],
        child: const MaterialApp(
          home: TaskListScreen(),
        ),
      ),
    );
    
    await tester.pumpAndSettle();
    
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    
    expect(find.text('Add New Task'), findsOneWidget);
    expect(find.text('Add Task'), findsOneWidget); // Button text
  });
}
