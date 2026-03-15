import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../gamification/data/repositories/gamification_repository.dart';
import '../../../gamification/data/models/achievement_progress_model.dart';
import '../../../gamification/data/models/achievement_definition_model.dart';
import '../../../../core/database/database_helper.dart';
import 'package:intl/intl.dart';

/// Provider for unlocked achievements
final unlockedAchievementsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  final repo = GamificationRepository(db);
  
  final progress = await repo.getAllAchievementProgress();
  final unlocked = progress.where((p) => p.isUnlocked).toList();
  
  // Fetch definitions for unlocked achievements
  final results = <Map<String, dynamic>>[];
  for (final prog in unlocked) {
    final def = await repo.getAchievementDefinition(prog.achievementId);
    if (def != null) {
      results.add({
        'progress': prog,
        'definition': def,
      });
    }
  }
  
  // Sort by unlock date
  results.sort((a, b) {
    final aDate = (a['progress'] as AchievementProgressModel).unlockedAt;
    final bDate = (b['progress'] as AchievementProgressModel).unlockedAt;
    if (aDate == null || bDate == null) return 0;
    return bDate.compareTo(aDate);
  });
  
  return results;
});

/// Achievement Timeline - Shows unlocked achievements in chronological order
class AchievementTimelineChart extends ConsumerWidget {
  const AchievementTimelineChart({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final achievementsAsync = ref.watch(unlockedAchievementsProvider);

    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Achievements',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                achievementsAsync.when(
                  data: (achievements) => Chip(
                    label: Text('${achievements.length} unlocked'),
                    backgroundColor: Colors.amber[100],
                    labelStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  loading: () => const SizedBox(),
                  error: (_, __) => const SizedBox(),
                ),
              ],
            ),
            const SizedBox(height: 16),
            achievementsAsync.when(
              data: (achievements) {
                if (achievements.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.emoji_events, size: 64, color: Colors.grey),
                          SizedBox(height: 16),
                          Text(
                            'No achievements unlocked yet',
                            style: TextStyle(color: Colors.grey),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Complete tasks to start earning achievements!',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: achievements.length,
                  itemBuilder: (context, index) {
                    final data = achievements[index];
                    final progress = data['progress'] as AchievementProgressModel;
                    final definition = data['definition'] as AchievementDefinitionModel;

                    return _TimelineItem(
                      progress: progress,
                      definition: definition,
                      isFirst: index == 0,
                      isLast: index == achievements.length - 1,
                    );
                  },
                );
              },
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stack) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text('Error loading achievements: $error'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimelineItem extends StatelessWidget {
  final AchievementProgressModel progress;
  final AchievementDefinitionModel definition;
  final bool isFirst;
  final bool isLast;

  const _TimelineItem({
    required this.progress,
    required this.definition,
    required this.isFirst,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final rarityColor = _getRarityColor(definition.rarity);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Timeline indicator
          Column(
            children: [
              if (!isFirst)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.grey[300],
                  ),
                ),
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: rarityColor,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 3),
                  boxShadow: [
                    BoxShadow(
                      color: rarityColor.withOpacity(0.3),
                      blurRadius: 4,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.check,
                  size: 14,
                  color: Colors.white,
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    color: Colors.grey[300],
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),
          // Achievement details
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          definition.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: rarityColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: rarityColor, width: 1),
                        ),
                        child: Text(
                          _getRarityName(definition.rarity),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: rarityColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    definition.description,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: Colors.grey[500]),
                      const SizedBox(width: 4),
                      Text(
                        progress.unlockedAt != null
                            ? DateFormat('MMM d, y - h:mm a').format(progress.unlockedAt!)
                            : 'Unknown',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.star, size: 14, color: Colors.amber[700]),
                      const SizedBox(width: 4),
                      Text(
                        '+${definition.xpReward} XP',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber[700],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (definition.coinReward > 0) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.monetization_on, size: 14, color: Colors.orange[700]),
                        const SizedBox(width: 4),
                        Text(
                          '+${definition.coinReward}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRarityColor(AchievementRarity rarity) {
    switch (rarity) {
      case AchievementRarity.common:
        return Colors.grey;
      case AchievementRarity.rare:
        return Colors.blue;
      case AchievementRarity.epic:
        return Colors.purple;
      case AchievementRarity.legendary:
        return Colors.amber;
    }
  }

  String _getRarityName(AchievementRarity rarity) {
    return rarity.toString().split('.').last.toUpperCase();
  }
}
