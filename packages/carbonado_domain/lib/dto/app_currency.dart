// ---------------------------------------------------------------------------
// Currencies of the budget (all with 100 cents)
// ---------------------------------------------------------------------------

enum AppCurrency {
  euro(code: 'EUR', symbol: '€'),
  brazilianReal(code: 'BRL', symbol: r'R$'),
  usDollar(code: 'USD', symbol: r'$'),
  poundSterling(code: 'GBP', symbol: '£'),
  swissFranc(code: 'CHF', symbol: 'CHF'),
  canadianDollar(code: 'CAD', symbol: r'CA$');

  final String code;
  final String symbol;

  const AppCurrency({required this.code, required this.symbol});

  String get label => code == symbol ? code : '$code ($symbol)';

  static List<String> get codes => [for (final currency in values) currency.code];

  static AppCurrency? fromCode(String code) => values.where((currency) => currency.code == code).firstOrNull;
}
