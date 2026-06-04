import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/constants/app_constants.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../bloc/habit_bloc.dart';
import '../bloc/habit_event.dart';
import '../bloc/habit_state.dart';
import '../widgets/chain_widget.dart';
import '../widgets/add_habit_sheet.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alışkanlıklarım'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddHabit(context),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(context),
          Expanded(child: _buildHabitList(context)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddHabit(context),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Alışkanlık Ekle',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  void _showAddHabit(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<HabitBloc>(),
        child: const AddHabitSheet(),
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    final filters = ['Tümü', 'Bırakmak İstiyorum', 'Edinmek İstiyorum'];
    return BlocBuilder<HabitBloc, HabitState>(
      builder: (context, state) {
        final active = state is HabitLoaded ? state.activeFilter : 'Tümü';
        return SizedBox(
          height: 48,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filters.length,
            itemBuilder: (context, i) {
              final selected = active == filters[i];
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(filters[i]),
                  selected: selected,
                  onSelected: (_) => context.read<HabitBloc>().add(
                    HabitFilterChanged(filter: filters[i]),
                  ),
                  backgroundColor: Theme.of(context).cardTheme.color,
                  selectedColor: AppTheme.primaryColor.withOpacity(0.15),
                  labelStyle: TextStyle(
                    color: selected ? AppTheme.primaryColor : Colors.grey[600],
                    fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  ),
                  checkmarkColor: AppTheme.primaryColor,
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildHabitList(BuildContext context) {
    return BlocBuilder<HabitBloc, HabitState>(
      builder: (context, state) {
        if (state is HabitLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is HabitError) {
          return Center(child: Text(state.message));
        }
        if (state is HabitLoaded) {
          if (state.filteredHabits.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.filteredHabits.length,
            itemBuilder: (context, i) {
              final habit = state.filteredHabits[i];
              return _HabitCard(
                habit: habit,
                onComplete: () {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthAuthenticated) {
                    context.read<HabitBloc>().add(
                      HabitCompleteRequested(
                        habitId: habit.id,
                        userId: authState.user.id,
                      ),
                    );
                  }
                },
                onDelete: () {
                  context.read<HabitBloc>().add(
                    HabitDeleteRequested(habitId: habit.id),
                  );
                },
              ).animate().fadeIn(delay: Duration(milliseconds: i * 80));
            },
          );
        }
        return _buildEmptyState();
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('⛓️', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'Henüz alışkanlık yok',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'İlk alışkanlığını ekleyerek\nzincirini oluşturmaya başla!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class _HabitCard extends StatelessWidget {
  final dynamic habit;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  const _HabitCard({
    required this.habit,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final isCompleted = habit.isCompletedToday;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(habit.emoji, style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        habit.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (habit.description.isNotEmpty)
                        Text(
                          habit.description,
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey[600],
                          ),
                        ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text('Sil'),
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'delete') {
                      showDialog(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Alışkanlığı Sil'),
                          content: Text(
                            '"${habit.title}" alışkanlığını silmek istediğine emin misin? Tüm zincir verileri de silinecek.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx),
                              child: const Text('İptal'),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                Navigator.pop(ctx);
                                onDelete();
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.red,
                              ),
                              child: const Text('Sil'),
                            ),
                          ],
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            ChainWidget(
              streak: habit.currentStreak,
              targetDays: habit.targetDays,
              completedDates: habit.completedDates,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.local_fire_department,
                      color: Colors.orange,
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${habit.currentStreak} günlük zincir',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                ElevatedButton(
                  onPressed: isCompleted ? null : onComplete,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isCompleted
                        ? AppTheme.chainActive
                        : AppTheme.primaryColor,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    isCompleted ? '✓ Tamamlandı' : 'Tamamla',
                    style: const TextStyle(fontSize: 13, color: Colors.white),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
