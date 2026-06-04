import 'package:intl/intl.dart';

class AppDateUtils {
  AppDateUtils._();

  static String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
  }

  static String formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  static String formatTime(DateTime date) => DateFormat('HH:mm').format(date);

  static String formatShort(DateTime date) =>
      DateFormat('dd/MM/yyyy').format(date);

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isToday(DateTime date) => isSameDay(date, DateTime.now());

  static bool isYesterday(DateTime date) =>
      isSameDay(date, DateTime.now().subtract(const Duration(days: 1)));

  static int daysBetween(DateTime from, DateTime to) {
    final f = DateTime(from.year, from.month, from.day);
    final t = DateTime(to.year, to.month, to.day);
    return t.difference(f).inDays;
  }

  static String relativeDate(DateTime date) {
    if (isToday(date)) return 'Bugün';
    if (isYesterday(date)) return 'Dün';
    final days = daysBetween(date, DateTime.now());
    if (days < 7) return '$days gün önce';
    return formatDate(date);
  }

  static String daysUntil(DateTime date) {
    final days = daysBetween(DateTime.now(), date);
    if (days == 0) return 'Bugün';
    if (days == 1) return 'Yarın';
    if (days < 0) return '${days.abs()} gün geçti';
    return '$days gün kaldı';
  }
}
