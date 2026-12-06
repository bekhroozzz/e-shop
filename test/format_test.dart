import 'package:flutter_test/flutter_test.dart';
import 'package:idol/core/format.dart';

void main() {
  test('readInt keeps ints, rounds doubles, parses numeric strings', () {
    expect(readInt(7), 7);
    expect(readInt(7.4), 7);
    expect(readInt(7.5), 8);
    expect(readInt('12'), 12);
    expect(readInt('12.0'), 12);
    expect(readInt('abc'), isNull);
    expect(readInt(double.nan), isNull);
    expect(readInt(double.infinity), isNull);
    expect(readInt(null), isNull);
    expect(readInt(true), isNull);
  });

  test('money groups digits and keeps the minus sign next to the number', () {
    expect(formatRubles(100), '100 ₽');
    expect(formatRubles(-100), '-100 ₽');
    expect(formatRubles(-1000), '-1 000 ₽');
    expect(formatRubles(1234567), '1 234 567 ₽');
    expect(formatPoints(-99.6), '-100 Б');
  });
}
