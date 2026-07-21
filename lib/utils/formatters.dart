import 'package:intl/intl.dart';

class Formatters {
  static final NumberFormat _currency = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static String money(num value) => _currency.format(value);

  static String dateShort(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '-';
    try {
      final parsed = DateTime.parse(isoDate);
      return DateFormat('dd MMM yyyy').format(parsed);
    } catch (_) {
      return isoDate;
    }
  }

  static String dateTimeShort(String? isoDateTime) {
    if (isoDateTime == null || isoDateTime.isEmpty) return '-';
    try {
      final parsed = DateTime.parse(isoDateTime.replaceFirst(' ', 'T'));
      return DateFormat('dd MMM yyyy, hh:mm a').format(parsed);
    } catch (_) {
      return isoDateTime;
    }
  }

  static String todayIso() => DateFormat('yyyy-MM-dd').format(DateTime.now());

  static String dateIso(DateTime date) => DateFormat('yyyy-MM-dd').format(date);
}
