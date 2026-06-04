import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../../core/constants/app_constants.dart';
import '../../core/logger/app_logger.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void> initialize() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));

    const androidSettings = AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: (details) {
        AppLogger.info(
          'Bildirime tıklandı: ${details.payload}',
          tag: 'NOTIFICATION',
        );
      },
    );
    AppLogger.info('Bildirim servisi başlatıldı', tag: 'NOTIFICATION');
  }

  Future<void> showInstantNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      AppConstants.notifChannelId,
      AppConstants.notifChannelName,
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      title,
      body,
      details,
      payload: payload,
    );
    AppLogger.info('Anlık bildirim gönderildi: $title', tag: 'NOTIFICATION');
  }

  Future<void> scheduleTaskNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      AppConstants.notifChannelId,
      AppConstants.notifChannelName,
      importance: Importance.high,
      priority: Priority.high,
    );
    const details = NotificationDetails(android: androidDetails);
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      tz.TZDateTime.from(scheduledDate, tz.local),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      payload: payload,
    );
    AppLogger.info('Zamanlanmış bildirim kuruldu: $title', tag: 'NOTIFICATION');
  }

  Future<void> cancelNotification(int id) async {
    await _plugin.cancel(id);
    AppLogger.info('Bildirim iptal edildi: $id', tag: 'NOTIFICATION');
  }

  Future<void> cancelAllNotifications() async {
    await _plugin.cancelAll();
    AppLogger.info('Tüm bildirimler iptal edildi', tag: 'NOTIFICATION');
  }

  Future<void> scheduleHabitReminder({
    required String habitId,
    required String habitTitle,
  }) async {
    final now = DateTime.now();
    final reminderTime = DateTime(now.year, now.month, now.day, 20, 0);
    final scheduled = reminderTime.isBefore(now)
        ? reminderTime.add(const Duration(days: 1))
        : reminderTime;
    await scheduleTaskNotification(
      id: habitId.hashCode,
      title: '⛓️ Zinciri kırma!',
      body: '"$habitTitle" alışkanlığını bugün tamamladın mı?',
      scheduledDate: scheduled,
      payload: 'habit_$habitId',
    );
  }
}
