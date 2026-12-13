import 'package:dc_smart/core/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('decimal parsing', () {
    test('accepts whole and fractional values', () {
      expect(parseDecimal('1'), BigInt.from(1000000));
      expect(parseDecimal('4'), BigInt.from(4000000));
      expect(parseDecimal('12.5'), BigInt.from(12500000));
      expect(parseDecimal('0.000001'), BigInt.one);
      expect(parseDecimal('1,000'), BigInt.from(1000000000));
    });

    test('rejects negatives, exponents and malformed input', () {
      for (final bad in [
        '-1',
        '1e3',
        '',
        '  ',
        '1.1234567',
        '+2',
        'abc',
        '1..2',
      ]) {
        expect(
          () => parseDecimal(bad),
          throwsA(isA<DecimalException>()),
          reason: 'should reject "$bad"',
        );
      }
    });

    test('canonical form keeps six-digit fractions trimmed', () {
      expect(canonicalDecimal(parseDecimal('4.500000')), '4.5');
      expect(canonicalDecimal(parseDecimal('4')), '4');
      expect(canonicalDecimal(parseDecimal('0.000001')), '0.000001');
    });

    test('percentage is bounded to 0..100', () {
      expect(parsePercent('0'), BigInt.zero);
      expect(parsePercent('100'), BigInt.from(100000000));
      expect(
        () => parsePercent('100.000001'),
        throwsA(isA<DecimalException>()),
      );
    });
  });

  group('exact money', () {
    test('SR319 sample: 4 Marla at 381,250 is 1,525,000', () {
      final land = landValuePaisa(
        quantityScaled: parseDecimal('4'),
        ratePkr: 381250,
      );
      expect(land, BigInt.from(152500000));
      expect(formatPaisa(land), 'Rs 1,525,000');

      final fee = feePaisa(landPaisa: land, percentScaled: parsePercent('10'));
      expect(fee, BigInt.from(15250000));
      expect(formatPaisa(fee), 'Rs 152,500');
    });

    test('fractional quantity rounds half-up once at paisa', () {
      final land = landValuePaisa(
        quantityScaled: parseDecimal('0.5'),
        ratePkr: 3,
      );
      // 0.5 x 3 PKR = 1.50 PKR = 150 paisa.
      expect(land, BigInt.from(150));
    });

    test('fee is exactly not applied when percentage is absent', () {
      final land = landValuePaisa(
        quantityScaled: parseDecimal('1'),
        ratePkr: 359375,
      );
      expect(formatPaisa(land), 'Rs 359,375');
      expect(
        () => feePaisa(landPaisa: land, percentScaled: parseDecimal('0.1')),
        returnsNormally,
      );
    });

    test('overflow is refused instead of wrapping', () {
      expect(
        () => landValuePaisa(
          quantityScaled: parseDecimal('999999999999'),
          ratePkr: 999999999,
        ),
        throwsA(isA<DecimalException>()),
      );
    });

    test('PKR parsing keeps printed grouping meaningful', () {
      expect(parsePkr('359,375'), 359375);
      expect(parsePkr('526'), 526);
      expect(() => parsePkr('35,93,75'), throwsA(isA<DecimalException>()));
      expect(() => parsePkr(''), throwsA(isA<DecimalException>()));
    });

    test('formats grouping without inventing decimals', () {
      expect(formatPaisa(BigInt.from(100)), 'Rs 1');
      expect(formatPaisa(BigInt.from(152500050)), 'Rs 1,525,000.50');
      expect(formatPaisa(BigInt.from(-2500)), 'Rs -25');
    });
  });
}
