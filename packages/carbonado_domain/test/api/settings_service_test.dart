import 'package:test/test.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/language_service.dart';
import 'package:carbonado_domain/dto/app_currency.dart';
import 'package:carbonado_domain/dto/app_language.dart';
import 'package:carbonado_domain/dto/budget_setting.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Settings service test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;
  late SettingsService settings;

  setUp(() {
    store = LocalStore.inMemory();
    settings = SettingsService(store, log);
  });

  tearDown(() {
    LanguageService.apply(AppLanguage.english);
    Money.useCurrency(AppCurrency.euro);
    store.close();
  });

  group('auto log off', () {
    test('defaults to 10 minutes', () {
      expect(settings.autoLogoffMinutes, SettingsService.autoLogoffDefault);
    });

    test('saves minutes in the allowed range and notifies', () {
      var notified = 0;
      settings.addListener(() => notified++);

      expect(settings.setAutoLogoff(' 30 ').ok, isTrue);
      expect(settings.autoLogoffMinutes, 30);
      expect(notified, 1);
    });

    test('rejects values outside the range or not a number', () {
      for (final value in ['0', '121', 'ten', '', '0x10', '+5']) {
        final result = settings.setAutoLogoff(value);

        expect(result.ok, isFalse, reason: value);
        expect(result.code, OpErrorCode.invalidValue);
      }
      expect(settings.autoLogoffMinutes, SettingsService.autoLogoffDefault);
    });
  });

  group('import suggestions', () {
    test('are off by default', () {
      expect(settings.importSuggestions, isFalse);
    });

    test('are saved and notified', () {
      var notified = 0;
      settings.addListener(() => notified++);

      expect(settings.setImportSuggestions(true).ok, isTrue);
      expect(SettingsService(store, log).importSuggestions, isTrue);

      expect(settings.setImportSuggestions(false).ok, isTrue);
      expect(settings.importSuggestions, isFalse);
      expect(notified, 2);
    });

    test('a value received from another device is notified on refresh', () {
      var notified = 0;
      settings.addListener(() => notified++);
      store.budgetSettings.save(const BudgetSetting(key: SettingsService.importSuggestionsKey, value: 'true'));

      settings
        ..refreshImportSuggestions()
        ..refreshImportSuggestions();

      expect(settings.importSuggestions, isTrue);
      expect(notified, 1);
    });

    test('a change is in the history', () {
      settings
        ..setImportSuggestions(true)
        ..setImportSuggestions(false);

      final line = HistoryService(store, log).item(SettingsService.importSuggestionsKey).data!.last;

      expect(line.text, 'Changed setting "import suggestions": value: true → false');
    });
  });

  group('currency', () {
    test('is the euro by default, also with the old currency setting', () {
      store.budgetSettings.save(const BudgetSetting(key: 'currency', value: 'USD'));

      expect(SettingsService(store, log).currency, AppCurrency.euro);
    });

    test('is saved, notified and used for the amounts', () {
      var notified = 0;
      settings.addListener(() => notified++);

      expect(settings.setCurrency(' brl ').ok, isTrue);

      expect(settings.currency, AppCurrency.brazilianReal);
      expect(notified, 1);
      expect(Money.formatCurrency(123456), r'R$1,234.56');
    });

    test('is used when the data is opened again', () {
      settings.setCurrency('GBP');
      Money.useCurrency(AppCurrency.euro);

      SettingsService(store, log);

      expect(Money.formatCurrency(-100), '-£1.00');
    });

    test('rejects an unknown code', () {
      expect(settings.setCurrency('XYZ').code, OpErrorCode.invalidValue);
      expect(settings.currency, AppCurrency.euro);
    });

    test('a value received from another device is applied on refresh', () {
      store.budgetSettings.save(const BudgetSetting(key: SettingsService.currencyKey, value: 'USD'));

      settings.refreshCurrency();

      expect(Money.formatCurrency(100), r'$1.00');
    });

    test('the format follows the language', () {
      settings.setCurrency('BRL');
      LanguageService.apply(AppLanguage.brazilianPortuguese);
      expect(Money.formatCurrency(123456), 'R\$\u00A01.234,56');

      settings.setCurrency('CHF');
      LanguageService.apply(AppLanguage.french);
      expect(Money.formatCurrency(123456), '1\u202F234,56\u00A0CHF');
      LanguageService.apply(AppLanguage.english);
      expect(Money.formatCurrency(-123456), '-CHF\u00A01,234.56');
    });

    test('a change is in the history', () {
      settings
        ..setCurrency('BRL')
        ..setCurrency('USD');

      final line = HistoryService(store, log).item(SettingsService.currencyKey).data!.last;

      expect(line.text, 'Changed setting "currency": value: BRL → USD');
    });
  });
}
