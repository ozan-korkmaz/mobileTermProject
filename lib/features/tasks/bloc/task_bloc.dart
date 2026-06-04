import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../data/models/task_model.dart';
import '../../../core/logger/app_logger.dart';
import '../../../shared/services/notification_service.dart';
import '../../../shared/services/calendar_service.dart';
import 'task_event.dart';
import 'task_state.dart';

class TaskBloc extends Bloc<TaskEvent, TaskState> {
  final TaskRepository _taskRepository;

  TaskBloc({required TaskRepository taskRepository})
    : _taskRepository = taskRepository,
      super(TaskInitial()) {
    on<TaskLoadRequested>(_onLoadRequested);
    on<TaskCreateRequested>(_onCreateRequested);
    on<TaskCompleteRequested>(_onCompleteRequested);
    on<TaskDeleteRequested>(_onDeleteRequested);
    on<TaskSortByPriorityRequested>(_onSortByPriority);
    on<TaskSortByDateThenPriority>(_onSortByDateThenPriority);
    on<TaskSortByPriorityThenDate>(_onSortByPriorityThenDate);
    on<TaskFilterChanged>(_onFilterChanged);
  }

  void _onSortByDateThenPriority(
    TaskSortByDateThenPriority event,
    Emitter<TaskState> emit,
  ) {
    final sorted = List<TaskModel>.from(_allTasks)
      ..sort((a, b) {
        if (a.dueDate == null && b.dueDate == null) {
          return b.priorityOrder.compareTo(a.priorityOrder);
        }
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        final dateCompare = a.dueDate!.compareTo(b.dueDate!);
        if (dateCompare != 0) return dateCompare;
        return b.priorityOrder.compareTo(a.priorityOrder);
      });
    emit(
      TaskLoaded(
        tasks: _allTasks,
        filteredTasks: sorted,
        sortedByPriority: false,
      ),
    );
  }

  void _onSortByPriorityThenDate(
    TaskSortByPriorityThenDate event,
    Emitter<TaskState> emit,
  ) {
    final sorted = List<TaskModel>.from(_allTasks)
      ..sort((a, b) {
        final priorityCompare = b.priorityOrder.compareTo(a.priorityOrder);
        if (priorityCompare != 0) return priorityCompare;
        if (a.dueDate == null && b.dueDate == null) return 0;
        if (a.dueDate == null) return 1;
        if (b.dueDate == null) return -1;
        return a.dueDate!.compareTo(b.dueDate!);
      });
    emit(
      TaskLoaded(
        tasks: _allTasks,
        filteredTasks: sorted,
        sortedByPriority: true,
      ),
    );
  }

  List<TaskModel> _allTasks = [];

  Future<void> _onLoadRequested(
    TaskLoadRequested event,
    Emitter<TaskState> emit,
  ) async {
    emit(TaskLoading());
    try {
      _allTasks = await _taskRepository.getTasks(event.userId);
      emit(TaskLoaded(tasks: _allTasks, filteredTasks: _allTasks));
    } catch (e) {
      AppLogger.error('Görev yükleme hatası: $e', tag: 'TASK_BLOC');
      emit(TaskError(message: 'Görevler yüklenemedi'));
    }
  }

