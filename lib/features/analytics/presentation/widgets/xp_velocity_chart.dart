import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../gamification/data/repositories/gamification_repository.dart';
import '../../../gamification/data/models/xp_event_model.dart';
import '../../../../core/database/database_helper.dart';
import 'package:intl/intl.dart';

/// Provider for XP events data
final xpEventsProvider = FutureProvider.family<List<XpEventModel>, int>((ref, days) async {
  final db = await ref.watch(databaseProvider.future);
  final repo = GamificationRepository(db);
  
  final startDate = DateTime.now().subtract(Duration(days: days));
  return await repo.getXpEventsSince(startDate);
});

/// XP Velocity Chart - Line chart showing daily XP gains
class XpVelocityChart extends ConsumerWidget {
  final int days;

  const XpVelocityChart({
    Key? key,
    this.days = 30,
  }) : super(key: key);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final xpEventsAsync = ref.watch(xpEventsProvider(days));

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
                  'XP Velocity',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Text(
                  'Last $days days',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: xpEventsAsync.when(
                data: (events) {
                  if (events.isEmpty) {
                    return const Center(
                      child: Text('No XP data yet. Complete tasks to see your progress!'),
                    );
                  }

                  final dailyXp = _aggregateByDay(events);
                  final spots = _createSpots(dailyXp);

                  return LineChart(
                    LineChartData(
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 50,
                        getDrawingHorizontalLine: (value) {
                          return FlLine(
                            color: Colors.grey[300],
                            strokeWidth: 1,
                          );
                        },
                      ),
                      titlesData: FlTitlesData(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            getTitlesWidget: (value, meta) {
                              return Text(
                                value.toInt().toString(),
                                style: const TextStyle(fontSize: 10),
                              );
                            },
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            interval: days / 5,
                            getTitlesWidget: (value, meta) {
                              final date = DateTime.now().subtract(
                                Duration(days: days - value.toInt()),
                              );
                              return Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(
                                  DateFormat('M/d').format(date),
                                  style: const TextStyle(fontSize: 10),
                                ),
                              );
                            },
                          ),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(
                        show: true,
                        border: Border(
                          bottom: BorderSide(color: Colors.grey[300]!),
                          left: BorderSide(color: Colors.grey[300]!),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: Colors.blue,
                          barWidth: 3,
                          isStrokeCapRound: true,
                          dotData: FlDotData(
                            show: true,
                            getDotPainter: (spot, percent, barData, index) {
                              return FlDotCirclePainter(
                                radius: 4,
                                color: Colors.blue,
                                strokeWidth: 2,
                                strokeColor: Colors.white,
                              );
                            },
                          ),
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.blue.withOpacity(0.1),
                          ),
                        ),
                      ],
                      minY: 0,
                    ),
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stack) => Center(
                  child: Text('Error loading XP data: $error'),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildStats(xpEventsAsync),
          ],
        ),
      ),
    );
  }

  Widget _buildStats(AsyncValue<List<XpEventModel>> xpEventsAsync) {
    return xpEventsAsync.when(
      data: (events) {
        final totalXp = events.fold<int>(0, (sum, event) => sum + event.xpAmount);
        final avgXpPerDay = events.isEmpty ? 0 : (totalXp / days).round();
        final maxDayXp = _getMaxDayXp(events);

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _StatCard(
              label: 'Total XP',
              value: totalXp.toString(),
              icon: Icons.star,
              color: Colors.amber,
            ),
            _StatCard(
              label: 'Avg/Day',
              value: avgXpPerDay.toString(),
              icon: Icons.show_chart,
              color: Colors.blue,
            ),
            _StatCard(
              label: 'Best Day',
              value: maxDayXp.toString(),
              icon: Icons.trending_up,
              color: Colors.green,
            ),
          ],
        );
      },
      loading: () => const SizedBox(),
      error: (_, __) => const SizedBox(),
    );
  }

  Map<String, int> _aggregateByDay(List<XpEventModel> events) {
    final Map<String, int> dailyXp = {};

    for (final event in events) {
      final dateKey = DateFormat('yyyy-MM-dd').format(event.createdAt);
      dailyXp[dateKey] = (dailyXp[dateKey] ?? 0) + event.xpAmount;
    }

    return dailyXp;
  }

  List<FlSpot> _createSpots(Map<String, int> dailyXp) {
    final spots = <FlSpot>[];
    final now = DateTime.now();

    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: days - i - 1));
      final dateKey = DateFormat('yyyy-MM-dd').format(date);
      final xp = dailyXp[dateKey] ?? 0;
      spots.add(FlSpot(i.toDouble(), xp.toDouble()));
    }

    return spots;
  }

  int _getMaxDayXp(List<XpEventModel> events) {
    final dailyXp = _aggregateByDay(events);
    return dailyXp.values.isEmpty ? 0 : dailyXp.values.reduce((a, b) => a > b ? a : b);
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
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
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}
