import 'package:device_calendar/device_calendar.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../data/models/task_model.dart';
import '../../core/logger/app_logger.dart';

class CalendarService {
  CalendarService._();
  static final CalendarService instance = CalendarService._();

  final DeviceCalendarPlugin _plugin = DeviceCalendarPlugin();

  Future<String?> addTaskToCalendar(TaskModel task) async {
    try {
      final status = await Permission.calendar.request();
      if (!status.isGranted) return null;

      final calendarsResult = await _plugin.retrieveCalendars();
      if (!calendarsResult.isSuccess || calendarsResult.data!.isEmpty)
        return null;

      final writableCalendars = calendarsResult.data!
          .where((c) => c.isReadOnly == false)
          .toList();
      if (writableCalendars.isEmpty) return null;

      final calendar = writableCalendars.first;
      final start = task.dueDate != null
          ? (task.dueDate!.hour == 0 && task.dueDate!.minute == 0
                ? DateTime(
                    task.dueDate!.year,
                    task.dueDate!.month,
                    task.dueDate!.day,
                    9,
                    0,
                  )
                : task.dueDate!)
          : DateTime.now().add(const Duration(hours: 1));
      final end = start.add(const Duration(hours: 1));

      final event = Event(
        calendar.id,
        title: task.title,
        description: task.description.isNotEmpty ? task.description : null,
        start: TZDateTime.from(start, local),
        end: TZDateTime.from(end, local),
      );

      final result = await _plugin.createOrUpdateEvent(event);
      if (result != null && result.isSuccess) {
        AppLogger.info('Takvime eklendi: ${task.title}', tag: 'CALENDAR');
        return '${calendar.id}_${result.data}'; // calendarId_eventId formatı
      }
      return null;
    } catch (e) {
      AppLogger.error('Takvim hatası: $e', tag: 'CALENDAR');
      return null;
    }
  }

  Future<bool> deleteTaskFromCalendar(String calendarEventId) async {
    try {
      final parts = calendarEventId.split('_');
      if (parts.length < 2) return false;
      final calendarId = parts[0];
      final eventId = parts.sublist(1).join('_');
      final result = await _plugin.deleteEvent(calendarId, eventId);
      if (result != null && result.isSuccess) {
        AppLogger.info('Takvimden silindi', tag: 'CALENDAR');
        return true;
      }
      return false;
    } catch (e) {
      AppLogger.error('Takvimden silinemedi: $e', tag: 'CALENDAR');
      return false;
    }
  }
}
