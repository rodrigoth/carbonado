import 'package:carbonado_cli/app/budget/accounts_group.dart';
import 'package:carbonado_cli/app/budget/budget_group.dart';
import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/app/budget/categories_group.dart';
import 'package:carbonado_cli/app/budget/import_group.dart';
import 'package:carbonado_cli/app/budget/investments_group.dart';
import 'package:carbonado_cli/app/budget/plans_group.dart';
import 'package:carbonado_cli/app/budget/transactions_group.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/allocation_service.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/deposit_limit_service.dart';
import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/investment_status_service.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Budget directories
// ---------------------------------------------------------------------------

List<CommandGroup> buildBudgetGroups({required LocalStore store, required LogService log}) {
  final accounts = AccountService(store, log);
  final categories = CategoryService(store, log);
  final reconciliation = ReconciliationService(store, log);
  final investments = InvestmentService(store, log);
  final lookup = BudgetLookup(accounts: accounts, categories: categories);

  return [
    buildAccountsGroup(accounts: accounts, reconciliation: reconciliation, lookup: lookup),
    buildCategoriesGroup(categories: categories, lookup: lookup),
    buildTransactionsGroup(
      transactions: TransactionService(store, log),
      reconciliation: reconciliation,
      lookup: lookup,
    ),
    buildPlansGroup(plans: PlanService(store, log), lookup: lookup),
    buildBudgetGroup(budget: BudgetService(store, log)),
    buildInvestmentsGroup(
      investments: investments,
      allocation: AllocationService(store, log, investments),
      status: InvestmentStatusService(store, investments),
      limits: DepositLimitService(store, investments),
      lookup: lookup,
    ),
    buildImportGroup(imports: ImportService(store, log), lookup: lookup),
  ];
}
