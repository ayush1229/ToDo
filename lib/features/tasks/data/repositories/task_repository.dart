import 'package:sqflite/sqflite.dart';
import '../models/task_model.dart';
import '../../../tags/data/models/tag_model.dart';
import '../../../reminders/data/models/reminder_model.dart';

class TaskRepository {
  final Database _db;

  TaskRepository(this._db);

  Future<int> createTask(TaskModel task) async {
    return await _db.transaction((txn) async {
      final map = task.toMap();
      map.remove('id'); // Ensure ID is null for autoincrement
      final id = await txn.insert('tasks', map);
      
      if (task.tags.isNotEmpty) {
        for (final tag in task.tags) {
          if (tag.id != null) {
            await txn.insert('task_tags', {
              'taskId': id,
              'tagId': tag.id,
            });
          }
        }
      }

      if (task.reminders.isNotEmpty) {
        for (final reminder in task.reminders) {
          // Reminders are new entities linked to this task
          await txn.insert('reminders', {
            'taskId': id,
            'scheduledAt': reminder.scheduledAt.toIso8601String(),
            'isTriggered': reminder.isTriggered ? 1 : 0,
            'isSnoozed': reminder.isSnoozed ? 1 : 0,
          });
        }
      }
      return id;
    });
  }

  Future<List<TaskModel>> getTasks() async {
    final List<Map<String, dynamic>> maps = await _db.query('tasks');
    
    List<TaskModel> tasks = [];
    for (var map in maps) {
      final task = TaskModel.fromMap(map);
      final tags = await _getTagsForTask(task.id!);
      final reminders = await _getRemindersForTask(task.id!);
      tasks.add(task.copyWith(tags: tags, reminders: reminders));
    }
    return tasks;
  }

  Future<TaskModel?> getTask(int id) async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      final task = TaskModel.fromMap(maps.first);
      final tags = await _getTagsForTask(id);
      final reminders = await _getRemindersForTask(id);
      return task.copyWith(tags: tags, reminders: reminders);
    }
    return null;
  }

  Future<int> updateTask(TaskModel task) async {
    return await _db.transaction((txn) async {
      final result = await txn.update(
        'tasks',
        task.toMap(),
        where: 'id = ?',
        whereArgs: [task.id],
      );

      // Update tags
      await txn.delete(
        'task_tags',
        where: 'taskId = ?',
        whereArgs: [task.id],
      );

      if (task.tags.isNotEmpty) {
        for (final tag in task.tags) {
          if (tag.id != null) {
            await txn.insert('task_tags', {
              'taskId': task.id,
              'tagId': tag.id,
            });
          }
        }
      }

      // Update reminders: Delete all and re-insert for simplicity
      await txn.delete(
        'reminders',
        where: 'taskId = ?',
        whereArgs: [task.id],
      );

      if (task.reminders.isNotEmpty) {
        for (final reminder in task.reminders) {
          await txn.insert('reminders', {
            'taskId': task.id,
            'scheduledAt': reminder.scheduledAt.toIso8601String(),
            'isTriggered': reminder.isTriggered ? 1 : 0,
            'isSnoozed': reminder.isSnoozed ? 1 : 0,
          });
        }
      }

      return result;
    });
  }

  @override
  Future<int> deleteTask(int id) async {
    return await _db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  @override
  Future<List<TaskModel>> searchTasks(String query) async {
    final List<Map<String, dynamic>> maps = await _db.query(
      'tasks',
      where: 'title LIKE ? OR description LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
    );

    List<TaskModel> tasks = [];
    for (var map in maps) {
      final task = TaskModel.fromMap(map);
      final tags = await _getTagsForTask(task.id!);
      final reminders = await _getRemindersForTask(task.id!);
      tasks.add(task.copyWith(tags: tags, reminders: reminders));
    }
    return tasks;
  }



  Future<List<TagModel>> _getTagsForTask(int taskId) async {
    final List<Map<String, dynamic>> result = await _db.rawQuery('''
      SELECT t.* FROM tags t
      INNER JOIN task_tags tt ON t.id = tt.tagId
      WHERE tt.taskId = ?
    ''', [taskId]);

    return result.map((map) => TagModel.fromMap(map)).toList();
  }

  Future<List<ReminderModel>> _getRemindersForTask(int taskId) async {
    final List<Map<String, dynamic>> result = await _db.query(
      'reminders',
      where: 'taskId = ?',
      whereArgs: [taskId],
    );

    return result.map((map) => ReminderModel.fromMap(map)).toList();
  }
}

