class ActivityLogModel {
  final int? id;
  final ActivityType type;
  final DateTime timestamp;
  final int? taskId;
  final String? taskTitle;
  final String? taskDescription;
  final int? value;

  ActivityLogModel({
    this.id,
    required this.type,
    required this.timestamp,
    this.taskId,
    this.taskTitle,
    this.taskDescription,
    this.value,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'type': type.name,
      'timestamp': timestamp.toIso8601String(),
      'taskId': taskId,
      'taskTitle': taskTitle,
      'taskDescription': taskDescription,
      'value': value,
    };
  }

  factory ActivityLogModel.fromMap(Map<String, dynamic> map) {
    return ActivityLogModel(
      id: map['id'],
      type: ActivityType.values.firstWhere((e) => e.name == map['type']),
      timestamp: DateTime.parse(map['timestamp']),
      taskId: map['taskId'],
      taskTitle: map['taskTitle'],
      taskDescription: map['taskDescription'],
      value: map['value'],
    );
  }
}

enum ActivityType {
  task_created,
  task_completed,
  task_uncompleted,
  task_deleted,
  task_rescheduled,
  task_snoozed,
  focus_session_started,
  focus_session_completed,
}
