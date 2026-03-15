import 'dart:convert';

class GamificationModel {
  final int? id;
  final int currentXp;
  final int currentLevel;
  final int currentStreak;
  final DateTime? lastTaskCompletionDate;
  final List<String> unlockedAchievements;
  final List<String> unlockedThemes;

  GamificationModel({
    this.id,
    this.currentXp = 0,
    this.currentLevel = 1,
    this.currentStreak = 0,
    this.lastTaskCompletionDate,
    this.unlockedAchievements = const [],
    this.unlockedThemes = const ['default'],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'currentXp': currentXp,
      'currentLevel': currentLevel,
      'currentStreak': currentStreak,
      'lastTaskCompletionDate': lastTaskCompletionDate?.toIso8601String(),
      'unlockedAchievements': jsonEncode(unlockedAchievements),
      'unlockedThemes': jsonEncode(unlockedThemes),
    };
  }

  factory GamificationModel.fromMap(Map<String, dynamic> map) {
    return GamificationModel(
      id: map['id'],
      currentXp: map['currentXp'] ?? 0,
      currentLevel: map['currentLevel'] ?? 1,
      currentStreak: map['currentStreak'] ?? 0,
      lastTaskCompletionDate: map['lastTaskCompletionDate'] != null
          ? DateTime.parse(map['lastTaskCompletionDate'])
          : null,
      unlockedAchievements: map['unlockedAchievements'] != null
          ? List<String>.from(jsonDecode(map['unlockedAchievements']))
          : [],
      unlockedThemes: map['unlockedThemes'] != null
          ? List<String>.from(jsonDecode(map['unlockedThemes']))
          : ['default'],
    );
  }
  GamificationModel copyWith({
    int? id,
    int? currentXp,
    int? currentLevel,
    int? currentStreak,
    DateTime? lastTaskCompletionDate,
    List<String>? unlockedAchievements,
    List<String>? unlockedThemes,
  }) {
    return GamificationModel(
      id: id ?? this.id,
      currentXp: currentXp ?? this.currentXp,
      currentLevel: currentLevel ?? this.currentLevel,
      currentStreak: currentStreak ?? this.currentStreak,
      lastTaskCompletionDate: lastTaskCompletionDate ?? this.lastTaskCompletionDate,
      unlockedAchievements: unlockedAchievements ?? this.unlockedAchievements,
      unlockedThemes: unlockedThemes ?? this.unlockedThemes,
    );
  }
}
