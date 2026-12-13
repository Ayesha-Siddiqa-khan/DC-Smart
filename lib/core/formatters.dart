import 'package:intl/intl.dart';

/// Display conventions from the PRD: English only, dd MM yyyy, hh:mm a,
/// Asia/Karachi for display, UTC ISO for storage.
class Formatters {
  Formatters._();

  static final DateFormat date = DateFormat('dd MM yyyy');
  static final DateFormat time = DateFormat('hh:mm a');
  static final DateFormat dateTime = DateFormat('dd MM yyyy  hh:mm a');

  static String dateOf(DateTime value) => date.format(value.toLocal());

  static String timeOf(DateTime value) => time.format(value.toLocal());

  static String stamp(DateTime value) => dateTime.format(value.toLocal());

  /// Machine-safe filename stamp: 2026-12-13.
  static String fileStamp(DateTime value) =>
      DateFormat('yyyy-MM-dd').format(value.toLocal());

  static String fileDateTime(DateTime value) =>
      DateFormat('yyyy-MM-dd-HHmm').format(value.toLocal());

  static String shortHash(String hash, {int length = 12}) {
    if (hash.length <= length) return hash;
    return hash.substring(0, length);
  }

  // Repair PDF line wraps for display only. Preserve the stored Gazette text.
  static String propertyArea(String value) => display(value)
      .replaceAll('Bahawalnag ar', 'Bahawalnagar')
      .replaceAll('Bah awalnagar', 'Bahawalnagar');

  static String display(String? value, {String empty = 'Not listed'}) {
    if (value == null || value.trim().isEmpty) return empty;
    return value.trim();
  }

  /// Thousands-grouped whole number for counts, for example 2076 -> 2,076.
  /// Grouping is fixed and never locale-dependent, so it matches the PKR rule.
  static String count(int value) {
    final negative = value < 0;
    final digits = value.abs().toString();
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
      buffer.write(digits[i]);
    }
    return negative ? '-$buffer' : buffer.toString();
  }
}
