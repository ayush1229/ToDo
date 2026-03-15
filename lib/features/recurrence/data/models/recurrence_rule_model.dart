import 'dart:convert';

class RecurrenceRuleModel {
  final RecurrenceType type;
  final int interval;
  final List<int>? daysOfWeek;
  final int? dayOfMonth;
  final DateTime? endDate;
  final int? occurrenceCount;

  RecurrenceRuleModel({
    required this.type,
    required this.interval,
    this.daysOfWeek,
    this.dayOfMonth,
    this.endDate,
    this.occurrenceCount,
  });

  Map<String, dynamic> toMap() {
    return {
      'type': type.name,
      'interval': interval,
      'daysOfWeek': daysOfWeek != null ? jsonEncode(daysOfWeek) : null,
      'dayOfMonth': dayOfMonth,
      'endDate': endDate?.toIso8601String(),
      'occurrenceCount': occurrenceCount,
    };
  }

  factory RecurrenceRuleModel.fromMap(Map<String, dynamic> map) {
    return RecurrenceRuleModel(
      type: RecurrenceType.values.firstWhere((e) => e.name == map['type']),
      interval: map['interval'],
      daysOfWeek: map['daysOfWeek'] != null
          ? List<int>.from(jsonDecode(map['daysOfWeek']))
          : null,
      dayOfMonth: map['dayOfMonth'],
      endDate: map['endDate'] != null ? DateTime.parse(map['endDate']) : null,
      occurrenceCount: map['occurrenceCount'],
    );
  }
}

enum RecurrenceType {
  daily,
  weekly,
  monthly,
  yearly,
  custom,
}
