import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../domain/services/level_service.dart';
import '../data/repositories/gamification_repository.dart';
import '../../../core/database/database_helper.dart';

/// Provider for level service
final levelServiceProvider = Provider<LevelService>((ref) => LevelService());

/// Enhanced profile screen with gamification stats
class EnhancedProfileScreen extends ConsumerWidget {
  const EnhancedProfileScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: FutureBuilder(
        future: _loadProfileData(ref),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final data = snapshot.data as ProfileData;
          
          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: 20),
                
                // XP Progress Ring with Level
                _buildXpProgressRing(context, data),
                
                const SizedBox(height: 32),
                
                // Stats Cards
                _buildStatsRow(data),
                
                const SizedBox(height: 24),
                
                // Equipped Cosmetics Preview
                _buildEquippedCosmetics(context, data),
                
                const SizedBox(height: 24),
                
                // Quick Actions
                _buildQuickActions(context),
                
                const SizedBox(height: 32),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<ProfileData> _loadProfileData(WidgetRef ref) async {
    final db = await ref.read(databaseProvider.future);
    final repo = GamificationRepository(db);
    final levelService = ref.read(levelServiceProvider);
    
    final progress = await repo.getUserProgress();
    final stats = await repo.getUserStats();
    final equipped = await repo.getEquippedItems();
    final levelInfo = levelService.getLevelInfo(progress.totalXp);
    
    return ProfileData(
      progress: progress,
      stats: stats,
      equippedItems: equipped,
      levelInfo: levelInfo,
    );
  }

  Widget _buildXpProgressRing(BuildContext context, ProfileData data) {
    final progress = data.levelInfo.progressPercent;
    
    return Column(
      children: [
        // Level Badge in Center
        Stack(
          alignment: Alignment.center,
          children: [
            // Outer Ring (Progress)
            SizedBox(
              width: 200,
              height: 200,
              child: CircularProgressIndicator(
                value: progress,
                strokeWidth: 12,
                backgroundColor: Colors.grey.shade800,
                valueColor: AlwaysStoppedAnimation<Color>(
                  _getLevelColor(data.levelInfo.currentLevel),
                ),
              ),
            ),
            
            // Level Display
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Level',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey.shade400,
                  ),
                ),
                Text(
                  '${data.levelInfo.currentLevel}',
                  style: TextStyle(
                    fontSize: 48,
                    fontWeight: FontWeight.bold,
                    color: _getLevelColor(data.levelInfo.currentLevel),
                  ),
                ),
              ],
            ),
          ],
        ),
        
        const SizedBox(height: 16),
        
        // XP Progress Text
        Text(
          '${data.progress.totalXp} / ${data.levelInfo.nextLevelXp} XP',
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          '${data.levelInfo.xpToNextLevel} XP to next level',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildStatsRow(ProfileData data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _buildStatCard(
              icon: Icons.check_circle,
              label: 'Tasks',
              value: '${data.stats.totalTasksCompleted}',
              color: Colors.green,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.local_fire_department,
              label: 'Streak',
              value: '${data.progress.currentStreak}',
              color: Colors.orange,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              icon: Icons.monetization_on,
              label: 'Coins',
              value: '${data.progress.coins}',
              color: Colors.amber,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEquippedCosmetics(BuildContext context, ProfileData data) {
    // TODO: Display actual equipped theme and icon
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade900,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Equipped Items',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.palette, color: Colors.purple.shade300),
                const SizedBox(width: 12),
                const Text('Theme: Default'),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    // Navigate to shop
                    Navigator.pushNamed(context, '/shop');
                  },
                  child: const Text('Change'),
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                Icon(Icons.emoji_events, color: Colors.amber.shade300),
                const SizedBox(width: 12),
                const Text('Icon: Default'),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/shop');
                  },
                  child: const Text('Change'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/achievements');
            },
            icon: const Icon(Icons.emoji_events),
            label: const Text('View Achievements'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(context, '/shop');
            },
            icon: const Icon(Icons.shopping_bag),
            label: const Text('Visit Shop'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  Color _getLevelColor(int level) {
    if (level >= 50) return Colors.purple;
    if (level >= 30) return Colors.blue;
    if (level >= 20) return Colors.green;
    if (level >= 10) return Colors.amber;
    return Colors.grey;
  }
}

class ProfileData {
  final dynamic progress;
  final dynamic stats;
  final List<dynamic> equippedItems;
  final dynamic levelInfo;

  ProfileData({
    required this.progress,
    required this.stats,
    required this.equippedItems,
    required this.levelInfo,
  });
}
