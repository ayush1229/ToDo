import 'package:sqflite/sqflite.dart';
import '../models/activity_log_model.dart';
import '../models/analytics_snapshot_model.dart';

class AnalyticsRepository {
  final Database _db;

  AnalyticsRepository(this._db);

  Future<int> logActivity(ActivityLogModel activity) async {
    return await _db.insert('activity_logs', activity.toMap());
  }

  Future<List<ActivityLogModel>> getActivities({int limit = 100, int offset = 0}) async {
    final maps = await _db.query(
      'activity_logs',
      orderBy: 'timestamp DESC',
      limit: limit,
      offset: offset,
    );
    return maps.map((m) => ActivityLogModel.fromMap(m)).toList();
  }

  Future<int> saveSnapshot(AnalyticsSnapshotModel snapshot) async {
    return await _db.insert('analytics_snapshots', snapshot.toMap());
  }

  Future<AnalyticsSnapshotModel?> getLatestSnapshot() async {
    final maps = await _db.query(
      'analytics_snapshots',
      orderBy: 'date DESC',
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return AnalyticsSnapshotModel.fromMap(maps.first);
    }
    return null;
  }

  Future<int> getActivityCount(String type) async {
    final result = await _db.rawQuery(
      'SELECT COUNT(*) FROM activity_logs WHERE type = ?',
      [type],
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }
}

