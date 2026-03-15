
enum AchievementType {
  firstTask,
  fiveTasks,
  tenTasks,
  firstFocus,
  focusMaster, // e.g. 5 hours of focus
  level5,
}

class AchievementModel {
  final String id;
  final String title;
  final String description;
  final String iconPath; // Asset path or IconData code? Let's use IconData code for simplicity or asset name
  final bool isUnlocked;
  final int xpReward;
  final AchievementType type;

  AchievementModel({
    required this.id,
    required this.title,
    required this.description,
    required this.iconPath,
    this.isUnlocked = false,
    required this.xpReward,
    required this.type,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'iconPath': iconPath,
      'isUnlocked': isUnlocked ? 1 : 0,
      'xpReward': xpReward,
      'type': type.index,
    };
  }

  factory AchievementModel.fromMap(Map<String, dynamic> map) {
    return AchievementModel(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      iconPath: map['iconPath'],
      isUnlocked: map['isUnlocked'] == 1,
      xpReward: map['xpReward'],
      type: AchievementType.values[map['type']],
    );
  }

  AchievementModel copyWith({bool? isUnlocked}) {
    return AchievementModel(
      id: id,
      title: title,
      description: description,
      iconPath: iconPath,
      isUnlocked: isUnlocked ?? this.isUnlocked,
      xpReward: xpReward,
      type: type,
    );
  }
}
