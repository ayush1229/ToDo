class AnalyticsSnapshotModel {
  final int? id;
  final DateTime date;
  final int tasksCompleted;
  final int tasksCreated;
  final int focusMinutes;
  final int xpEarned;

  AnalyticsSnapshotModel({
    this.id,
    required this.date,
    this.tasksCompleted = 0,
    this.tasksCreated = 0,
    this.focusMinutes = 0,
    this.xpEarned = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'tasksCompleted': tasksCompleted,
      'tasksCreated': tasksCreated,
      'focusMinutes': focusMinutes,
      'xpEarned': xpEarned,
    };
  }

  factory AnalyticsSnapshotModel.fromMap(Map<String, dynamic> map) {
    return AnalyticsSnapshotModel(
      id: map['id'],
      date: DateTime.parse(map['date']),
      tasksCompleted: map['tasksCompleted'] ?? 0,
      tasksCreated: map['tasksCreated'] ?? 0,
      focusMinutes: map['focusMinutes'] ?? 0,
      xpEarned: map['xpEarned'] ?? 0,
    );
  }
}
