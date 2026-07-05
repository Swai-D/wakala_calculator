import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat _currencyFormat = NumberFormat('#,##0', 'en_US');

  static String money(num value) {
    return _currencyFormat.format(value);
  }

  static String moneyWithSign(num value) {
    final formatted = _currencyFormat.format(value.abs());
    if (value > 0) return '+$formatted';
    if (value < 0) return '-$formatted';
    return formatted;
  }

  static String dayLabel(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);

    if (target == today) return 'Leo';
    if (target == today.subtract(const Duration(days: 1))) return 'Jana';

    const swahiliDays = [
      'Jumatatu', 'Jumanne', 'Jumatano', 'Alhamisi',
      'Ijumaa', 'Jumamosi', 'Jumapili',
    ];
    const swahiliMonths = [
      'Januari', 'Februari', 'Machi', 'Aprili', 'Mei', 'Juni',
      'Julai', 'Agosti', 'Septemba', 'Oktoba', 'Novemba', 'Desemba',
    ];
    final dayName = swahiliDays[date.weekday - 1];
    final monthName = swahiliMonths[date.month - 1];
    return '$dayName, ${date.day} $monthName';
  }
}
