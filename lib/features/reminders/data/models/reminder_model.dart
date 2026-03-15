class ReminderModel {
  final int? id;
  final int? taskId;
  final DateTime scheduledAt;
  final bool isTriggered;
  final bool isSnoozed;

  ReminderModel({
    this.id,
    this.taskId,
    required this.scheduledAt,
    this.isTriggered = false,
    this.isSnoozed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taskId': taskId,
      'scheduledAt': scheduledAt.toIso8601String(),
      'isTriggered': isTriggered ? 1 : 0,
      'isSnoozed': isSnoozed ? 1 : 0,
    };
  }

  factory ReminderModel.fromMap(Map<String, dynamic> map) {
    return ReminderModel(
      id: map['id'],
      taskId: map['taskId'],
      scheduledAt: DateTime.parse(map['scheduledAt']),
      isTriggered: map['isTriggered'] == 1,
      isSnoozed: map['isSnoozed'] == 1,
    );
  }
  ReminderModel copyWith({
    int? id,
    int? taskId,
    DateTime? scheduledAt,
    bool? isTriggered,
    bool? isSnoozed,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      taskId: taskId ?? this.taskId,
      scheduledAt: scheduledAt ?? this.scheduledAt,
      isTriggered: isTriggered ?? this.isTriggered,
      isSnoozed: isSnoozed ?? this.isSnoozed,
    );
  }
}
