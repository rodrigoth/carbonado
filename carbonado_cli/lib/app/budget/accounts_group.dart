import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_results.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/dto/account_performance.dart';
import 'package:carbonado_domain/dto/account_stats.dart';
import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment_gains.dart';
import 'package:carbonado_domain/dto/net_worth.dart';
import 'package:carbonado_domain/dto/reconciliation_result.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';

// ---------------------------------------------------------------------------
// /accounts
// ---------------------------------------------------------------------------

const _noteParam = CommandParam.text(name: 'note', description: CliStrings.paramAccountNote, isRequired: false);
const _classesName = 'classes';
const _showInBudgetName = 'show-in-budget';
const _showInBudgetParam = CommandParam.boolean(
  name: _showInBudgetName,
  description: CliStrings.paramShowInBudget,
  isRequired: false,
);

CommandGroup buildAccountsGroup({
  required AccountService accounts,
  required ReconciliationService reconciliation,
  required BudgetLookup lookup,
}) {
  final accountParam = CommandParam.choice(
    name: 'account',
    description: CliStrings.paramAccount,
    valuesProvider: lookup.accountNames,
  );
  final unarchivedAccountParam = CommandParam.choice(
    name: 'account',
    description: CliStrings.paramAccount,
    valuesProvider: lookup.unarchivedAccountNames,
  );
  final investmentParam = CommandParam.choice(
    name: 'investment',
    description: CliStrings.paramInvestment,
    valuesProvider: lookup.investmentNames,
  );

  return CommandGroup(
    id: 'accounts',
    description: CliStrings.accountsGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'list',
        description: CliStrings.accountsListDescription,
        handler: (args, context) async {
          final statsById = {for (final stats in accounts.stats()) stats.accountId: stats};
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnName,
                CliStrings.columnBudget,
                CliStrings.columnInitialBalance,
                CliStrings.columnBalance,
                CliStrings.columnStartDate,
                CliStrings.columnNote,
                CliStrings.columnTransactions,
                CliStrings.columnLastUsed,
                CliStrings.columnLastImported,
                CliStrings.columnUnreconciled,
                CliStrings.columnClosingDay,
                CliStrings.columnAssetClasses,
                CliStrings.columnArchived,
              ],
              rows: [
                for (final account in accounts.list())
                  _accountRow(
                    account,
                    statsById[account.id] ??
                        AccountStats(accountId: account.id, balanceCents: account.initialBalanceCents),
                  ),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'create',
        description: CliStrings.accountsCreateDescription,
        params: const [
          CommandParam.text(name: 'name', description: CliStrings.paramAccount),
          CommandParam.text(name: 'start-date', description: CliStrings.paramStartDate),
          CommandParam.text(name: 'balance', description: CliStrings.paramInitialBalance, isRequired: false),
          CommandParam.boolean(name: 'on-budget', description: CliStrings.paramOnBudget, isRequired: false),
          CommandParam.integer(name: 'closing-day', description: CliStrings.paramClosingDay, isRequired: false),
          _noteParam,
          _showInBudgetParam,
        ],
        handler: (args, context) async {
          final balance = args.optionalText('balance');
          final balanceCents = balance == null ? 0 : Money.parseToCents(balance);
          if (balanceCents == null) {
            return invalidAmount(balance ?? '');
          }
          final result = accounts.create(
            name: args.text('name'),
            startDate: args.text('start-date'),
            onBudget: args.optionalBoolean('on-budget') ?? true,
            initialBalanceCents: balanceCents,
            closingDay: args.optionalInteger('closing-day'),
            note: args.optionalText('note') ?? '',
            showInBudget: args.optionalBoolean(_showInBudgetName) ?? true,
          );
          return dataResult(result, (account) => CliStrings.accountCreated(account.name));
        },
      ),
      CommandDescriptor(
        id: 'update',
        description: CliStrings.accountsUpdateDescription,
        params: [
          accountParam,
          const CommandParam.text(name: 'name', description: CliStrings.paramAccount, isRequired: false),
          const CommandParam.text(name: 'balance', description: CliStrings.paramInitialBalance, isRequired: false),
          _noteParam,
          _showInBudgetParam,
        ],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'));
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final balance = args.optionalText('balance');
          final balanceCents = balance == null ? null : Money.parseToCents(balance);
          if (balance != null && balanceCents == null) {
            return invalidAmount(balance);
          }
          final result = accounts.update(
            account.id,
            name: args.optionalText('name'),
            initialBalanceCents: balanceCents,
            note: args.optionalText('note'),
            showInBudget: args.optionalBoolean(_showInBudgetName),
          );
          return dataResult(result, (updated) => CliStrings.accountUpdated(updated.name));
        },
      ),
      CommandDescriptor(
        id: 'set-closing-day',
        description: CliStrings.accountsClosingDayDescription,
        params: [
          accountParam,
          const CommandParam.integer(
            name: 'closing-day',
            description: CliStrings.paramClosingDayClear,
            isRequired: false,
          ),
        ],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'));
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final result = accounts.setClosingDay(account.id, args.optionalInteger('closing-day'));
          return dataResult(result, (updated) => CliStrings.accountUpdated(updated.name));
        },
      ),
      CommandDescriptor(
        id: 'reconcile',
        description: CliStrings.accountsReconcileDescription,
        params: [
          unarchivedAccountParam,
          const CommandParam.text(name: 'balance', description: CliStrings.paramStatementBalance),
          const CommandParam.text(name: 'date', description: CliStrings.paramStatementDate),
          const CommandParam.boolean(name: 'adjust', description: CliStrings.paramAdjust, isRequired: false),
        ],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'), archived: false);
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final balance = args.text('balance');
          final balanceCents = Money.parseToCents(balance);
          if (balanceCents == null) {
            return invalidAmount(balance);
          }
          final date = args.text('date');
          final result = reconciliation.reconcile(
            accountId: account.id,
            statementBalanceCents: balanceCents,
            statementDate: date,
            adjust: args.optionalBoolean('adjust') ?? false,
          );
          return _reconciliationResult(result, account, date);
        },
      ),
      CommandDescriptor(
        id: 'reconcile-classes',
        description: CliStrings.accountsReconcileClassesDescription,
        params: [
          CommandParam.choice(
            name: 'investment',
            description: CliStrings.paramInvestment,
            valuesProvider: lookup.unarchivedInvestmentNames,
          ),
          CommandParam.textList(name: 'amounts', description: CliStrings.paramAssetAmounts(AssetClass.codes)),
          const CommandParam.text(name: 'date', description: CliStrings.paramStatementDate),
          const CommandParam.boolean(name: 'adjust', description: CliStrings.paramAdjust, isRequired: false),
        ],
        handler: (args, context) async {
          final found = lookup.investment(args.text('investment'));
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final date = args.text('date');
          final result = reconciliation.reconcileClasses(
            accountId: account.id,
            assetAmounts: args.textList('amounts'),
            statementDate: date,
            adjust: args.optionalBoolean('adjust') ?? false,
          );
          return _reconciliationResult(result, account, date);
        },
      ),
      CommandDescriptor(
        id: 'set-classes',
        description: CliStrings.accountsSetClassesDescription,
        params: [
          investmentParam,
          CommandParam.textList(
            name: _classesName,
            description: CliStrings.paramAssetClasses(AssetClass.codes),
            isRequired: false,
          ),
        ],
        handler: (args, context) async {
          final found = lookup.investment(args.text('investment'));
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final classes = args.has(_classesName) ? args.textList(_classesName) : const <String>[];
          return dataResult(
            accounts.setAssetClasses(account.id, classes),
            (updated) => CliStrings.accountUpdated(updated.name),
          );
        },
      ),
      CommandDescriptor(
        id: 'allocation',
        description: CliStrings.accountsAllocationDescription,
        handler: (args, context) async {
          final allocation = accounts.assetAllocation();
          return OpResult.okData(
            TableOutput(
              columns: const [CliStrings.columnAssetClass, CliStrings.columnAmount, CliStrings.columnShare],
              rows: [
                for (final line in allocation.lines)
                  CommandTableRow([
                    AssetStrings.nameOf(line.assetClass),
                    Money.formatCurrency(line.cents),
                    Money.formatPercent(allocation.rateOf(line)),
                  ]),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'archive',
        description: CliStrings.accountsArchiveDescription,
        params: [unarchivedAccountParam],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          final found = lookup.account(args.text('account'), archived: false);
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          return dataResult(accounts.archive(account.id), (archived) => CliStrings.accountArchived(archived.name));
        },
      ),
      CommandDescriptor(
        id: 'restore',
        description: CliStrings.accountsRestoreDescription,
        params: [
          CommandParam.choice(
            name: 'account',
            description: CliStrings.paramAccount,
            valuesProvider: lookup.archivedAccountNames,
          ),
        ],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'), archived: true);
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          return dataResult(accounts.restore(account.id), (restored) => CliStrings.accountRestored(restored.name));
        },
      ),
      CommandDescriptor(
        id: 'delete',
        description: CliStrings.accountsDeleteDescription,
        params: [accountParam],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          final found = lookup.account(args.text('account'));
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          return messageResult(accounts.delete(account.id), CliStrings.accountDeleted(account.name));
        },
      ),
      CommandDescriptor(
        id: 'net-worth',
        description: CliStrings.accountsNetWorthDescription,
        handler: (args, context) async {
          final netWorth = accounts.netWorth();
          return OpResult.okData(
            FieldsOutput([
              _moneyField(CliStrings.columnOnBudget, netWorth.onBudgetCents),
              _moneyField(CliStrings.columnOffBudget, netWorth.offBudgetCents),
              _moneyField(CliStrings.columnTotal, netWorth.totalCents),
            ]),
          );
        },
      ),
      CommandDescriptor(
        id: 'net-worth-year',
        description: CliStrings.accountsNetWorthYearDescription,
        params: const [CommandParam.text(name: 'year', description: CliStrings.paramYear)],
        handler: (args, context) async {
          final result = accounts.monthEndNetWorth(args.text('year'));
          final months = result.data;
          if (months == null) {
            return failureOf(result);
          }
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnMonth,
                CliStrings.columnOnBudget,
                CliStrings.columnOffBudget,
                CliStrings.columnTotal,
              ],
              rows: [for (final month in months) _netWorthRow(month)],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'investment-gains',
        description: CliStrings.accountsInvestmentGainsDescription,
        params: const [CommandParam.text(name: 'year', description: CliStrings.paramYear)],
        handler: (args, context) async {
          final year = args.text('year');
          final result = accounts.investmentGains(year);
          final gains = result.data;
          if (gains == null) {
            return failureOf(result);
          }
          return OpResult.okData(
            TableOutput(
              columns: [
                CliStrings.columnMonth,
                for (final account in gains.accounts) account.accountName,
                CliStrings.columnTotal,
              ],
              rows: [
                for (var month = 1; month <= BudgetMonth.monthsInYear; month++) _gainsRow(gains, year, month),
                CommandTableRow([
                  CliStrings.columnTotal,
                  for (final account in gains.accounts) Money.formatCurrency(account.totalCents),
                  Money.formatCurrency(gains.totalCents),
                ]),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'performance',
        description: CliStrings.accountsPerformanceDescription,
        params: [investmentParam],
        handler: (args, context) async {
          final found = lookup.investment(args.text('investment'));
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final result = accounts.performance(account.id);
          final performance = result.data;
          if (performance == null) {
            return failureOf(result);
          }
          final gainRate = performance.gainRate;
          return OpResult.okData(
            FieldsOutput([
              _moneyField(CliStrings.columnValue, performance.valueCents),
              _moneyField(CliStrings.columnPutIn, performance.putInCents),
              _moneyField(CliStrings.columnGain, performance.gainCents),
              CommandField(
                label: CliStrings.gainPercentLabel,
                value: gainRate == null ? '' : Money.formatPercent(gainRate),
              ),
            ]),
          );
        },
      ),
      CommandDescriptor(
        id: 'performance-months',
        description: CliStrings.accountsPerformanceMonthsDescription,
        params: [investmentParam],
        handler: (args, context) async {
          final found = lookup.investment(args.text('investment'));
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final result = accounts.performance(account.id);
          final performance = result.data;
          if (performance == null) {
            return failureOf(result);
          }
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnMonth,
                CliStrings.columnTransfers,
                CliStrings.columnGain,
                CliStrings.columnPutIn,
                CliStrings.columnValue,
              ],
              rows: [for (final month in performance.months) _performanceRow(month)],
            ),
          );
        },
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Reconciliation
// ---------------------------------------------------------------------------

OpResult<CommandOutput> _reconciliationResult(OpResult<ReconciliationResult> result, Account account, String date) {
  final summary = result.data;
  if (summary == null) {
    return failureOf(result);
  }
  if (!summary.isReconciled) {
    return OpResult.fail(
      code: OpErrorCode.notAllowed,
      message: CliStrings.reconcileMismatch(
        Money.formatCurrency(summary.statementBalanceCents),
        Money.formatCurrency(summary.accountBalanceCents),
        Money.formatCurrency(summary.differenceCents),
      ),
    );
  }
  final reconciled = CliStrings.accountReconciled(account.name, date, summary.lockedCount);
  return OpResult.okData(
    MessageOutput(
      summary.adjustmentCents == 0
          ? reconciled
          : '$reconciled ${CliStrings.adjustmentAdded(Money.formatCurrency(summary.adjustmentCents))}',
    ),
  );
}

// ---------------------------------------------------------------------------
// Rows
// ---------------------------------------------------------------------------

CommandTableRow _accountRow(Account account, AccountStats stats) {
  final lastUsed = stats.lastUsedMs;
  final lastImported = stats.lastImportedMs;
  return CommandTableRow([
    account.name,
    account.onBudget ? CliStrings.onBudgetLabel : CliStrings.offBudgetLabel,
    Money.formatCurrency(account.initialBalanceCents),
    Money.formatCurrency(stats.balanceCents),
    DayDate.format(account.startDate),
    account.note,
    stats.transactionCount.toString(),
    lastUsed == null ? '' : DayDate.format(lastUsed),
    lastImported == null ? '' : DayDate.format(lastImported),
    stats.unreconciledCount.toString(),
    account.closingDay?.toString() ?? '',
    AssetStrings.describe(account.assetSplit.allocate(stats.balanceCents)),
    account.archived ? CliStrings.yesLabel : '',
  ]);
}

CommandTableRow _netWorthRow(MonthNetWorth month) => CommandTableRow([
  month.month.toString(),
  Money.formatCurrency(month.netWorth.onBudgetCents),
  Money.formatCurrency(month.netWorth.offBudgetCents),
  Money.formatCurrency(month.netWorth.totalCents),
]);

CommandTableRow _gainsRow(InvestmentGains gains, String year, int month) => CommandTableRow([
  BudgetMonth(year: int.parse(year), month: month).toString(),
  for (final account in gains.accounts) Money.formatCurrency(account.centsAt(month)),
  Money.formatCurrency(gains.centsAt(month)),
]);

CommandTableRow _performanceRow(PerformanceMonth month) => CommandTableRow([
  month.month.toString(),
  Money.formatCurrency(month.transfersCents),
  Money.formatCurrency(month.gainCents),
  Money.formatCurrency(month.putInCents),
  Money.formatCurrency(month.valueCents),
]);

CommandField _moneyField(String label, int cents) => CommandField(label: label, value: Money.formatCurrency(cents));