  Future<void> _onCreateRequested(
    TaskCreateRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final task = await _taskRepository.createTask(
        userId: event.userId,
        title: event.title,
        description: event.description,
        priority: event.priority,
        dueDate: event.dueDate,
        hasAlarm: event.hasAlarm,
        addedToCalendar: event.addToCalendar,
        location: event.location,
      );
      _allTasks = [task, ..._allTasks];

      // Alarm kur — sadece saat seçilmişse
      if (event.hasAlarm && event.dueDate != null) {
        final due = event.dueDate!;
        AppLogger.info(
          'Alarm kontrol: hasAlarm=${event.hasAlarm}, hour=${due.hour}, minute=${due.minute}',
          tag: 'TASK_BLOC',
        );
        final hasTime = due.hour != 0 || due.minute != 0;
        if (hasTime) {
          final notifTime = due.subtract(const Duration(hours: 1));
          if (notifTime.isAfter(DateTime.now())) {
            await NotificationService.instance.scheduleTaskNotification(
              id: task.id.hashCode,
              title: '📋 Görev Hatırlatması',
              body: '"${task.title}" görevi 1 saat içinde bitiyor!',
              scheduledDate: notifTime,
              payload: 'task_${task.id}',
            );
          }
        }
      }

      // Takvime ekle
      if (event.addToCalendar) {
        final eventId = await CalendarService.instance.addTaskToCalendar(task);
        if (eventId != null) {
          await _taskRepository.updateCalendarEventId(task.id, eventId);
          final index = _allTasks.indexWhere((t) => t.id == task.id);
          if (index != -1) {
            _allTasks[index] = _allTasks[index].copyWith(
              calendarEventId: eventId,
            );
          }
        }
      }

      emit(TaskLoaded(tasks: _allTasks, filteredTasks: _allTasks));
    } catch (e) {
      AppLogger.error('Görev oluşturma hatası: $e', tag: 'TASK_BLOC');
      emit(TaskError(message: 'Görev oluşturulamadı'));
    }
  }

  Future<void> _onCompleteRequested(
    TaskCompleteRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      await _taskRepository.completeTask(event.taskId);
      final index = _allTasks.indexWhere((t) => t.id == event.taskId);
      if (index != -1) {
        _allTasks[index] = _allTasks[index].copyWith(
          isCompleted: true,
          completedAt: DateTime.now(),
        );

        // Takvimde başlığa ✓ ekle
        final task = _allTasks[index];
        if (task.calendarEventId != null) {
          final updatedTask = task.copyWith(title: '✓ ${task.title}');
          await CalendarService.instance.addTaskToCalendar(updatedTask);
        }
      }
      await NotificationService.instance.cancelNotification(
        event.taskId.hashCode,
      );
      emit(TaskLoaded(tasks: _allTasks, filteredTasks: _allTasks));
    } catch (e) {
      AppLogger.error('Görev tamamlama hatası: $e', tag: 'TASK_BLOC');
      emit(TaskError(message: 'Görev tamamlanamadı'));
    }
  }

  Future<void> _onDeleteRequested(
    TaskDeleteRequested event,
    Emitter<TaskState> emit,
  ) async {
    try {
      final task = _allTasks.firstWhere((t) => t.id == event.taskId);

      // Takvimden sil
      if (task.calendarEventId != null) {
        await CalendarService.instance.deleteTaskFromCalendar(
          task.calendarEventId!,
        );
      }

      await _taskRepository.deleteTask(event.taskId);
      _allTasks.removeWhere((t) => t.id == event.taskId);
      await NotificationService.instance.cancelNotification(
        event.taskId.hashCode,
      );
      emit(TaskLoaded(tasks: _allTasks, filteredTasks: _allTasks));
    } catch (e) {
      AppLogger.error('Görev silme hatası: $e', tag: 'TASK_BLOC');
      emit(TaskError(message: 'Görev silinemedi'));
    }
  }

  void _onSortByPriority(
    TaskSortByPriorityRequested event,
    Emitter<TaskState> emit,
  ) {
    final sorted = List<TaskModel>.from(_allTasks)
      ..sort((a, b) => b.priorityOrder.compareTo(a.priorityOrder));
    emit(
      TaskLoaded(
        tasks: _allTasks,
        filteredTasks: sorted,
        sortedByPriority: true,
      ),
    );
  }

  void _onFilterChanged(TaskFilterChanged event, Emitter<TaskState> emit) {
    List<TaskModel> filtered;
    switch (event.filter) {
      case 'Tamamlanan':
        filtered = _allTasks.where((t) => t.isCompleted).toList();
        break;
      case 'Bekleyen':
        filtered = _allTasks.where((t) => !t.isCompleted).toList();
        break;
      case 'Geciken':
        filtered = _allTasks.where((t) => t.isOverdue).toList();
        break;
      default:
        filtered = _allTasks;
    }
    emit(
      TaskLoaded(
        tasks: _allTasks,
        filteredTasks: filtered,
        activeFilter: event.filter,
      ),
    );
  }
}
