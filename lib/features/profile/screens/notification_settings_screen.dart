import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/logger/app_logger.dart';
import '../../../shared/services/notification_service.dart';

class NotificationSettingsScreen extends StatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  State<NotificationSettingsScreen> createState() =>
      _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState
    extends State<NotificationSettingsScreen> {
  bool _habitReminders = true;
  bool _taskReminders = true;
  bool _overdueAlerts = true;
  bool _dailySummary = false;
  TimeOfDay _habitReminderTime = const TimeOfDay(hour: 20, minute: 0);
  TimeOfDay _dailySummaryTime = const TimeOfDay(hour: 9, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _habitReminders = prefs.getBool('notif_habit_reminders') ?? true;
      _taskReminders = prefs.getBool('notif_task_reminders') ?? true;
      _overdueAlerts = prefs.getBool('notif_overdue_alerts') ?? true;
      _dailySummary = prefs.getBool('notif_daily_summary') ?? false;
      _habitReminderTime = TimeOfDay(
        hour: prefs.getInt('notif_habit_hour') ?? 20,
        minute: prefs.getInt('notif_habit_minute') ?? 0,
      );
      _dailySummaryTime = TimeOfDay(
        hour: prefs.getInt('notif_summary_hour') ?? 9,
        minute: prefs.getInt('notif_summary_minute') ?? 0,
      );
    });
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _saveTimeSetting(
    String keyHour,
    String keyMinute,
    TimeOfDay time,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(keyHour, time.hour);
    await prefs.setInt(keyMinute, time.minute);
  }

  // Sadece alışkanlık hatırlatmasını güncelle
  Future<void> _applyHabitReminder(bool enabled) async {
    await NotificationService.instance.cancelNotification(9999);
    if (enabled) {
      final now = DateTime.now();
      final reminderTime = DateTime(
        now.year,
        now.month,
        now.day,
        _habitReminderTime.hour,
        _habitReminderTime.minute,
      );
      final scheduled = reminderTime.isBefore(now)
          ? reminderTime.add(const Duration(days: 1))
          : reminderTime;
      await NotificationService.instance.scheduleTaskNotification(
        id: 9999,
        title: '⛓️ Günlük Hatırlatma',
        body: 'Bugün alışkanlıklarını tamamladın mı?',
        scheduledDate: scheduled,
      );
      AppLogger.info(
        'Alışkanlık hatırlatması kuruldu: ${_formatTime(_habitReminderTime)}',
        tag: 'NOTIF_SETTINGS',
      );
    } else {
      AppLogger.info(
        'Alışkanlık hatırlatması kapatıldı',
        tag: 'NOTIF_SETTINGS',
      );
    }
  }

  // Sadece günlük özeti güncelle
  Future<void> _applyDailySummary(bool enabled) async {
    await NotificationService.instance.cancelNotification(9998);
    if (enabled) {
      final now = DateTime.now();
      final summaryTime = DateTime(
        now.year,
        now.month,
        now.day,
        _dailySummaryTime.hour,
        _dailySummaryTime.minute,
      );
      final scheduled = summaryTime.isBefore(now)
          ? summaryTime.add(const Duration(days: 1))
          : summaryTime;
      await NotificationService.instance.scheduleTaskNotification(
        id: 9998,
        title: '📊 Günlük Özet',
        body: 'Bugünkü ilerlемени görmek için aç!',
        scheduledDate: scheduled,
      );
      AppLogger.info(
        'Günlük özet kuruldu: ${_formatTime(_dailySummaryTime)}',
        tag: 'NOTIF_SETTINGS',
      );
    } else {
      AppLogger.info('Günlük özet kapatıldı', tag: 'NOTIF_SETTINGS');
    }
  }

  Future<void> _saveAndApply() async {
    await _applyHabitReminder(_habitReminders);
    await _applyDailySummary(_dailySummary);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Bildirim ayarları kaydedildi'),
          backgroundColor: AppTheme.chainActive,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _pickTime(
    TimeOfDay current,
    Function(TimeOfDay) onPicked,
  ) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(primary: AppTheme.primaryColor),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) onPicked(picked);
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Bildirim Ayarları'),
        actions: [
          TextButton(
            onPressed: _saveAndApply,
            child: const Text(
              'Kaydet',
              style: TextStyle(color: AppTheme.primaryColor),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildSectionTitle('Alışkanlık Bildirimleri'),
          _buildSwitchTile(
            title: 'Günlük Hatırlatma',
            subtitle: 'Her gün alışkanlıklarını tamamlamanı hatırlat',
            icon: Icons.link,
            value: _habitReminders,
            onChanged: (v) async {
              setState(() => _habitReminders = v);
              await _saveSetting('notif_habit_reminders', v);
              await _applyHabitReminder(v);
            },
          ),
          if (_habitReminders)
            _buildTimeTile(
              title: 'Hatırlatma Saati',
              time: _habitReminderTime,
              onTap: () => _pickTime(_habitReminderTime, (t) async {
                setState(() => _habitReminderTime = t);
                await _saveTimeSetting(
                  'notif_habit_hour',
                  'notif_habit_minute',
                  t,
                );
                await _applyHabitReminder(true);
              }),
            ),
          const SizedBox(height: 16),
          _buildSectionTitle('Görev Bildirimleri'),
          _buildSwitchTile(
            title: 'Görev Hatırlatması',
            subtitle: 'Görev bitiş tarihinden 1 saat önce bildirim gönder',
            icon: Icons.task_outlined,
            value: _taskReminders,
            onChanged: (v) async {
              setState(() => _taskReminders = v);
              await _saveSetting('notif_task_reminders', v);
              AppLogger.info(
                'Görev hatırlatması ${v ? 'açıldı' : 'kapatıldı'}',
                tag: 'NOTIF_SETTINGS',
              );
            },
          ),
          _buildSwitchTile(
            title: 'Geciken Görev Uyarısı',
            subtitle: 'Tarih geçen görevler için uyarı gönder',
            icon: Icons.warning_amber_outlined,
            value: _overdueAlerts,
            onChanged: (v) async {
              setState(() => _overdueAlerts = v);
              await _saveSetting('notif_overdue_alerts', v);
              AppLogger.info(
                'Geciken görev uyarısı ${v ? 'açıldı' : 'kapatıldı'}',
                tag: 'NOTIF_SETTINGS',
              );
            },
          ),
          const SizedBox(height: 16),
          _buildSectionTitle('Günlük Özet'),
          _buildSwitchTile(
            title: 'Günlük Özet Bildirimi',
            subtitle: 'Her gün seçilen saatte günlük özetini gönder',
            icon: Icons.summarize_outlined,
            value: _dailySummary,
            onChanged: (v) async {
              setState(() => _dailySummary = v);
              await _saveSetting('notif_daily_summary', v);
              await _applyDailySummary(v);
            },
          ),
          if (_dailySummary)
            _buildTimeTile(
              title: 'Özet Saati',
              time: _dailySummaryTime,
              onTap: () => _pickTime(_dailySummaryTime, (t) async {
                setState(() => _dailySummaryTime = t);
                await _saveTimeSetting(
                  'notif_summary_hour',
                  'notif_summary_minute',
                  t,
                );
                await _applyDailySummary(true);
              }),
            ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline,
                  color: AppTheme.primaryColor,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Bildirimlerin çalışması için cihaz bildirim izninin açık olması gerekir.',
                    style: TextStyle(fontSize: 12, color: Colors.grey[400]),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppTheme.primaryColor,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return Material(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        child: SwitchListTile(
          value: value,
          onChanged: onChanged,
          activeColor: AppTheme.primaryColor,
          secondary: Icon(icon, color: AppTheme.primaryColor, size: 22),
          title: Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          subtitle: Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey[500]),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildTimeTile({
    required String title,
    required TimeOfDay time,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Theme.of(context).cardTheme.color,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              const Icon(Icons.access_time, color: AppTheme.primaryColor),
              const SizedBox(width: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  _formatTime(time),
                  style: const TextStyle(
                    color: AppTheme.primaryColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
