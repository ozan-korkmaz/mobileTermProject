import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../habits/bloc/habit_bloc.dart';
import '../../habits/bloc/habit_state.dart';
import '../../tasks/bloc/task_bloc.dart';
import '../../tasks/bloc/task_state.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('İstatistikler')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHabitStats(context),
            const SizedBox(height: 24),
            _buildTaskStats(context),
            const SizedBox(height: 24),
            _buildWeeklyChart(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHabitStats(BuildContext context) {
    return BlocBuilder<HabitBloc, HabitState>(
      builder: (context, state) {
        if (state is! HabitLoaded) {
          return const Center(child: CircularProgressIndicator());
        }
        final total = state.habits.length;
        final completed = state.completedToday;
        final totalStreak = state.totalStreak;
        final longest = state.habits.isEmpty
            ? 0
            : state.habits
                  .map((h) => h.longestStreak)
                  .reduce((a, b) => a > b ? a : b);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Alışkanlık İstatistikleri',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _StatCard(
                  label: 'Toplam',
                  value: '$total',
                  icon: Icons.list_alt,
                  color: AppTheme.primaryColor,
                ),
                _StatCard(
                  label: 'Bugün Tamam',
                  value: '$completed',
                  icon: Icons.check_circle_outline,
                  color: AppTheme.chainActive,
                ),
                _StatCard(
                  label: 'Toplam Zincir',
                  value: '$totalStreak',
                  icon: Icons.link,
                  color: AppTheme.chainGold,
                ),
                _StatCard(
                  label: 'En Uzun Zincir',
                  value: '$longest gün',
                  icon: Icons.emoji_events_outlined,
                  color: AppTheme.accentColor,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTaskStats(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        if (state is! TaskLoaded) return const SizedBox();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Görev İstatistikleri',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _StatCard(
                  label: 'Toplam Görev',
                  value: '${state.tasks.length}',
                  icon: Icons.task,
                  color: AppTheme.primaryColor,
                ),
                _StatCard(
                  label: 'Tamamlanan',
                  value: '${state.completedCount}',
                  icon: Icons.done_all,
                  color: AppTheme.chainActive,
                ),
                _StatCard(
                  label: 'Bekleyen',
                  value: '${state.pendingCount}',
                  icon: Icons.pending_outlined,
                  color: AppTheme.warningColor,
                ),
                _StatCard(
                  label: 'Geciken',
                  value: '${state.overdueCount}',
                  icon: Icons.warning_amber_outlined,
                  color: AppTheme.errorColor,
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildWeeklyChart(BuildContext context) {
    return BlocBuilder<HabitBloc, HabitState>(
      builder: (context, state) {
        if (state is! HabitLoaded || state.habits.isEmpty) {
          return const SizedBox();
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Haftalık Tamamlama',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Container(
              height: 200,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: state.habits.length.toDouble(),
                  barGroups: List.generate(7, (i) {
                    final day = DateTime.now().subtract(Duration(days: 6 - i));
                    final count = state.habits
                        .where(
                          (h) => h.completedDates.any(
                            (d) =>
                                d.year == day.year &&
                                d.month == day.month &&
                                d.day == day.day,
                          ),
                        )
                        .length;
                    return BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: count.toDouble(),
                          color: AppTheme.primaryColor,
                          width: 16,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }),
                  titlesData: FlTitlesData(
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          const days = [
                            'Pzt',
                            'Sal',
                            'Çar',
                            'Per',
                            'Cum',
                            'Cmt',
                            'Paz',
                          ];
                          final day = DateTime.now().subtract(
                            Duration(days: 6 - value.toInt()),
                          );
                          return Text(
                            days[day.weekday - 1],
                            style: const TextStyle(fontSize: 11),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ],
        );
      },
    );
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
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 22),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
              Text(
                label,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
