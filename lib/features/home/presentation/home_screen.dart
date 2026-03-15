import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/router/app_router.dart';
import '../../search/presentation/search_screen.dart';
import '../../gamification/presentation/new_achievements_screen.dart';
import '../../gamification/presentation/controllers/gamification_controller.dart';
import '../../tasks/presentation/controllers/task_controller.dart';
import '../../focus/presentation/controllers/focus_controller.dart';
import '../../analytics/presentation/analytics_screen.dart'; 

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    debugPrint('🏠 HomeScreen Build Called');
    final gamificationAsync = ref.watch(gamificationProvider);
    final tasksAsync = ref.watch(taskListProvider);
    // We can also watch focus state to show if timer is running
    final focusState = ref.watch(focusProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SearchScreen())),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Welcome & Gamification
            gamificationAsync.when(
              data: (data) => InkWell(
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NewAchievementsScreen())),
                  child: Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        'Level ${data.currentLevel}', 
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                        ),
                      ),
                      const SizedBox(height: 8),
                      LinearProgressIndicator(
                        value: (data.currentXp % 100) / 100,
                        backgroundColor: Colors.white24,
                      ),
                      const SizedBox(height: 8),
                      Text('${data.currentXp} XP Total'),
                    ],
                  ),
                ),
              ),
              ),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => const SizedBox(),
            ),
            const SizedBox(height: 16),


            // 2. Focus Action
            Card(
              child: ListTile(
                leading: Icon(
                  Icons.timer, 
                  color: focusState.isRunning ? Colors.green : Colors.orange,
                  size: 40,
                ),
                title: Text(focusState.isRunning ? 'Focus Session Active' : 'Start Focus Session'),
                subtitle: Text(focusState.isRunning 
                    ? '${(focusState.remainingSeconds ~/ 60)}m remaining' 
                    : 'Boost your productivity now'
                ),
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () {
                  // Navigate to Focus tab
                  final mainScreenState = context.findAncestorStateOfType<MainScreenState>();
                  if (mainScreenState != null) {
                    mainScreenState.navigateToTab(3); // Focus tab is at index 3
                  }
                },
              ),
            ),

            const SizedBox(height: 16),

            // 3. Today's Tasks Summary
            const Text(
              'Tasks Overview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            tasksAsync.when(
              data: (tasks) {
                final total = tasks.length;
                final completed = tasks.where((t) => t.isCompleted).length;
                final pending = total - completed;
                
                return Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        title: 'Pending',
                        value: pending.toString(),
                        icon: Icons.assignment_outlined,
                        color: Colors.orange,
                        onTap: () {
                          // Navigate to Tasks tab
                          final mainScreenState = context.findAncestorStateOfType<MainScreenState>();
                          if (mainScreenState != null) {
                            mainScreenState.navigateToTab(1); // Tasks tab is at index 1
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _SummaryCard(
                        title: 'Completed',
                        value: completed.toString(),
                        icon: Icons.check_circle_outline,
                        color: Colors.green,
                        onTap: () {
                          // Navigate to Tasks tab (could filter by completed if supported)
                          final mainScreenState = context.findAncestorStateOfType<MainScreenState>();
                          if (mainScreenState != null) {
                            mainScreenState.navigateToTab(1); // Tasks tab is at index 1
                          }
                        },
                      ),
                    ),
                  ],
                );
              },
              loading: () => const SizedBox(height: 100, child: Center(child: CircularProgressIndicator())),
              error: (e, _) => Text('Error loading tasks: $e'),
            ),
            const SizedBox(height: 24),
            
            // 4. Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _QuickActionButton(
                  icon: Icons.add,
                  label: 'Add Task',
                  onTap: () {
                    // Navigate to Tasks tab
                    final mainScreenState = context.findAncestorStateOfType<MainScreenState>();
                    if (mainScreenState != null) {
                      mainScreenState.navigateToTab(1); // Tasks tab is at index 1
                    }
                  },
                ),
                _QuickActionButton(
                  icon: Icons.emoji_events,
                  label: 'Progress',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AnalyticsScreen(initialTabIndex: 1)),
                    );
                  },
                ),
              ],
            ),
          ].animate(interval: 100.ms).fade().slideY(begin: 0.1, end: 0, curve: Curves.easeOut), // Animate children
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      clipBehavior: Clip.antiAlias, // Ensure InkWell ripple is clipped
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
              Text(title, style: Theme.of(context).textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickActionButton({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          CircleAvatar(
            radius: 24,
            child: Icon(icon),
          ),
          const SizedBox(height: 4),
          Text(label),
        ],
      ),
    );
  }
}
