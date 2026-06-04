import '../../../data/models/task_model.dart';

abstract class TaskState {}

class TaskInitial extends TaskState {}

class TaskLoading extends TaskState {}

class TaskLoaded extends TaskState {
  final List<TaskModel> tasks;
  final List<TaskModel> filteredTasks;
  final String activeFilter;
  final bool sortedByPriority;

  TaskLoaded({
    required this.tasks,
    required this.filteredTasks,
    this.activeFilter = 'Tümü',
    this.sortedByPriority = false,
  });

  int get completedCount => tasks.where((t) => t.isCompleted).length;
  int get pendingCount => tasks.where((t) => !t.isCompleted).length;
  int get overdueCount => tasks.where((t) => t.isOverdue).length;
}

class TaskError extends TaskState {
  final String message;
  TaskError({required this.message});
}
