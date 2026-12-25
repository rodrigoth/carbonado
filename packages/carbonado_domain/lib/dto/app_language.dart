// ---------------------------------------------------------------------------
// Languages of the app
// ---------------------------------------------------------------------------

enum AppLanguage {
  english(code: 'en', locale: 'en_GB', label: 'English'),
  french(code: 'fr', locale: 'fr_FR', label: 'Français'),
  brazilianPortuguese(code: 'pt-BR', locale: 'pt_BR', label: 'Português (Brasil)');

  static const int _languageCodeLength = 2;

  final String code;
  final String locale;
  final String label;

  const AppLanguage({required this.code, required this.locale, required this.label});

  String get languageCode => code.substring(0, _languageCodeLength);

  static List<String> get codes => [for (final language in values) language.code];

  static AppLanguage? fromCode(String code) => values.where((language) => language.code == code).firstOrNull;

  static AppLanguage forLocale(String locale) =>
      values.where((language) => locale.toLowerCase().startsWith(language.languageCode)).firstOrNull ?? english;
}
