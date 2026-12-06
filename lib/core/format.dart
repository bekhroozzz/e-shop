import 'dart:ui';

String _grouped(num value) {
  final rounded = value.round();
  final digits = rounded.abs().toString();
  final buffer = StringBuffer(rounded < 0 ? '-' : '');
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '$buffer';
}

String formatRubles(int value) => '${_grouped(value)} ₽';

String formatPoints(num value) => '${_grouped(value)} Б';

/// Rounds doubles. Strings like `"12"` and `"12.0"` parse; the rest is null.
int? readInt(Object? value) {
  if (value is int) return value;
  if (value is double) return value.isFinite ? value.round() : null;
  if (value is! String) return null;
  final whole = int.tryParse(value);
  if (whole != null) return whole;
  final fraction = double.tryParse(value);
  return fraction != null && fraction.isFinite ? fraction.round() : null;
}

/// Russian noun form after a number: товар, товара, товаров.
String plural(int value, String one, String few, String many) {
  final mod10 = value % 10;
  final mod100 = value % 100;
  if (mod10 == 1 && mod100 != 11) return one;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) return few;
  return many;
}

/// Russian noun after a number: один товар, два товара, пять товаров.
String counted(int value, String one, String few, String many) =>
    '$value ${plural(value, one, few, many)}';

const ruMonths = [
  'января',
  'февраля',
  'марта',
  'апреля',
  'мая',
  'июня',
  'июля',
  'августа',
  'сентября',
  'октября',
  'ноября',
  'декабря',
];

const ruWeekdays = ['пн', 'вт', 'ср', 'чт', 'пт', 'сб', 'вс'];

/// `6 декабря`.
String dayMonth(DateTime date) => '${date.day} ${ruMonths[date.month - 1]}';

/// `#RRGGBB` or `RRGGBB`, or ARGB with 8 digits. Null when unreadable.
Color? parseHexColor(String? value) {
  if (value == null) return null;
  var hex = value.replaceFirst('#', '');
  if (hex.length == 6) hex = 'FF$hex';
  if (hex.length != 8) return null;
  final parsed = int.tryParse(hex, radix: 16);
  return parsed == null ? null : Color(parsed);
}
