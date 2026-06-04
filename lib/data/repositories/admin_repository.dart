import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_log_model.dart';
import '../models/user_model.dart';
import '../../core/logger/app_logger.dart';
import '../../core/constants/app_constants.dart';

class AdminRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<AppLogModel>> getLogs({String? level, int limit = 100}) async {
    try {
      List<Map<String, dynamic>> data;
      if (level != null) {
        data = await _supabase
            .from(AppConstants.logsTable)
            .select()
            .eq('level', level)
            .order('created_at', ascending: false)
            .limit(limit);
      } else {
        data = await _supabase
            .from(AppConstants.logsTable)
            .select()
            .order('created_at', ascending: false)
            .limit(limit);
      }
      return data.map((e) => AppLogModel.fromJson(e)).toList();
    } catch (e) {
      AppLogger.error('Loglar alınamadı: $e', tag: 'ADMIN');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    try {
      final usersData = await _supabase
          .from(AppConstants.usersTable)
          .select('id, created_at');
      final today = DateTime.now();
      final todayStart = DateTime(today.year, today.month, today.day);
      final tasksToday = await _supabase
          .from(AppConstants.tasksTable)
          .select('id')
          .gte('created_at', todayStart.toIso8601String());
      final errorLogs = await _supabase
          .from(AppConstants.logsTable)
          .select('id')
          .eq('level', 'ERROR');
      AppLogger.info('Dashboard istatistikleri alındı', tag: 'ADMIN');
      return {
        'total_users': (usersData as List).length,
        'tasks_today': (tasksToday as List).length,
        'error_logs': (errorLogs as List).length,
      };
    } catch (e) {
      AppLogger.error('Dashboard istatistikleri alınamadı: $e', tag: 'ADMIN');
      return {'total_users': 0, 'tasks_today': 0, 'error_logs': 0};
    }
  }

  Future<List<UserModel>> getAllUsers() async {
    try {
      final data = await _supabase
          .from(AppConstants.usersTable)
          .select()
          .order('created_at', ascending: false);
      return (data as List).map((e) => UserModel.fromJson(e)).toList();
    } catch (e) {
      AppLogger.error('Kullanıcılar alınamadı: $e', tag: 'ADMIN');
      rethrow;
    }
  }
}
