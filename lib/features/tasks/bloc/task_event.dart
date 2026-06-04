import '../../../data/models/task_model.dart';

abstract class TaskEvent {}

class TaskLoadRequested extends TaskEvent {
  final String userId;
  TaskLoadRequested({required this.userId});
}

class TaskSortByDateThenPriority extends TaskEvent {}

class TaskSortByPriorityThenDate extends TaskEvent {}

class TaskCreateRequested extends TaskEvent {
  final String userId;
  final String title;
  final String description;
  final String priority;
  final DateTime? dueDate;
  final bool hasAlarm;
  final bool addToCalendar;
  final String? location;

  TaskCreateRequested({
    required this.userId,
    required this.title,
    required this.description,
    required this.priority,
    this.dueDate,
    this.hasAlarm = false,
    this.addToCalendar = false,
    this.location,
  });
}

class TaskCompleteRequested extends TaskEvent {
  final String taskId;
  TaskCompleteRequested({required this.taskId});
}

class TaskDeleteRequested extends TaskEvent {
  final String taskId;
  TaskDeleteRequested({required this.taskId});
}

class TaskSortByPriorityRequested extends TaskEvent {}

class TaskFilterChanged extends TaskEvent {
  final String filter;
  TaskFilterChanged({required this.filter});
}
