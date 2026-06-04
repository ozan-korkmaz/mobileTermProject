import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../../data/models/weather_model.dart';
import '../../../features/auth/bloc/auth_bloc.dart';
import '../../../features/auth/bloc/auth_state.dart';
import '../../../features/habits/bloc/habit_bloc.dart';
import '../../../features/habits/bloc/habit_event.dart';
import '../../../features/habits/bloc/habit_state.dart';
import '../../../features/tasks/bloc/task_bloc.dart';
import '../../../features/tasks/bloc/task_event.dart';
import '../../../features/tasks/bloc/task_state.dart';
import '../../../shared/services/weather_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  WeatherModel? _weather;

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadWeather();
  }

  void _loadData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthAuthenticated) {
      context.read<HabitBloc>().add(
        HabitLoadRequested(userId: authState.user.id),
      );
      context.read<TaskBloc>().add(
        TaskLoadRequested(userId: authState.user.id),
      );
    }
  }

  Future<void> _loadWeather() async {
    final weather = await WeatherService.instance.getWeatherByCity('Manisa');
    if (mounted) setState(() => _weather = weather);
  }

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthBloc>().state;
    final userName = authState is AuthAuthenticated
        ? authState.user.fullName.split(' ').first
        : 'Kullanıcı';

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            _loadData();
            await _loadWeather();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(userName),
                const SizedBox(height: 20),
                if (_weather != null) _buildWeatherCard(),
                const SizedBox(height: 20),
                _buildSummaryCards(),
                const SizedBox(height: 20),
                _buildTodayHabits(),
                const SizedBox(height: 20),
                _buildUpcomingTasks(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(String userName) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Merhaba, $userName 👋',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ).animate().fadeIn(duration: 400.ms).slideX(begin: -0.2),
        Text(
          AppDateUtils.formatDate(DateTime.now()),
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
      ],
    );
  }

  Widget _buildWeatherCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF667EEA), Color(0xFF764BA2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Image.network(
            _weather!.iconUrl,
            width: 56,
            height: 56,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.cloud, color: Colors.white, size: 40),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _weather!.cityName,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                Text(
                  _weather!.temperatureText,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  _weather!.description,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '💧 ${_weather!.humidity}%',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              Text(
                '💨 ${_weather!.windSpeed.toStringAsFixed(1)} m/s',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 500.ms).slideY(begin: 0.1);
  }

  Widget _buildSummaryCards() {
    return Row(
      children: [
        Expanded(
          child: BlocBuilder<HabitBloc, HabitState>(
            builder: (context, state) {
              final streak = state is HabitLoaded ? state.totalStreak : 0;
              final completed = state is HabitLoaded ? state.completedToday : 0;
              return _SummaryCard(
                title: 'Zincirler',
                value: '$streak',
                subtitle: 'Bugün $completed tamamlandı',
                icon: Icons.link,
                color: AppTheme.chainActive,
              );
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: BlocBuilder<TaskBloc, TaskState>(
            builder: (context, state) {
              final pending = state is TaskLoaded ? state.pendingCount : 0;
              final overdue = state is TaskLoaded ? state.overdueCount : 0;
              return _SummaryCard(
                title: 'Görevler',
                value: '$pending',
                subtitle: '$overdue geciken var',
                icon: Icons.task_alt,
                color: overdue > 0
                    ? AppTheme.errorColor
                    : AppTheme.primaryColor,
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTodayHabits() {
    return BlocBuilder<HabitBloc, HabitState>(
      builder: (context, state) {
        if (state is! HabitLoaded) return const SizedBox();
        final todayHabits = state.habits.take(3).toList();
        if (todayHabits.isEmpty) return const SizedBox();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Bugünkü Alışkanlıklar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...todayHabits.map(
              (habit) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: habit.isCompletedToday
                        ? AppTheme.chainActive.withOpacity(0.5)
                        : Colors.transparent,
                  ),
                ),
                child: Row(
                  children: [
                    Text(habit.emoji, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.title,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          Text(
                            '${habit.currentStreak} günlük zincir 🔥',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (habit.isCompletedToday)
                      const Icon(
                        Icons.check_circle,
                        color: AppTheme.chainActive,
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildUpcomingTasks() {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        if (state is! TaskLoaded) return const SizedBox();
        final upcoming = state.tasks
            .where((t) => !t.isCompleted)
            .take(3)
            .toList();
        if (upcoming.isEmpty) return const SizedBox();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Yaklaşan Görevler',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            ...upcoming.map(
              (task) => Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border(
                    left: BorderSide(
                      color: AppTheme.getPriorityColor(task.priority),
                      width: 4,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                          if (task.dueDate != null)
                            Text(
                              AppDateUtils.daysUntil(task.dueDate!),
                              style: TextStyle(
                                fontSize: 12,
                                color: task.isOverdue
                                    ? AppTheme.errorColor
                                    : Colors.grey[600],
                              ),
                            ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.getPriorityColor(
                          task.priority,
                        ).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task.priority,
                        style: TextStyle(
                          fontSize: 11,
                          color: AppTheme.getPriorityColor(task.priority),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: TextStyle(fontSize: 13, color: Colors.grey[600]),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            subtitle,
            style: TextStyle(fontSize: 11, color: Colors.grey[500]),
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).scale(begin: const Offset(0.95, 0.95));
  }
}
