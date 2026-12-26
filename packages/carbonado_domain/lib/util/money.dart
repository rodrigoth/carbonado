import 'package:intl/intl.dart';
import 'package:carbonado_domain/dto/app_currency.dart';

// ---------------------------------------------------------------------------
// Money amounts stored as integer cents
// ---------------------------------------------------------------------------

class Money {
  static const int _maxUnitDigits = 13;
  static const int centsPerUnit = 100;
  static const int _centsWidth = 2;
  static const int _percentDecimals = 1;
  static final RegExp _pattern = RegExp('^(-?)(\\d{1,$_maxUnitDigits})(?:[.,](\\d{1,$_centsWidth}))?\$');
  static final RegExp inputPattern = RegExp('^-?\\d{0,$_maxUnitDigits}(?:[.,]\\d{0,$_centsWidth})?\$');
  static final RegExp positiveInputPattern = RegExp('^\\d{0,$_maxUnitDigits}(?:[.,]\\d{0,$_centsWidth})?\$');
  static const String _negativeSign = '-';
  static const String _englishLocale = 'en_GB';
  static const String _spacedEnglishPattern = '¤\u00A0#,##0.00';
  static final RegExp _endsWithLetter = RegExp(r'[A-Za-z]$');
  static String _locale = _englishLocale;
  static AppCurrency _currency = AppCurrency.euro;
  static NumberFormat _currencyFormat = _buildFormat();

  static AppCurrency get currency => _currency;

  static String get decimalSeparator => _currencyFormat.symbols.DECIMAL_SEP;

  static void useLocale(String locale) {
    _locale = locale;
    _currencyFormat = _buildFormat();
  }

  static void useCurrency(AppCurrency currency) {
    _currency = currency;
    _currencyFormat = _buildFormat();
  }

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
    return '$sign${absolute ~/ centsPerUnit}$decimalSeparator$fraction';
  }

  static String formatCurrency(int cents) => _currencyFormat.format(cents / centsPerUnit);

  static String formatPercent(double rate) =>
      NumberFormat.decimalPercentPattern(locale: _locale, decimalDigits: _percentDecimals).format(rate);

  static NumberFormat _buildFormat() => NumberFormat.currency(
    locale: _locale,
    symbol: _currency.symbol,
    decimalDigits: _centsWidth,
    customPattern: _locale == _englishLocale && _endsWithLetter.hasMatch(_currency.symbol)
        ? _spacedEnglishPattern
        : null,
  );
}
