import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../analytics/presentation/controllers/analytics_controller.dart';
import '../../analytics/data/models/activity_log_model.dart';
import '../../gamification/presentation/controllers/gamification_controller.dart';
import './widgets/xp_velocity_chart.dart';
import './widgets/achievement_timeline_chart.dart';

class AnalyticsScreen extends ConsumerStatefulWidget {
  final int initialTabIndex;
  
  const AnalyticsScreen({super.key, this.initialTabIndex = 0});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> 
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this, initialIndex: widget.initialTabIndex);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analytics & Progress'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.analytics), text: 'Overview'),
            Tab(icon: Icon(Icons.emoji_events), text: 'Progress'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildOverviewTab(),
          _buildGamificationTab(),
        ],
      ),
    );
  }

  Widget _buildOverviewTab() {
    final analyticsAsync = ref.watch(analyticsProvider);
    final gamificationAsync = ref.watch(gamificationProvider);
    final recentActivitiesAsync = ref.watch(recentActivitiesProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your Progress',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          gamificationAsync.when(
            data: (data) => Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text('Level ${data.currentLevel}', style: const TextStyle(fontSize: 20)),
                    const SizedBox(height: 8),
                    LinearProgressIndicator(
                      value: (data.currentXp % 100) / 100, // Assuming 100 XP per level
                      minHeight: 10,
                    ),
                    const SizedBox(height: 8),
                    Text('${data.currentXp} XP'),
                    const SizedBox(height: 16),
                    Text('Streak: ${data.currentStreak} days 🔥'),
                  ],
                ),
              ),
            ),
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error loading gamification: $e'),
          ),
          const SizedBox(height: 32),
          const Text(
            'Recent Activity',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          recentActivitiesAsync.when(
            data: (activities) {
              if (activities.isEmpty) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('No activities yet. Start completing tasks!'),
                  ),
                );
              }
              return Column(
                children: activities.map((activity) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: Icon(_getIconForActivityType(activity.type)),
                      title: Text(activity.taskTitle ?? _getActivityLabel(activity.type)),
                      subtitle: Text(DateFormat('MMM d, y - HH:mm').format(activity.timestamp)),
                      trailing: activity.value != null 
                        ? Text('+${activity.value} XP', style: const TextStyle(color: Colors.green))
                        : null,
                      onTap: () {
                        if (activity.taskTitle != null || activity.taskDescription != null) {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(activity.taskTitle ?? _getActivityLabel(activity.type)),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Type: ${_getActivityLabel(activity.type)}'),
                                  const SizedBox(height: 8),
                                  Text('Time: ${DateFormat('MMM d, y - HH:mm').format(activity.timestamp)}'),
                                  if (activity.taskDescription != null && activity.taskDescription!.isNotEmpty) ...[
                                    const SizedBox(height: 16),
                                    const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 4),
                                    Text(activity.taskDescription!),
                                  ],
                                  if (activity.value != null) ...[
                                    const SizedBox(height: 16),
                                    Text('XP Earned: ${activity.value}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                                  ],
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        }
                      },
                    ),
                  );
                }).toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Text('Error loading activities: $e'),
          ),
        ],
      ),
    );
  }

  Widget _buildGamificationTab() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // XP Velocity Chart
          const XpVelocityChart(days: 30),
          
          const SizedBox(height: 16),
          
          // Achievement Timeline
          const AchievementTimelineChart(),
          
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  IconData _getIconForActivityType(ActivityType type) {
    switch (type) {
      case ActivityType.task_created:
        return Icons.add_task;
      case ActivityType.task_completed:
        return Icons.check_circle;
      case ActivityType.task_deleted:
        return Icons.delete;
      case ActivityType.focus_session_completed:
        return Icons.timer;
      default:
        return Icons.event;
    }
  }

  String _getActivityLabel(ActivityType type) {
    switch (type) {
      case ActivityType.task_created:
        return 'Task Created';
      case ActivityType.task_completed:
        return 'Task Completed';
      case ActivityType.task_deleted:
        return 'Task Deleted';
      case ActivityType.focus_session_completed:
        return 'Focus Session Completed';
      default:
        return type.toString();
    }
  }
}
