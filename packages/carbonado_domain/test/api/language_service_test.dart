import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_domain/api/language_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/app_language.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Language service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late Directory directory;
  late String path;

  setUp(() {
    directory = Directory.systemTemp.createTempSync('carbonado_language_test');
    path = '${directory.path}${Platform.pathSeparator}${LanguageService.fileName}';
  });

  tearDown(() {
    LanguageService.apply(AppLanguage.english);
    directory.deleteSync(recursive: true);
  });

  LanguageService open({String systemLocale = 'en_US.UTF-8'}) =>
      LanguageService(log, path: path, systemLocale: systemLocale);

  test('the first launch uses the system language, or English', () {
    const expected = {
      'fr_FR.UTF-8': AppLanguage.french,
      'fr-CA': AppLanguage.french,
      'pt_BR.UTF-8': AppLanguage.brazilianPortuguese,
      'en-US': AppLanguage.english,
      'es_ES.UTF-8': AppLanguage.english,
      'C': AppLanguage.english,
    };
    for (final MapEntry(key: locale, value: language) in expected.entries) {
      expect(open(systemLocale: locale).language, language, reason: locale);
    }
  });

  test('a chosen language is saved, notified and used before the system language', () {
    var notified = 0;
    final service = open()..addListener(() => notified++);

    expect(service.setLanguage(' pt-BR ').ok, isTrue);
    expect(service.language, AppLanguage.brazilianPortuguese);
    expect(notified, 1);
    expect(open(systemLocale: 'fr_FR').language, AppLanguage.brazilianPortuguese);
  });

  test('an unknown language is refused and the current one stays', () {
    final service = open();

    final result = service.setLanguage('es');

    expect(result.code, OpErrorCode.invalidValue);
    expect(service.language, AppLanguage.english);
    expect(File(path).existsSync(), isFalse);
  });

  test('an unknown saved language falls back to the system language', () {
    File(path).writeAsStringSync('es');

    expect(open(systemLocale: 'fr_FR').language, AppLanguage.french);
  });

  test('a language that cannot be saved is not applied', () {
    final service = open();
    Directory(path).createSync();

    expect(service.setLanguage('fr').code, OpErrorCode.serviceFailure);
    expect(service.language, AppLanguage.english);
  });

  test('texts and amounts follow the language', () {
    final service = open();
    expect(Money.formatCurrency(-123456), '-€1,234.56');
    expect(Money.format(-123456), '-1234.56');
    expect(Money.formatPercent(-0.0146), '-1.5%');
    expect(AccountStrings.notFound, 'The account does not exist.');

    service.setLanguage('fr');
    expect(Money.formatCurrency(-123456), '-1\u202F234,56\u00A0€');
    expect(Money.formatPercent(-0.0146), '-1,5\u00A0%');
    expect(Money.format(-123456), '-1234,56');
    expect(AccountStrings.notFound, 'Le compte n’existe pas.');

    service.setLanguage('pt-BR');
    expect(Money.formatCurrency(-123456), '-€\u00A01.234,56');
    expect(Money.formatPercent(-0.0146), '-1,5%');
    expect(Money.format(-123456), '-1234,56');
    expect(AccountStrings.notFound, 'A conta não existe.');
  });
}
