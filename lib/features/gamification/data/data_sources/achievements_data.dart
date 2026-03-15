import '../models/achievement_model.dart';

final List<AchievementModel> defaultAchievements = [
  AchievementModel(
    id: 'first_task',
    title: 'First Step',
    description: 'Complete your first task',
    iconPath: '0xe156', // Icons.check_circle
    xpReward: 50,
    type: AchievementType.firstTask,
  ),
  AchievementModel(
    id: 'five_tasks',
    title: 'Getting Done',
    description: 'Complete 5 tasks',
    iconPath: '0xe159', // Icons.checklist
    xpReward: 100,
    type: AchievementType.fiveTasks,
  ),
  AchievementModel(
    id: 'ten_tasks',
    title: 'Productivity Machine',
    description: 'Complete 10 tasks',
    iconPath: '0xe88a', // Icons.grade
    xpReward: 200,
    type: AchievementType.tenTasks,
  ),
  AchievementModel(
    id: 'first_focus',
    title: 'Laser Focus',
    description: 'Complete your first focus session',
    iconPath: '0xe425', // Icons.timer
    xpReward: 50,
    type: AchievementType.firstFocus,
  ),
  AchievementModel(
    id: 'focus_master',
    title: 'Zen Master',
    description: 'Complete 5 focus sessions',
    iconPath: '0xe52f', // Icons.self_improvement
    xpReward: 300,
    type: AchievementType.focusMaster,
  ),
  AchievementModel(
    id: 'level_5',
    title: 'Level Up',
    description: 'Reach Level 5',
    iconPath: '0xe91d', // Icons.trending_up
    xpReward: 500,
    type: AchievementType.level5,
  ),
];
