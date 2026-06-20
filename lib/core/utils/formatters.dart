import 'package:intl/intl.dart';

/// Formatting helpers for currency, dates and distances.
class Formatters {
  Formatters._();

  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2);

  static String currency(num amount) => _currency.format(amount);

  static String distanceKm(double km) => '${km.toStringAsFixed(1)} km';

  static String etaMinutes(int minutes) {
    if (minutes < 1) return 'Arriving';
    if (minutes < 60) return '$minutes min';
    final int h = minutes ~/ 60;
    final int m = minutes % 60;
    return m == 0 ? '${h}h' : '${h}h ${m}m';
  }

  static String dateTime(DateTime dt) =>
      DateFormat('dd MMM yyyy, hh:mm a').format(dt.toLocal());

  static String date(DateTime dt) => DateFormat('dd MMM yyyy').format(dt.toLocal());

  static String time(DateTime dt) => DateFormat('hh:mm a').format(dt.toLocal());

  static String relative(DateTime dt) {
    final Duration diff = DateTime.now().difference(dt);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return date(dt);
  }

  /// Masks a card number, keeping only the last four digits.
  static String maskCard(String last4) => '•••• •••• •••• $last4';
}
