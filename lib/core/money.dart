import 'dart:math' as math;

/// Exact decimal helpers. Values are never held as doubles: quantity and
/// percentage are scaled integers (6 fractional digits), money is paisa.
class DecimalException implements Exception {
  const DecimalException(this.message);
  final String message;
  @override
  String toString() => message;
}

const int decimalScale = 1000000;
final BigInt _scale = BigInt.from(decimalScale);
final BigInt _hundred = BigInt.from(100);
final BigInt maxPaisa = BigInt.parse('9223372036854775807');

final RegExp _decimalPattern = RegExp(r'^\d{1,12}(\.\d{1,6})?$');

/// Parses "1", "4", "12.5" into a scaled integer. Rejects negatives, exponent
/// notation, more than six fractional digits and leading plus signs.
BigInt parseDecimal(String input) {
  final text = input.trim().replaceAll(',', '');
  if (text.isEmpty) {
    throw const DecimalException('Enter a value.');
  }
  if (!_decimalPattern.hasMatch(text)) {
    throw DecimalException(
      'Use a positive number with up to 6 decimal places (for example 4 or 12.5).',
    );
  }
  final parts = text.split('.');
  final whole = BigInt.parse(parts[0]);
  var fraction = BigInt.zero;
  if (parts.length == 2) {
    final digits = parts[1].padRight(6, '0');
    fraction = BigInt.parse(digits);
  }
  return whole * _scale + fraction;
}

String canonicalDecimal(BigInt scaled) {
  final whole = scaled ~/ _scale;
  final fraction = scaled % _scale;
  if (fraction == BigInt.zero) return whole.toString();
  var digits = fraction.toString().padLeft(6, '0');
  digits = digits.replaceFirst(RegExp(r'0+$'), '');
  return '$whole.$digits';
}

/// Round half-up at the paisa boundary. Inputs are non-negative.
BigInt divideHalfUp(BigInt numerator, BigInt denominator) {
  final quotient = numerator ~/ denominator;
  final remainder = numerator % denominator;
  if (remainder * BigInt.two >= denominator) {
    return quotient + BigInt.one;
  }
  return quotient;
}

/// Exact land value in paisa: quantity x printed DC rate (whole PKR).
BigInt landValuePaisa({required BigInt quantityScaled, required int ratePkr}) {
  if (ratePkr < 0) {
    throw const DecimalException('The published rate is invalid.');
  }
  final numerator = quantityScaled * BigInt.from(ratePkr) * _hundred;
  final paisa = divideHalfUp(numerator, _scale);
  _checkBounds(paisa, 'land value');
  return paisa;
}

/// Exact fee in paisa: land x percentage / 100, rounded half-up once.
BigInt feePaisa({required BigInt landPaisa, required BigInt percentScaled}) {
  final numerator = landPaisa * percentScaled;
  final paisa = divideHalfUp(numerator, _hundred * _scale);
  _checkBounds(paisa, 'fee');
  return paisa;
}

void _checkBounds(BigInt value, String label) {
  if (value > maxPaisa) {
    throw DecimalException(
      'The $label is too large to store safely. Reduce the quantity.',
    );
  }
}

/// Parses a percentage in 0..100 inclusive.
BigInt parsePercent(String input) {
  final scaled = parseDecimal(input);
  if (scaled > BigInt.from(100) * _scale) {
    throw const DecimalException('The percentage must be between 0 and 100.');
  }
  return scaled;
}

/// Parses "420,000" exactly. Only commas are removed, and only after the
/// digits are validated; a malformed source value is an error, never a guess.
int parsePkr(String raw) {
  final text = raw.trim();
  if (text.isEmpty) {
    throw const DecimalException('Missing amount.');
  }
  if (!RegExp(r'^\d{1,3}(,\d{3})*$|^\d+$').hasMatch(text)) {
    throw DecimalException('Not a valid amount: "$raw".');
  }
  final plain = text.replaceAll(',', '');
  final value = int.tryParse(plain);
  if (value == null || value < 0) {
    throw DecimalException('Not a valid amount: "$raw".');
  }
  return value;
}

/// Formats whole rupees with UK-style comma grouping: 1,525,000.
String formatPkrInt(int rupees) {
  final negative = rupees < 0;
  final digits = rupees.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(',');
    buffer.write(digits[i]);
  }
  return '${negative ? '-' : ''}$buffer';
}

/// Formats paisa, showing decimals only when they are non-zero.
String formatPaisa(BigInt paisa, {bool withSymbol = true}) {
  final negative = paisa < BigInt.zero;
  final absolute = paisa.abs();
  final rupees = absolute ~/ _hundred;
  final cents = (absolute % _hundred).toInt();
  final text = cents == 0
      ? formatPkrInt(rupees.toInt())
      : '${formatPkrInt(rupees.toInt())}.${cents.toString().padLeft(2, '0')}';
  final signed = negative ? '-$text' : text;
  return withSymbol ? 'Rs $signed' : signed;
}

String formatPkr(double value) => formatPkrInt(value.round());

int clampInt(int value, int min, int max) =>
    math.min(math.max(value, min), max);
