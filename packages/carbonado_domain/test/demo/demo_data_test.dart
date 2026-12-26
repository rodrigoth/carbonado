import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/language_service.dart';
import 'package:carbonado_domain/demo/demo_data.dart';
import 'package:carbonado_domain/dto/app_language.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/demo_text.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Demo data test suite
// ---------------------------------------------------------------------------

void main() {
  const log = NullLogService();
  late LocalStore store;

  setUp(() => store = LocalStore.inMemory());

  tearDown(() {
    LanguageService.apply(AppLanguage.english);
    store.close();
  });

  test('fills the accounts, the budget and the archived categories up to the current month', () {
    DemoData(store).fill();

    final now = DateTime.now();
    final accounts = AccountService(store, log);
    final investments = accounts.list().where((account) => !account.onBudget).toList();
    final months = accounts.performance(investments.first.id).data!.months;
    expect(accounts.list(), hasLength(5));
    expect(investments, hasLength(3));
    expect(months, hasLength(DemoData.monthCount));
    expect(months.last.month, BudgetMonth(year: now.year, month: now.month));
    expect(CategoryService(store, log).list().where((category) => category.archived), hasLength(2));
    expect(BudgetService(store, log).month('${months.first.month}').data!.lines, isNotEmpty);
  });

  for (final (language, nameOf) in [
    (AppLanguage.english, (DemoText text) => text.english),
    (AppLanguage.french, (DemoText text) => text.french),
    (AppLanguage.brazilianPortuguese, (DemoText text) => text.portuguese),
  ]) {
    test('the names follow the language: ${language.code}', () {
      LanguageService.apply(language);
      DemoData(store).fill();

      final accounts = AccountService(store, log).list().map((account) => account.name);
      final categories = CategoryService(store, log).list().map((category) => category.name);
      expect(accounts, contains(nameOf(DemoText.checking)));
      expect(categories, contains(nameOf(DemoText.groceries)));
    });
  }
}
