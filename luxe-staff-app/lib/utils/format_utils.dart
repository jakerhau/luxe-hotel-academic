// ============================================
// LUXE STAFF APP - Formatter Utilities
// ============================================

import 'package:intl/intl.dart';

class FormatUtils {
  static String formatDate(DateTime? date) {
    if (date == null) return '-';
    return DateFormat('dd/MM/yyyy').format(date);
  }

  static String formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '-';
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  static String formatCurrency(num? value, {String currency = 'VND'}) {
    if (value == null) return '-';
    final formatter = NumberFormat.currency(
      locale: 'vi_VN',
      symbol: currency,
      decimalDigits: 0,
    );
    return formatter.format(value);
  }

  static String formatNumber(num? value, {int decimalDigits = 0}) {
    if (value == null) return '-';
    final formatter = NumberFormat('###,###.##');
    return formatter.format(value);
  }

  static String truncate(String? text, {int length = 50}) {
    if (text == null || text.isEmpty) return '-';
    if (text.length > length) {
      return '${text.substring(0, length)}...';
    }
    return text;
  }

  static String pluralize(int count, String singular, String plural) {
    return count == 1 ? singular : plural;
  }
}
