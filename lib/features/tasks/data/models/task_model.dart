import 'package:sqflite/sqflite.dart';
import '../../../tags/data/models/tag_model.dart';
import '../../../reminders/data/models/reminder_model.dart';
import 'task_category.dart';

enum TaskPriority {
  low,
  medium,
  high,
  critical,
}

class TaskModel {
  final int? id;
  final String title;
  final String? description;
  final bool isCompleted;
  final TaskPriority priority;
  final DateTime? dueDateTime;
  final bool hasDueTime;
  final DateTime? completedAt;
  final DateTime? snoozeUntil;
  final DateTime createdAt;
  final DateTime updatedAt;
  final TaskCategory category; // Required category for gamification
  final List<TagModel> tags;
  final List<ReminderModel> reminders;
  final String? recurrenceInterval; // 'daily', 'weekly', 'custom'
  final List<int>? recurrenceDays; // 1 = Monday, 7 = Sunday
  final DateTime? lastCompletedAt; // Track recurrence logic

  TaskModel({
    this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    this.priority = TaskPriority.medium,
    this.dueDateTime,
    this.hasDueTime = false,
    this.completedAt,
    this.snoozeUntil,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.category = TaskCategory.personal, 
    this.tags = const [],
    this.reminders = const [],
    this.recurrenceInterval,
    this.recurrenceDays,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        lastCompletedAt = null;

  // Factory constructor from database map
  factory TaskModel.fromMap(Map<String, dynamic> map, {List<TagModel> tags = const [], List<ReminderModel> reminders = const []}) {
    // Parse recurrence rule from JSON string if exists
    String? interval;
    List<int>? days;
    try {
      if (map['recurrenceRule'] != null) {
        // Simple parsing or use regex/split if not full JSON yet, but let's assume simple string for single values or JSON for complex
        // For now, let's look for simple format "daily", "weekly", or "custom:1,3,5"
        final rule = map['recurrenceRule'] as String;
        if (rule.startsWith('custom:')) {
          interval = 'custom';
          days = rule.substring(7).split(',').map((e) => int.tryParse(e) ?? 1).toList();
        } else {
          interval = rule;
        }
      }
    } catch (e) {
      // ignore error
    }

    return TaskModel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      isCompleted: (map['isCompleted'] as int) == 1,
      priority: TaskPriority.values[map['priority'] as int],
      dueDateTime: map['dueDateTime'] != null ? DateTime.parse(map['dueDateTime'] as String) : null,
      hasDueTime: (map['hasDueTime'] as int? ?? 0) == 1,
      completedAt: map['completedAt'] != null ? DateTime.parse(map['completedAt'] as String) : null,
      snoozeUntil: map['snoozeUntil'] != null ? DateTime.parse(map['snoozeUntil'] as String) : null,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: DateTime.parse(map['updatedAt'] as String),
      category: TaskCategory.values[map['category'] as int? ?? TaskCategory.personal.index],
      tags: tags,
      reminders: reminders,
      recurrenceInterval: interval,
      recurrenceDays: days,
    );
  }

  // Convert to database map
  Map<String, dynamic> toMap() {
    String? rule;
    if (recurrenceInterval != null) {
      if (recurrenceInterval == 'custom' && recurrenceDays != null && recurrenceDays!.isNotEmpty) {
        rule = 'custom:${recurrenceDays!.join(',')}';
      } else {
        rule = recurrenceInterval;
      }
    }

    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'priority': priority.index,
      'dueDateTime': dueDateTime?.toIso8601String(),
      'hasDueTime': hasDueTime ? 1 : 0,
      'completedAt': completedAt?.toIso8601String(),
      'snoozeUntil': snoozeUntil?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'category': category.index,
      'recurrenceRule': rule, // Map to existing column
    };
  }

  // CopyWith method for creating modified copies
  TaskModel copyWith({
    int? id,
    String? title,
    String? description,
    bool? isCompleted,
    TaskPriority? priority,
    DateTime? dueDateTime,
    bool? hasDueTime,
    DateTime? completedAt,
    DateTime? snoozeUntil,
    DateTime? createdAt,
    DateTime? updatedAt,
    TaskCategory? category,
    List<TagModel>? tags,
    List<ReminderModel>? reminders,
    String? recurrenceInterval,
    List<int>? recurrenceDays,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      dueDateTime: dueDateTime ?? this.dueDateTime,
      hasDueTime: hasDueTime ?? this.hasDueTime,
      completedAt: completedAt ?? this.completedAt,
      snoozeUntil: snoozeUntil ?? this.snoozeUntil,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      reminders: reminders ?? this.reminders,
      recurrenceInterval: recurrenceInterval ?? this.recurrenceInterval,
      recurrenceDays: recurrenceDays ?? this.recurrenceDays,
    );
  }
}
