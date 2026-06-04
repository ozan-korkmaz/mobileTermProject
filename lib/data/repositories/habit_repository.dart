import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/habit_model.dart';
import '../models/habit_log_model.dart';
import '../../core/logger/app_logger.dart';
import '../../core/constants/app_constants.dart';

class HabitRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<List<HabitModel>> getHabits(String userId) async {
    try {
      final data = await _supabase
          .from(AppConstants.habitsTable)
          .select()
          .eq('user_id', userId)
          .eq('is_active', true)
          .order('created_at', ascending: false);
      final habits = (data as List).map((e) => HabitModel.fromJson(e)).toList();
      // Her alışkanlık için tamamlanan günleri getir
      for (int i = 0; i < habits.length; i++) {
        final logs = await getHabitLogs(habits[i].id);
        final dates = logs.map((l) => l.completedAt).toList();
        habits[i] = habits[i].copyWith(completedDates: dates);
      }
      AppLogger.info('${habits.length} alışkanlık yüklendi', tag: 'HABIT');
      return habits;
    } catch (e) {
      AppLogger.error('Alışkanlıklar alınamadı: $e', tag: 'HABIT');
      rethrow;
    }
  }

  Future<HabitModel> createHabit({
    required String userId,
    required String title,
    required String description,
    required String category,
    required String type,
    required String emoji,
    required int targetDays,
  }) async {
    try {
      final data = await _supabase
          .from(AppConstants.habitsTable)
          .insert({
            'user_id': userId,
            'title': title,
            'description': description,
            'category': category,
            'target_days': targetDays,
            'type': type,
            'emoji': emoji,
            'current_streak': 0,
            'longest_streak': 0,
            'is_active': true,
            'created_at': DateTime.now().toIso8601String(),
          })
          .select()
          .single();
      AppLogger.info('Alışkanlık oluşturuldu: $title', tag: 'HABIT');
      return HabitModel.fromJson(data);
    } catch (e) {
      AppLogger.error('Alışkanlık oluşturulamadı: $e', tag: 'HABIT');
      rethrow;
    }
  }

  Future<void> completeHabit(String habitId, String userId) async {
    try {
      // Log ekle
      await _supabase.from(AppConstants.habitLogsTable).insert({
        'habit_id': habitId,
        'user_id': userId,
        'completed_at': DateTime.now().toIso8601String(),
      });
      // Streak güncelle
      final habit = await _supabase
          .from(AppConstants.habitsTable)
          .select()
          .eq('id', habitId)
          .single();
      final model = HabitModel.fromJson(habit);
      final newStreak = model.currentStreak + 1;
      final newLongest = newStreak > model.longestStreak
          ? newStreak
          : model.longestStreak;
      await _supabase
          .from(AppConstants.habitsTable)
          .update({
            'current_streak': newStreak,
            'longest_streak': newLongest,
            'last_completed_at': DateTime.now().toIso8601String(),
          })
          .eq('id', habitId);
      AppLogger.info('Alışkanlık tamamlandı: $habitId', tag: 'HABIT');
    } catch (e) {
      AppLogger.error('Alışkanlık tamamlanamadı: $e', tag: 'HABIT');
      rethrow;
    }
  }

  Future<void> deleteHabit(String habitId) async {
    try {
      await _supabase
          .from(AppConstants.habitsTable)
          .update({'is_active': false})
          .eq('id', habitId);
      AppLogger.info('Alışkanlık silindi: $habitId', tag: 'HABIT');
    } catch (e) {
      AppLogger.error('Alışkanlık silinemedi: $e', tag: 'HABIT');
      rethrow;
    }
  }

  Future<List<HabitLogModel>> getHabitLogs(String habitId) async {
    try {
      final data = await _supabase
          .from(AppConstants.habitLogsTable)
          .select()
          .eq('habit_id', habitId)
          .order('completed_at', ascending: false)
          .limit(365);
      return (data as List).map((e) => HabitLogModel.fromJson(e)).toList();
    } catch (e) {
      AppLogger.error('Loglar alınamadı: $e', tag: 'HABIT');
      return [];
    }
  }

  Future<void> resetStreak(String habitId) async {
    try {
      await _supabase
          .from(AppConstants.habitsTable)
          .update({'current_streak': 0, 'last_completed_at': null})
          .eq('id', habitId);
      AppLogger.warning('Zincir sıfırlandı: $habitId', tag: 'HABIT');
    } catch (e) {
      AppLogger.error('Zincir sıfırlanamadı: $e', tag: 'HABIT');
      rethrow;
    }
  }
}
