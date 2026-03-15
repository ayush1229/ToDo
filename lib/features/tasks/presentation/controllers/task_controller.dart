import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/repository_providers.dart';
import '../../data/models/task_model.dart';
import '../../../../features/analytics/presentation/controllers/analytics_controller.dart';
import '../../../../features/gamification/presentation/controllers/gamification_controller.dart';
import '../../../../features/analytics/data/models/activity_log_model.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../features/reminders/data/models/reminder_model.dart';
import '../../../tags/data/models/tag_model.dart';
import '../../../../features/gamification/domain/services/gamification_orchestrator.dart';
import '../../../../features/gamification/data/repositories/gamification_repository.dart';
import '../../../../core/database/database_helper.dart';
import '../../../../features/gamification/presentation/widgets/gamification_result_widget.dart';

import '../../../../features/tasks/domain/services/recurrence_service.dart';

final recurrenceServiceProvider = Provider<RecurrenceService>((ref) {
  return RecurrenceService();
});

final taskListProvider = StateNotifierProvider<TaskListController, AsyncValue<List<TaskModel>>>((ref) {
  return TaskListController(ref);
});

class TaskListController extends StateNotifier<AsyncValue<List<TaskModel>>> {
  final Ref _ref;
  TaskModel? _lastCompletedTask;
  GamificationResult? _lastGamificationResult;
  
  TaskModel? get lastCompletedTask => _lastCompletedTask;
  GamificationResult? get lastGamificationResult => _lastGamificationResult;

  TaskListController(this._ref) : super(const AsyncValue.loading()) {
    loadTasks();
  }

  Future<void> loadTasks() async {
    state = const AsyncValue.loading();
    try {
      final repository = _ref.read(taskRepositoryProvider);
      final tasks = await repository.getTasks();
      state = AsyncValue.data(tasks);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> addTask(String title, {
    List<TagModel> tags = const [], 
    DateTime? reminderTime, 
    DateTime? dueDateTime,
    bool hasDueTime = false,
    String? recurrenceInterval,
    List<int>? recurrenceDays,
  }) async {
    try {
      final repository = _ref.read(taskRepositoryProvider);
      
      final reminders = reminderTime != null 
          ? [ReminderModel(scheduledAt: reminderTime, isTriggered: false)] 
          : <ReminderModel>[];

      final newTask = TaskModel(
        title: title, 
        tags: tags, 
        reminders: reminders,
        dueDateTime: dueDateTime,
        hasDueTime: hasDueTime,
        recurrenceInterval: recurrenceInterval,
        recurrenceDays: recurrenceDays,
      );
      
      final id = await repository.createTask(newTask);
      
      // Schedule Notification
      if (reminderTime != null) {
        final notificationService = _ref.read(notificationServiceProvider);
        await notificationService.requestPermissions(); 
        await notificationService.scheduleNotification(
          id: id,
          title: 'Task Reminder',
          body: title,
          scheduledDate: reminderTime,
        );
      }

      // Log Activity
      _ref.read(analyticsProvider.notifier).logActivity(
        ActivityType.task_created,
        taskId: id,
      );

      // Reload tasks
      await loadTasks();
    } catch (e) {
      print('Error adding task: $e');
    }
  }

  Future<void> toggleTask(int id, bool isCompleted) async {
    try {
      final repository = _ref.read(taskRepositoryProvider);
      final task = await repository.getTask(id);
      
      if (task != null) {
        // Handle recurrence if completing
        if (isCompleted && task.recurrenceInterval != null) {
           final recurrenceService = _ref.read(recurrenceServiceProvider);
           final nextTask = recurrenceService.handleTaskCompletion(task);
           
           if (nextTask != null) {
             final newId = await repository.createTask(nextTask);
             
             // Schedule notifications for the new task
             if (nextTask.reminders.isNotEmpty) {
               final notificationService = _ref.read(notificationServiceProvider);
               for (final reminder in nextTask.reminders) {
                 await notificationService.scheduleNotification(
                   id: newId, // Use new ID
                   title: 'Task Reminder',
                   body: nextTask.title,
                   scheduledDate: reminder.scheduledAt,
                 );
               }
             }
           }
        }

        // Update current task
        await repository.updateTask(task.copyWith(isCompleted: isCompleted));
        
        if (isCompleted) {
          // Cancel notification for completed task
          _ref.read(notificationServiceProvider).cancelNotification(id);

          // Log Activity
          _ref.read(analyticsProvider.notifier).logActivity(
            ActivityType.task_completed,
            taskId: id,
            taskTitle: task.title,
            taskDescription: task.description,
          );
        }

        // Reload to reflect all changes (including potential new recurring task)
        await loadTasks();
      }
    } catch (e) {
      print('Error toggling task: $e');
      await loadTasks();
    }
  }

  Future<void> deleteTask(int id) async {
    try {
      final repository = _ref.read(taskRepositoryProvider);
      await repository.deleteTask(id);
      _ref.read(notificationServiceProvider).cancelNotification(id);
      
      state.whenData((tasks) {
        final updatedTasks = tasks.where((t) => t.id != id).toList();
        state = AsyncValue.data(updatedTasks);
      });
    } catch (e) {
      print('Error deleting task: $e');
      await loadTasks();
    }
  }

  Future<void> updateTask(TaskModel updatedTask) async {
    try {
      final repository = _ref.read(taskRepositoryProvider);
      await repository.updateTask(updatedTask);
      
      // Reschedule notifications
      final notificationService = _ref.read(notificationServiceProvider);
      await notificationService.cancelNotification(updatedTask.id!); // Cancel old
      
      if (updatedTask.reminders.isNotEmpty && !updatedTask.isCompleted) {
        for (final reminder in updatedTask.reminders) {
           await notificationService.scheduleNotification(
             id: updatedTask.id!,
             title: 'Task Reminder',
             body: updatedTask.title,
             scheduledDate: reminder.scheduledAt,
           );
        }
      }

      await loadTasks();
    } catch (e) {
      print('Error updating task: $e');
      await loadTasks();
    }
  }
}
