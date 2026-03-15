import 'dart:convert';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart'; // Add file_picker to pubspec if not present (it is there)
import 'package:sqflite/sqflite.dart';
import 'package:intl/intl.dart';
import 'database_service.dart';

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(DatabaseService());
});

class BackupService {
  final DatabaseService _dbService;

  BackupService(this._dbService);

  Future<String?> exportData() async {
    try {
      print('[BackupService] Starting export...');
      final db = await _dbService.database;
      print('[BackupService] Database obtained');
      
      // 1. Fetch all data
      final tasks = await db.query('tasks');
      final tags = await db.query('tags');
      final taskTags = await db.query('task_tags');
      final reminders = await db.query('reminders');
      final gamification = await db.query('gamification');
      final settings = await db.query('settings');
      final activityLogs = await db.query('activity_logs');
      
      print('[BackupService] Data fetched - tasks: ${tasks.length}, tags: ${tags.length}');

      // 2. Construct JSON
      final data = {
        'version': 1,
        'timestamp': DateTime.now().toIso8601String(),
        'data': {
          'tasks': tasks,
          'tags': tags,
          'task_tags': taskTags,
          'reminders': reminders,
          'gamification': gamification,
          'settings': settings,
          'activity_logs': activityLogs,
        }
      };

      final jsonString = jsonEncode(data);
      print('[BackupService] JSON encoded, size: ${jsonString.length} bytes');

      // 3. Save to file
      print('[BackupService] Opening file picker...');
      String? outputFile = await FilePicker.platform.saveFile(
        dialogTitle: 'Save Backup',
        fileName: 'todoapp_backup_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.json',
      );
      
      print('[BackupService] File picker result: $outputFile');

      if (outputFile != null) {
        final file = File(outputFile);
        await file.writeAsString(jsonString);
        print('[BackupService] Backup saved successfully to: $outputFile');
        return outputFile;
      }
      print('[BackupService] User cancelled file picker');
      return null; // User cancelled
    } catch (e, stackTrace) {
      print('[BackupService] Export error: $e');
      print('[BackupService] Stack trace: $stackTrace');
      throw Exception('Export failed: $e');
    }
  }

  Future<bool> importData() async {
    try {
      print('[BackupService] Starting import...');
      // 1. Pick file
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      
      print('[BackupService] File picker result: ${result?.files.single.path}');

      if (result != null && result.files.single.path != null) {
        final file = File(result.files.single.path!);
        print('[BackupService] Reading file...');
        final jsonString = await file.readAsString();
        print('[BackupService] File size: ${jsonString.length} bytes');
        
        final Map<String, dynamic> data = jsonDecode(jsonString);

        if (data['version'] != 1 || data['data'] == null) {
          throw Exception('Invalid backup file format');
        }

        final tables = data['data'] as Map<String, dynamic>;
        print('[BackupService] Restoring ${tables.length} tables...');

        final db = await _dbService.database;
        await db.transaction((txn) async {
          // 2. Clear existing data
          print('[BackupService] Clearing existing data...');
          await txn.delete('task_tags');
          await txn.delete('reminders');
          await txn.delete('tasks');
          await txn.delete('tags');
          await txn.delete('gamification');
          await txn.delete('settings');
          await txn.delete('activity_logs');

          // 3. Insert new data
          // Helper to insert safely
          Future<void> insertAll(String table, List<dynamic> rows) async {
            for (var row in rows) {
              await txn.insert(table, row as Map<String, dynamic>);
            }
            print('[BackupService] Restored $table: ${rows.length} rows');
          }

          await insertAll('tags', tables['tags']);
          await insertAll('tasks', tables['tasks']);
          await insertAll('task_tags', tables['task_tags']);
          await insertAll('reminders', tables['reminders']);
          await insertAll('gamification', tables['gamification']);
          await insertAll('settings', tables['settings']);
          await insertAll('activity_logs', tables['activity_logs']);
        });
        
        print('[BackupService] Import completed successfully');
        return true;
      }
      print('[BackupService] User cancelled file picker');
      return false; // User cancelled
    } catch (e, stackTrace) {
      print('[BackupService] Import error: $e');
      print('[BackupService] Stack trace: $stackTrace');
      throw Exception('Import failed: $e');
    }
  }
}
