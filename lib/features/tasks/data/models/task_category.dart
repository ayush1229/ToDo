/// Preset task categories for gamification
enum TaskCategory {
  work,
  fitness,
  home,
  personal,
  shopping,
  learning,
}

/// Extension for display values
extension TaskCategoryExtension on TaskCategory {
  String get displayName {
    switch (this) {
      case TaskCategory.work:
        return 'Work';
      case TaskCategory.fitness:
        return 'Fitness';
      case TaskCategory.home:
        return 'Home';
      case TaskCategory.personal:
        return 'Personal';
      case TaskCategory.shopping:
        return 'Shopping';
      case TaskCategory.learning:
        return 'Learning';
    }
  }

  String get icon {
    switch (this) {
      case TaskCategory.work:
        return '💼';
      case TaskCategory.fitness:
        return '💪';
      case TaskCategory.home:
        return '🏠';
      case TaskCategory.personal:
        return '👤';
      case TaskCategory.shopping:
        return '🛒';
      case TaskCategory.learning:
        return '📚';
    }
  }

  String get description {
    switch (this) {
      case TaskCategory.work:
        return 'Work and professional tasks';
      case TaskCategory.fitness:
        return 'Exercise and health tasks';
      case TaskCategory.home:
        return 'Household chores and maintenance';
      case TaskCategory.personal:
        return 'Personal goals and self-care';
      case TaskCategory.shopping:
        return 'Shopping and errands';
      case TaskCategory.learning:
        return 'Education and skill development';
    }
  }
}
