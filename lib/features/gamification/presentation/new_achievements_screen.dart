import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/achievement_definition_model.dart';
import '../data/models/achievement_progress_model.dart';
import '../data/repositories/gamification_repository.dart';
import '../../../core/database/database_helper.dart';

/// Provider for achievements data
final achievementsProvider = FutureProvider<AchievementsData>((ref) async {
  final db = await ref.watch(databaseProvider.future);
  final repo = GamificationRepository(db);
  
  final definitions = await repo.getAchievementDefinitions();
  final progress = await repo.getAllAchievementProgress();
  
  return AchievementsData(
    definitions: definitions,
    progress: progress,
  );
});

/// Achievements screen with filterable grid
class NewAchievementsScreen extends ConsumerStatefulWidget {
  const NewAchievementsScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<NewAchievementsScreen> createState() => _NewAchievementsScreenState();
}

class _NewAchievementsScreenState extends ConsumerState<NewAchievementsScreen> {
  AchievementCategory? _selectedCategory;
  AchievementFilter _selectedFilter = AchievementFilter.all;

  @override
  Widget build(BuildContext context) {
    final achievementsAsync = ref.watch(achievementsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Achievements'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: achievementsAsync.when(
        data: (data) {
          // Filter achievements
          final filtered = _filterAchievements(data);
          
          return Column(
            children: [
              // Filter Chips
              _buildFilterChips(),
              
              // Category Tabs
              _buildCategoryTabs(),
              
              const Divider(),
              
              // Achievement Grid
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('No achievements found'))
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.85,
                        ),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) {
                          final item = filtered[index];
                          return _buildAchievementCard(item.definition, item.progress);
                        },
                      ),
              ),
            ],
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(child: Text('Error: $error')),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: AchievementFilter.values.map((filter) {
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: FilterChip(
              label: Text(_getFilterLabel(filter)),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedFilter = filter;
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _buildCategoryChip('All', null),
          ...AchievementCategory.values.map((category) {
            return _buildCategoryChip(_getCategoryLabel(category), category);
          }),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(String label, AchievementCategory? category) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          setState(() {
            _selectedCategory = category;
          });
        },
      ),
    );
  }

  Widget _buildAchievementCard(AchievementDefinitionModel definition, AchievementProgressModel? progress) {
    final isUnlocked = progress?.isUnlocked ?? false;
    final isHidden = definition.isHidden && !isUnlocked;
    
    return GestureDetector(
      onTap: () => _showAchievementDetails(definition, progress),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _getRarityColor(definition.rarity).withOpacity(0.5),
            width: 2,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon and Rarity Badge
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    isUnlocked ? Icons.emoji_events : Icons.lock,
                    size: 32,
                    color: isUnlocked ? _getRarityColor(definition.rarity) : Colors.grey,
                  ),
                  _buildRarityBadge(definition.rarity),
                ],
              ),
              
              const SizedBox(height: 8),
              
              // Title
              Text(
                isHidden ? '???' : definition.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 4),
              
              // Description
              Expanded(
                child: Text(
                  isHidden ? 'Hidden achievement' : definition.description,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              
              // Progress bar if not unlocked
              if (!isUnlocked && progress != null && definition.threshold != null)
                Column(
                  children: [
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: progress.currentProgress / definition.threshold!,
                      backgroundColor: Colors.grey.shade800,
                      valueColor: AlwaysStoppedAnimation(_getRarityColor(definition.rarity)),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${progress.currentProgress}/${definition.threshold}',
                      style: TextStyle(
                        fontSize: 10,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              
              // Reward info
              if (isUnlocked)
                Row(
                  children: [
                    Icon(Icons.star, size: 16, color: Colors.amber.shade300),
                    const SizedBox(width: 4),
                    Text(
                      '+${definition.xpReward} XP',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRarityBadge(AchievementRarity rarity) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: _getRarityColor(rarity).withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        _getRarityLabel(rarity),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: _getRarityColor(rarity),
        ),
      ),
    );
  }

  void _showAchievementDetails(AchievementDefinitionModel definition, AchievementProgressModel? progress) {
    final isUnlocked = progress?.isUnlocked ?? false;
    final isClaimed = progress?.isClaimed ?? false;
    
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isUnlocked ? Icons.emoji_events : Icons.lock,
                  size: 48,
                  color: _getRarityColor(definition.rarity),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        definition.title,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      _buildRarityBadge(definition.rarity),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            Text(
              definition.description,
              style: const TextStyle(fontSize: 16),
            ),
            
            const SizedBox(height: 16),
            
            // Rewards
            Row(
              children: [
                const Icon(Icons.star, size: 20, color: Colors.amber),
                const SizedBox(width: 8),
                Text('${definition.xpReward} XP'),
                const SizedBox(width: 16),
                const Icon(Icons.monetization_on, size: 20, color: Colors.amber),
                const SizedBox(width: 8),
                Text('${definition.coinReward} Coins'),
              ],
            ),
            
            if (isUnlocked && !isClaimed)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: ElevatedButton(
                  onPressed: () {
                    // TODO: Claim reward
                    Navigator.pop(context);
                  },
                  child: const Text('Claim Reward'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<AchievementItem> _filterAchievements(AchievementsData data) {
    var items = data.definitions.map((def) {
      final progress = data.progress.firstWhere(
        (p) => p.achievementId == def.id,
        orElse: () => AchievementProgressModel(achievementId: def.id),
      );
      return AchievementItem(definition: def, progress: progress);
    }).toList();

    // Filter by category
    if (_selectedCategory != null) {
      items = items.where((item) => item.definition.category == _selectedCategory).toList();
    }

    // Filter by status
    switch (_selectedFilter) {
      case AchievementFilter.unlocked:
        items = items.where((item) => item.progress.isUnlocked).toList();
        break;
      case AchievementFilter.locked:
        items = items.where((item) => !item.progress.isUnlocked).toList();
        break;
      case AchievementFilter.unclaimed:
        items = items.where((item) => item.progress.isUnlocked && !item.progress.isClaimed).toList();
        break;
      case AchievementFilter.all:
        break;
    }

    return items;
  }

  String _getFilterLabel(AchievementFilter filter) {
    switch (filter) {
      case AchievementFilter.all:
        return 'All';
      case AchievementFilter.unlocked:
        return 'Unlocked';
      case AchievementFilter.locked:
        return 'Locked';
      case AchievementFilter.unclaimed:
        return 'Unclaimed';
    }
  }

  String _getCategoryLabel(AchievementCategory category) {
    return category.name[0].toUpperCase() + category.name.substring(1);
  }

  String _getRarityLabel(AchievementRarity rarity) {
    return rarity.name.toUpperCase();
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
}

enum AchievementFilter {
  all,
  unlocked,
  locked,
  unclaimed,
}

class AchievementsData {
  final List<AchievementDefinitionModel> definitions;
  final List<AchievementProgressModel> progress;

  AchievementsData({
    required this.definitions,
    required this.progress,
  });
}

class AchievementItem {
  final AchievementDefinitionModel definition;
  final AchievementProgressModel progress;

  AchievementItem({
    required this.definition,
    required this.progress,
  });
}
