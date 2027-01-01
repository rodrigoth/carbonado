import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/strings/strings.dart';

// ---------------------------------------------------------------------------
// Name lookup
// ---------------------------------------------------------------------------

final class BudgetLookup {
  final AccountService accounts;
  final CategoryService categories;

  const BudgetLookup({required this.accounts, required this.categories});

  List<String> accountNames() => [for (final account in accounts.list()) account.name];

  List<String> unarchivedAccountNames() => [for (final account in accounts.listUnarchived()) account.name];

  List<String> archivedAccountNames() => [
    for (final account in accounts.list())
      if (account.archived) account.name,
  ];

  List<String> investmentNames() => [
    for (final account in accounts.list())
      if (!account.onBudget) account.name,
  ];

  List<String> unarchivedInvestmentNames() => [
    for (final account in accounts.listUnarchived())
      if (!account.onBudget) account.name,
  ];

  List<String> categoryNames() => [for (final category in categories.listUserCategories()) category.name];

  List<String> unarchivedCategoryNames() => [
    for (final category in categories.listUnarchivedCategories()) category.name,
  ];

  List<String> archivedCategoryNames() => [
    for (final category in categories.listUserCategories())
      if (category.archived) category.name,
  ];

  List<String> planLineNames() => [
    ...unarchivedCategoryNames(),
    for (final account in accounts.listUnarchived())
      if (!account.onBudget && account.showInBudget) account.name,
  ];

  Map<String, String> accountNamesById() => {for (final account in accounts.list()) account.id: account.name};

  Map<String, String> categoryNamesById() => {for (final category in categories.list()) category.id: category.name};

  OpResult<Account> account(String name, {bool? archived}) {
    final named = accounts.list().where((account) => account.name == name);
    final wanted = archived ?? named.every((account) => account.archived);
    return _single(
      named.where((account) => account.archived == wanted).toList(),
      CliStrings.accountNotFound(name),
      CliStrings.accountAmbiguous(name),
    );
  }

  OpResult<Account> investment(String name) => _single(
    accounts.list().where((account) => !account.onBudget && account.name == name).toList(),
    CliStrings.accountNotFound(name),
    CliStrings.accountAmbiguous(name),
  );

  OpResult<Category> category(String name, {bool? archived}) {
    final named = categories.list().where((category) => category.name == name);
    final wanted = archived ?? named.every((category) => category.archived);
    return _single(
      named.where((category) => category.archived == wanted).toList(),
      CliStrings.categoryNotFound(name),
      CliStrings.categoryAmbiguous(name),
    );
  }

  OpResult<String> planLineId(String name) => _single(
    [
      for (final category in categories.list())
        if (!category.archived && category.name == name) category.id,
      for (final account in accounts.listUnarchived())
        if (!account.onBudget && account.showInBudget && account.name == name) account.id,
    ],
    CliStrings.planLineNotFound(name),
    CliStrings.planLineAmbiguous(name),
  );

  OpResult<T> _single<T>(List<T> matches, String notFound, String ambiguous) => switch (matches) {
    [final match] => OpResult.okData(match),
    [] => OpResult.fail(code: OpErrorCode.notFound, message: notFound),
    _ => OpResult.fail(code: OpErrorCode.invalidValue, message: ambiguous),
  };
}

// ---------------------------------------------------------------------------
// Result helpers
// ---------------------------------------------------------------------------

OpResult<CommandOutput> failureOf(OpResult<Object?> result) => OpResult.fail(
  code: result.code ?? OpErrorCode.serviceFailure,
  message: result.message ?? CliStrings.commandFailed,
);

OpResult<CommandOutput> dataResult<T>(OpResult<T> result, String Function(T data) message) {
  final data = result.data;
  if (!result.ok || data == null) {
    return failureOf(result);
  }
  final warning = result.warning;
  return OpResult.okData(MessageOutput(warning == null ? message(data) : '${message(data)} $warning'));
}

OpResult<CommandOutput> invalidAmount(String value) =>
    OpResult.fail(code: OpErrorCode.invalidValue, message: MoneyStrings.invalidAmount(value));
