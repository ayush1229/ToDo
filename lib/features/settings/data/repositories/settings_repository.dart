import 'package:sqflite/sqflite.dart';
import '../models/settings_model.dart';

class SettingsRepository {
  final Database _db;

  SettingsRepository(this._db);

  /// Get the single settings row. If not exists, return default.
  Future<SettingsModel> getSettings() async {
    final List<Map<String, dynamic>> maps = await _db.query('settings', limit: 1);
    
    if (maps.isNotEmpty) {
      return SettingsModel.fromMap(maps.first);
    } else {
      // Create default if not exists
      final defaultSettings = SettingsModel();
      await saveSettings(defaultSettings);
      return defaultSettings;
    }
  }

  Future<int> saveSettings(SettingsModel settings) async {
    // Upsert logic: if id exists update, else insert
    // Since we expect only one row, we can just check count or try update first
    if (settings.id != null) {
      return await _db.update(
        'settings',
        settings.toMap(),
        where: 'id = ?',
        whereArgs: [settings.id],
      );
    } else {
      // Check if any row exists to avoid duplicates if ID was null by mistake
      final count = Sqflite.firstIntValue(await _db.rawQuery('SELECT COUNT(*) FROM settings'));
      if (count != null && count > 0) {
        // Update the existing first row
        final existing = await getSettings();
        // Merge or overwrite... simpler to just update the existing ID
        return await _db.update(
          'settings',
          settings.toMap(), // This will be new values
          where: 'id = ?',
          whereArgs: [existing.id],
        );
      }
      return await _db.insert('settings', settings.toMap());
    }
  }
}
