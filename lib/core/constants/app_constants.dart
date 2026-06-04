import 'package:flutter_dotenv/flutter_dotenv.dart';

class AppConstants {
  AppConstants._();

  static String get supabaseUrl => dotenv.env['SUPABASE_URL'] ?? '';
  static String get supabaseAnonKey => dotenv.env['SUPABASE_ANON_KEY'] ?? '';
  static String get openWeatherApiKey =>
      dotenv.env['OPENWEATHER_API_KEY'] ?? '';

  // Geri kalan sabitler aynı kalıyor...
  static const String appName = 'Zinciri Kırma';
  static const String appVersion = '1.0.0';
  static const String usersTable = 'users';
  static const String habitsTable = 'habits';
  static const String habitLogsTable = 'habit_logs';
  static const String tasksTable = 'tasks';
  static const String logsTable = 'app_logs';
  static const String roleAdmin = 'admin';
  static const String roleUser = 'user';
  static const String prefThemeMode = 'theme_mode';
  static const String prefOnboarding = 'onboarding_done';
  static const String notifChannelId = 'zinciri_kirma_channel';
  static const String notifChannelName = 'Zinciri Kırma Bildirimleri';
  static const List<String> taskPriorities = [
    'Düşük',
    'Orta',
    'Yüksek',
    'Kritik',
  ];
  static const List<String> habitCategories = [
    'Bırakmak İstiyorum',
    'Edinmek İstiyorum',
    'Sağlık',
    'Eğitim',
    'Spor',
    'Diğer',
  ];
}
