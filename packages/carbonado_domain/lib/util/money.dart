import 'package:intl/intl.dart';

// ---------------------------------------------------------------------------
// Money amounts stored as integer cents
// ---------------------------------------------------------------------------

class Money {
  static const int _maxUnitDigits = 13;
  static const int centsPerUnit = 100;
  static const int _centsWidth = 2;
  static final RegExp _pattern = RegExp('^(-?)(\\d{1,$_maxUnitDigits})(?:[.,](\\d{1,$_centsWidth}))?\$');
  static final RegExp inputPattern = RegExp('^-?\\d{0,$_maxUnitDigits}(?:[.,]\\d{0,$_centsWidth})?\$');
  static final RegExp positiveInputPattern = RegExp('^\\d{0,$_maxUnitDigits}(?:[.,]\\d{0,$_centsWidth})?\$');
  static const String _negativeSign = '-';
  static const String _locale = 'fr';
  static const String _euroSymbol = '€';
  static const String _decimalSeparator = ',';
  static final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: _locale,
    symbol: _euroSymbol,
    decimalDigits: _centsWidth,
  );

  static const int _priceMaxDigits = 4;
  static final NumberFormat _priceFormat = NumberFormat.currency(
    locale: _locale,
    symbol: _euroSymbol,
    decimalDigits: _centsWidth,
  )..maximumFractionDigits = _priceMaxDigits;

  static int? parseToCents(String value) {
    final match = _pattern.firstMatch(value.trim());
    if (match == null) {
      return null;
    }
    final units = int.parse(match.group(2)!);
    final cents = int.parse((match.group(3) ?? '').padRight(_centsWidth, '0'));
    final total = units * centsPerUnit + cents;
    return match.group(1)!.isEmpty ? total : -total;
  }

  static String format(int cents) {
    final sign = cents < 0 ? _negativeSign : '';
    final absolute = cents.abs();
    final fraction = (absolute % centsPerUnit).toString().padLeft(_centsWidth, '0');
    return '$sign${absolute ~/ centsPerUnit}$_decimalSeparator$fraction';
  }

  static String formatCurrency(int cents) => _currencyFormat.format(cents / centsPerUnit);

  static String formatPrice(double euros) => _priceFormat.format(euros);
}
