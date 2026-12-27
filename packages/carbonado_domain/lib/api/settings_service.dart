import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/app_currency.dart';
import 'package:carbonado_domain/dto/budget_setting.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:carbonado_platform/notifier/platform_notifier.dart';

// ---------------------------------------------------------------------------
// Settings of the device and of the budget
// ---------------------------------------------------------------------------

class SettingsService extends PlatformNotifier {
  static const String currencyKey = 'budget_currency';
  static const String importSuggestionsKey = 'import_suggestions';
  static const String autoLogoffKey = 'auto_logoff';
  static const int autoLogoffDefault = 10;
  static const int autoLogoffMin = 1;
  static const int autoLogoffMax = 120;
  static final RegExp _minutesPattern = RegExp(r'^\d{1,3}$');

  final LocalStore _store;
  final LogService _log;
  bool _shownImportSuggestions;

  SettingsService(this._store, this._log) : _shownImportSuggestions = importSuggestionsIn(_store) {
    Money.useCurrency(currency);
  }

  AppCurrency get currency =>
      AppCurrency.fromCode(_store.budgetSettings.getById(currencyKey)?.value ?? '') ?? AppCurrency.euro;

  bool get importSuggestions => importSuggestionsIn(_store);

  static bool importSuggestionsIn(LocalStore store) =>
      bool.tryParse(store.budgetSettings.getById(importSuggestionsKey)?.value ?? '') ?? false;

  int get autoLogoffMinutes => int.tryParse(_store.meta(autoLogoffKey) ?? '') ?? autoLogoffDefault;

  OpResult<void> setAutoLogoff(String minutes) {
    final value = minutes.trim();
    final parsed = _minutesPattern.hasMatch(value) ? int.parse(value) : null;
    if (parsed == null || parsed < autoLogoffMin || parsed > autoLogoffMax) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: SettingsStrings.autoLogoffRange(value, autoLogoffMin, autoLogoffMax),
        detail: 'Auto log off "$value" rejected, allowed: $autoLogoffMin to $autoLogoffMax minutes',
      );
    }
    _store.setMeta(autoLogoffKey, '$parsed');
    _log.info('Auto log off set to $parsed minutes');
    notifyListeners();
    return const OpResult.ok();
  }

  OpResult<void> setCurrency(String code) {
    final chosen = AppCurrency.fromCode(code.trim().toUpperCase());
    if (chosen == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: SettingsStrings.currencyUnknown(code, AppCurrency.codes),
        detail: 'Currency rejected: unknown code "$code"',
      );
    }
    final result = runWrite(
      _log,
      'Currency choice ${chosen.code}',
      () => _store.budgetSettings.save(BudgetSetting(key: currencyKey, value: chosen.code)),
    );
    if (result.ok) refreshCurrency();
    return result;
  }

  OpResult<void> setImportSuggestions(bool enabled) {
    final result = runWrite(
      _log,
      'Import suggestions $enabled',
      () => _store.budgetSettings.save(BudgetSetting(key: importSuggestionsKey, value: '$enabled')),
    );
    if (result.ok) refreshImportSuggestions();
    return result;
  }

  void refreshImportSuggestions() {
    final saved = importSuggestions;
    if (saved == _shownImportSuggestions) return;
    _shownImportSuggestions = saved;
    notifyListeners();
  }

  void refreshCurrency() {
    final saved = currency;
    if (saved == Money.currency) return;
    Money.useCurrency(saved);
    notifyListeners();
  }
}
