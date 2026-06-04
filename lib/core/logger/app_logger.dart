import 'package:logger/logger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../constants/app_constants.dart';

class AppLogger {
  AppLogger._();

  static final Logger _logger = Logger(
    printer: PrettyPrinter(
      methodCount: 2,
      errorMethodCount: 8,
      lineLength: 120,
      colors: true,
      printEmojis: true,
      dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
    ),
  );

  static void info(String message, {String? tag}) {
    _logger.i('[${tag ?? 'APP'}] $message');
    _saveToSupabase('INFO', message, tag);
  }

  static void warning(String message, {String? tag}) {
    _logger.w('[${tag ?? 'APP'}] $message');
    _saveToSupabase('WARNING', message, tag);
  }

  static void error(
    String message, {
    String? tag,
    Object? error,
    StackTrace? stackTrace,
  }) {
    _logger.e(
      '[${tag ?? 'APP'}] $message',
      error: error,
      stackTrace: stackTrace,
    );
    _saveToSupabase('ERROR', message, tag, error: error?.toString());
  }

  static void debug(String message, {String? tag}) {
    _logger.d('[${tag ?? 'APP'}] $message');
  }

  static void authEvent(String message) {
    _logger.i('[AUTH] $message');
    _saveToSupabase('INFO', message, 'AUTH');
  }

  static void authError(String message) {
    _logger.e('[AUTH] $message');
    _saveToSupabase('ERROR', message, 'AUTH');
  }

  static Future<void> _saveToSupabase(
    String level,
    String message,
    String? tag, {
    String? error,
  }) async {
    try {
      final supabase = Supabase.instance.client;
      final userId = supabase.auth.currentUser?.id;
      await supabase.from(AppConstants.logsTable).insert({
        'level': level,
        'message': message,
        'tag': tag ?? 'APP',
        'user_id': userId,
        'error_detail': error,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (_) {
      // Supabase bağlantısı yoksa sadece local logla
    }
  }
}
