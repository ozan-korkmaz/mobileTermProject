import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/task_model.dart';
import '../../core/logger/app_logger.dart';
import '../../core/constants/app_constants.dart';

class TaskRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<TaskModel>> getTasks(String userId) async {
    try {
      final data = await _supabase
          .from(AppConstants.tasksTable)
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      final tasks = (data as List).map((e) => TaskModel.fromJson(e)).toList();
      AppLogger.info('${tasks.length} görev yüklendi', tag: 'TASK');
      return tasks;
    } catch (e) {
      AppLogger.error('Görevler alınamadı: $e', tag: 'TASK');
      rethrow;
    }
  }

  Future<void> updateCalendarEventId(String taskId, String eventId) async {
    try {
      await _supabase
          .from(AppConstants.tasksTable)
          .update({'calendar_event_id': eventId})
          .eq('id', taskId);
      AppLogger.info('Takvim event ID güncellendi: $taskId', tag: 'TASK');
    } catch (e) {
      AppLogger.error('Takvim event ID güncellenemedi: $e', tag: 'TASK');
    }
  }

  Future<TaskModel> createTask({
    required String userId,
    required String title,
    required String description,
    required String priority,
    DateTime? dueDate,
    bool hasAlarm = false,
    bool addedToCalendar = false,
    String? location,
    double? latitude,
    double? longitude,
  }) async {
    try {
      final data = await _supabase
          .from(AppConstants.tasksTable)
          .insert({
            'user_id': userId,
            'title': title,
            'description': description,
            'priority': priority,
            'due_date': dueDate?.toIso8601String(),
            'is_completed': false,
            'has_alarm': hasAlarm,
            'added_to_calendar': addedToCalendar,
            'location': location,
            'latitude': latitude,
            'longitude': longitude,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();
      AppLogger.info('Görev oluşturuldu: $title', tag: 'TASK');
      return TaskModel.fromJson(data);
    } catch (e) {
      AppLogger.error('Görev oluşturulamadı: $e', tag: 'TASK');
      rethrow;
    }
  }

  Future<void> completeTask(String taskId) async {
    try {
      await _supabase
          .from(AppConstants.tasksTable)
          .update({
            'is_completed': true,
            'completed_at': DateTime.now().toIso8601String(),
          })
          .eq('id', taskId);
      AppLogger.info('Görev tamamlandı: $taskId', tag: 'TASK');
    } catch (e) {
      AppLogger.error('Görev tamamlanamadı: $e', tag: 'TASK');
      rethrow;
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _supabase.from(AppConstants.tasksTable).delete().eq('id', taskId);
      AppLogger.info('Görev silindi: $taskId', tag: 'TASK');
    } catch (e) {
      AppLogger.error('Görev silinemedi: $e', tag: 'TASK');
      rethrow;
    }
  }

  Future<void> updateTask(TaskModel task) async {
    try {
      await _supabase
          .from(AppConstants.tasksTable)
          .update(task.toJson())
          .eq('id', task.id);
      AppLogger.info('Görev güncellendi: ${task.id}', tag: 'TASK');
    } catch (e) {
      AppLogger.error('Görev güncellenemedi: $e', tag: 'TASK');
      rethrow;
    }
  }

  Future<List<TaskModel>> getTasksByPriority(String userId) async {
    try {
      final tasks = await getTasks(userId);
      tasks.sort((a, b) => b.priorityOrder.compareTo(a.priorityOrder));
      return tasks;
    } catch (e) {
      AppLogger.error('Görevler sıralanamadı: $e', tag: 'TASK');
      rethrow;
    }
  }

  Future<Map<String, int>> getTaskStats(String userId) async {
    try {
      final tasks = await getTasks(userId);
      return {
        'total': tasks.length,
        'completed': tasks.where((t) => t.isCompleted).length,
        'pending': tasks.where((t) => !t.isCompleted).length,
        'overdue': tasks.where((t) => t.isOverdue).length,
      };
    } catch (e) {
      AppLogger.error('İstatistikler alınamadı: $e', tag: 'TASK');
      return {'total': 0, 'completed': 0, 'pending': 0, 'overdue': 0};
    }
  }
}
