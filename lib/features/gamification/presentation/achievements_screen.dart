import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../data/data_sources/achievements_data.dart';
import '../data/models/achievement_model.dart';
import '../presentation/controllers/gamification_controller.dart';

class AchievementsScreen extends ConsumerWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gamificationAsync = ref.watch(gamificationProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: gamificationAsync.when(
        data: (data) {
          // Note: This is the old achievements screen, use /new-achievements for full feature
          final unlockedIds = <String>[]; // TODO: fetch from new gamification system

          return GridView.builder(
            padding: const EdgeInsets.all(16.0),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.8,
            ),
            itemCount: defaultAchievements.length,
            itemBuilder: (context, index) {
              final achievement = defaultAchievements[index];
              final isUnlocked = unlockedIds.contains(achievement.id);
              
              return AchievementCard(
                achievement: achievement,
                isUnlocked: isUnlocked,
                index: index,
              );
            },
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
    );
  }
}

class AchievementCard extends StatelessWidget {
  final AchievementModel achievement;
  final bool isUnlocked;
  final int index;

  const AchievementCard({
    super.key,
    required this.achievement,
    required this.isUnlocked,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      color: isUnlocked
          ? colorScheme.primaryContainer
          : colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isUnlocked 
            ? BorderSide(color: colorScheme.primary, width: 2) 
            : BorderSide.none,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            _getIconFromHex(achievement.iconPath),
            size: 48,
            color: isUnlocked ? Colors.amber : Colors.grey,
          ),
          const SizedBox(height: 12),
          Text(
            achievement.title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: isUnlocked
                  ? colorScheme.onPrimaryContainer
                  : colorScheme.onSurface.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Text(
              achievement.description,
              style: TextStyle(
                fontSize: 12,
                color: isUnlocked
                    ? colorScheme.onPrimaryContainer.withOpacity(0.8)
                    : colorScheme.onSurface.withOpacity(0.4),
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (isUnlocked)
            Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                '+${achievement.xpReward} XP',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
            ),
        ],
      ),
    )
      .animate()
      .scale(delay: (index * 50).ms, duration: 300.ms, curve: Curves.easeOutBack)
      .slideX(begin: index % 2 == 0 ? -0.1 : 0.1, end: 0);
  }
}

// Helper function to get const IconData from hex string
IconData _getIconFromHex(String hexString) {
  final codePoint = int.parse(hexString);
  switch (codePoint) {
    case 0xe156: return Icons.check_circle;
    case 0xe159: return Icons.checklist;
    case 0xe88a: return Icons.grade;
    case 0xe425: return Icons.timer;
    case 0xe52f: return Icons.self_improvement;
    case 0xe91d: return Icons.trending_up;
    default: return Icons.star; // Fallback
  }
}
