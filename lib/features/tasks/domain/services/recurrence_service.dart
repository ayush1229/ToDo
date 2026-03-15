import '../../data/models/task_model.dart';
import '../../../reminders/data/models/reminder_model.dart';

class RecurrenceService {
  /// Calculate the next due date based on the recurrence rule
  DateTime? getNextDueDate(TaskModel task) {
    if (task.recurrenceInterval == null) return null;
    if (task.dueDateTime == null) return null;

    final currentDue = task.dueDateTime!;
    
    // If completedAt is significantly after due date, should we schedule from completedAt?
    // Usually recurrence is from Due Date to maintain cadence.
    // Let's stick to Due Date based recursion for strict schedules.
    // But if we missed it by a lot, we might want to skip to "next possible".
    // For now, simple: Next Due = Current Due + Interval.
    
    DateTime nextDate = currentDue;

    switch (task.recurrenceInterval) {
      case 'daily':
        nextDate = currentDue.add(const Duration(days: 1));
        break;
      case 'weekly':
        nextDate = currentDue.add(const Duration(days: 7));
        break;
      case 'custom':
        if (task.recurrenceDays != null && task.recurrenceDays!.isNotEmpty) {
          nextDate = _getNextCustomDate(currentDue, task.recurrenceDays!);
        }
        break;
      default:
        return null;
    }

    // If the calculated next date is in the past (because user completed a very old task),
    // we should keep advancing until it's in the future.
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // Safety break to prevent infinite loops
    int safetyCounter = 0;
    while (nextDate.isBefore(today) && safetyCounter < 365) {
       switch (task.recurrenceInterval) {
        case 'daily':
          nextDate = nextDate.add(const Duration(days: 1));
          break;
        case 'weekly':
          nextDate = nextDate.add(const Duration(days: 7));
          break;
        case 'custom':
          if (task.recurrenceDays != null && task.recurrenceDays!.isNotEmpty) {
            nextDate = _getNextCustomDate(nextDate, task.recurrenceDays!);
          }
          break;
      }
      safetyCounter++;
    }

    return nextDate;
  }

  DateTime _getNextCustomDate(DateTime current, List<int> days) {
    // Current weekday: 1 = Mon, 7 = Sun
    // We want the next day in the list.
    // Sort days just in case
    final sortedDays = [...days]..sort();
    
    // Try to find a day later in the current week
    for (final day in sortedDays) {
      if (day > current.weekday) {
        final delta = day - current.weekday;
        return current.add(Duration(days: delta));
      }
    }
    
    // If not found, wrap to the first day in the next week
    final firstDay = sortedDays.first;
    final daysUntilNextWeek = (7 - current.weekday) + firstDay;
    return current.add(Duration(days: daysUntilNextWeek));
  }

  /// Generate the next task instance from a completed recurring task
  TaskModel? handleTaskCompletion(TaskModel task) {
    if (task.recurrenceInterval == null) return null;
    
    final nextDue = getNextDueDate(task);
    if (nextDue == null) return null;

    // specific logic: shift reminders
    List<ReminderModel> nextReminders = [];
    if (task.dueDateTime != null) {
      final difference = nextDue.difference(task.dueDateTime!);
      nextReminders = task.reminders.map<ReminderModel>((r) {
        return r.copyWith(
          scheduledAt: r.scheduledAt.add(difference),
          isTriggered: false,
          isSnoozed: false,
        );
      }).toList();
    }

    return task.copyWith(
      id: null, // New ID for database to auto-generate
      isCompleted: false,
      completedAt: null, // Reset completed state
      dueDateTime: nextDue,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      reminders: nextReminders,
      // Keep recurrence settings to keep it recurring forever
    );
  }
}
