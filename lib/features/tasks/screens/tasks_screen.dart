import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_utils.dart';
import '../../auth/bloc/auth_bloc.dart';
import '../../auth/bloc/auth_state.dart';
import '../bloc/task_bloc.dart';
import '../bloc/task_event.dart';
import '../bloc/task_state.dart';
import '../widgets/add_task_sheet.dart';

class TasksScreen extends StatelessWidget {
  const TasksScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Görevlerim'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (value) {
              if (value == 'date') {
                context.read<TaskBloc>().add(TaskSortByDateThenPriority());
              } else {
                context.read<TaskBloc>().add(TaskSortByPriorityThenDate());
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                value: 'date',
                child: Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 18),
                    SizedBox(width: 8),
                    Text('Önce Tarih → Önem'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'priority',
                child: Row(
                  children: [
                    Icon(Icons.priority_high, size: 18),
                    SizedBox(width: 8),
                    Text('Önce Önem → Tarih'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(context),
          _buildStatsBar(context),
          Expanded(child: _buildTaskList(context)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTask(context),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Görev Ekle', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _showAddTask(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<TaskBloc>(),
        child: const AddTaskSheet(),
      ),
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    final filters = ['Tümü', 'Bekleyen', 'Tamamlanan', 'Geciken'];
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        final active = state is TaskLoaded ? state.activeFilter : 'Tümü';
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
                  onSelected: (_) => context.read<TaskBloc>().add(
                    TaskFilterChanged(filter: filters[i]),
                  ),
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

  Widget _buildStatsBar(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        if (state is! TaskLoaded) return const SizedBox();
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              _StatChip(
                label: '${state.pendingCount} Bekleyen',
                color: AppTheme.warningColor,
              ),
              const SizedBox(width: 8),
              _StatChip(
                label: '${state.completedCount} Tamam',
                color: AppTheme.chainActive,
              ),
              const SizedBox(width: 8),
              if (state.overdueCount > 0)
                _StatChip(
                  label: '${state.overdueCount} Geciken',
                  color: AppTheme.errorColor,
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTaskList(BuildContext context) {
    return BlocBuilder<TaskBloc, TaskState>(
      builder: (context, state) {
        if (state is TaskLoading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state is TaskError) {
          return Center(child: Text(state.message));
        }
        if (state is TaskLoaded) {
          if (state.filteredTasks.isEmpty) {
            return _buildEmptyState();
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.filteredTasks.length,
            itemBuilder: (context, i) {
              final task = state.filteredTasks[i];
              return _TaskCard(
                task: task,
                onComplete: () => context.read<TaskBloc>().add(
                  TaskCompleteRequested(taskId: task.id),
                ),
                onDelete: () => context.read<TaskBloc>().add(
                  TaskDeleteRequested(taskId: task.id),
                ),
              ).animate().fadeIn(delay: Duration(milliseconds: i * 60));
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
          const Text('📋', style: TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          const Text(
            'Görev yok',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            'Yeni görev ekleyerek başla!',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final dynamic task;
  final VoidCallback onComplete;
  final VoidCallback onDelete;

  const _TaskCard({
    required this.task,
    required this.onComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final priorityColor = AppTheme.getPriorityColor(task.priority);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Container(
              width: 4,
              decoration: BoxDecoration(
                color: task.isCompleted ? Colors.grey[300] : priorityColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(16),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                              color: task.isCompleted ? Colors.grey : null,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: priorityColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            task.priority,
                            style: TextStyle(
                              fontSize: 11,
                              color: priorityColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (task.description.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        task.description,
                        style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        if (task.dueDate != null) ...[
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: task.isOverdue
                                ? AppTheme.errorColor
                                : Colors.grey[500],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            AppDateUtils.daysUntil(task.dueDate!),
                            style: TextStyle(
                              fontSize: 12,
                              color: task.isOverdue
                                  ? AppTheme.errorColor
                                  : Colors.grey[500],
                            ),
                          ),
                          const SizedBox(width: 12),
                        ],
                        if (task.hasAlarm)
                          Icon(Icons.alarm, size: 14, color: Colors.grey[400]),
                        if (task.addedToCalendar) ...[
                          const SizedBox(width: 4),
                          Icon(Icons.event, size: 14, color: Colors.grey[400]),
                        ],
                        const Spacer(),
                        if (!task.isCompleted)
                          TextButton(
                            onPressed: onComplete,
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: const Text('Tamamla'),
                          ),
                        IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 18,
                            color: Colors.red,
                          ),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Görevi Sil'),
                                content: Text(
                                  '"${task.title}" görevini silmek istediğine emin misin?',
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
                          },
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final Color color;

  const _StatChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
