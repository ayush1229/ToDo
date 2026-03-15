import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:todoapp/features/home/presentation/home_screen.dart';
import 'package:todoapp/features/gamification/presentation/controllers/gamification_controller.dart';
import 'package:todoapp/features/gamification/data/models/gamification_model.dart';
import 'package:todoapp/features/tasks/presentation/controllers/task_controller.dart';
import 'package:todoapp/features/tasks/data/models/task_model.dart';
import 'package:todoapp/features/focus/presentation/controllers/focus_controller.dart';
import 'package:todoapp/features/gamification/data/repositories/gamification_repository.dart';
import 'package:todoapp/features/tasks/data/repositories/task_repository.dart';
import 'package:todoapp/core/services/repository_providers.dart';
import 'package:todoapp/core/services/notification_service.dart';

class TestGamificationController extends GamificationController {
  TestGamificationController(super.ref, GamificationModel initial) {
    state = AsyncValue.data(initial);
  }
  @override
  Future<void> loadGamificationData() async {} 
}

class TestTaskListController extends TaskListController {
  TestTaskListController(super.ref, List<TaskModel> initial) {
    state = AsyncValue.data(initial);
  }
  @override
  Future<void> loadTasks() async {}
}

class TestFocusController extends FocusController {
  TestFocusController(super.ref, FocusState initial) {
    state = initial;
  }
}

class MockGamificationRepository extends Mock implements GamificationRepository {}
class MockTaskRepository extends Mock implements TaskRepository {}
class MockNotificationService extends Mock implements NotificationService {}

void main() {
  testWidgets('HomeScreen renders dashboard correctly', (WidgetTester tester) async {
    final initialGamification = GamificationModel(currentXp: 100, currentLevel: 2);
    final initialTasks = <TaskModel>[];
    final initialFocus = FocusState(isRunning: false);

    final mockGamificationRepo = MockGamificationRepository();
    final mockTaskRepo = MockTaskRepository();
    final mockNotificationService = MockNotificationService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Repos & Services
          gamificationRepositoryProvider.overrideWithValue(mockGamificationRepo),
          taskRepositoryProvider.overrideWithValue(mockTaskRepo),
          notificationServiceProvider.overrideWithValue(mockNotificationService),
          
          // Controllers
          gamificationProvider.overrideWith((ref) => TestGamificationController(ref, initialGamification)),
          taskListProvider.overrideWith((ref) => TestTaskListController(ref, initialTasks)),
          focusProvider.overrideWith((ref) => TestFocusController(ref, initialFocus)),
        ],
        child: const MaterialApp(
          home: HomeScreen(),
        ),
      ),
    );

    // Pump animations
    await tester.pumpAndSettle();

    // Just verify the screen is present to check compilation and basic build
    expect(find.byType(HomeScreen), findsOneWidget);
  });
}
