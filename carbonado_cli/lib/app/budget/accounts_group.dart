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
import 'package:carbonado_domain/dto/account_stats.dart';
import 'package:carbonado_domain/dto/net_worth.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';

// ---------------------------------------------------------------------------
// /accounts
// ---------------------------------------------------------------------------

const _noteParam = CommandParam.text(name: 'note', description: CliStrings.paramAccountNote, isRequired: false);
const _showInBudgetName = 'show-in-budget';
const _showInBudgetParam = CommandParam.boolean(
  name: _showInBudgetName,
  description: CliStrings.paramShowInBudget,
  isRequired: false,
);

const _institutionParam = CommandParam.text(
  name: 'institution',
  description: CliStrings.paramInstitution,
  isRequired: false,
);
const _ownerParam = CommandParam.text(name: 'owner', description: CliStrings.paramOwner, isRequired: false);

const _openingDateParam = CommandParam.text(
  name: 'opening-date',
  description: CliStrings.paramOpeningDate,
  isRequired: false,
);
const _priorDepositsParam = CommandParam.text(
  name: 'prior-deposits',
  description: CliStrings.paramPriorDeposits,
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
  final typeParam = CommandParam.choice(
    name: 'type',
    description: CliStrings.paramAccountType,
    choices: AccountService.types,
    isRequired: false,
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
                CliStrings.columnType,
                CliStrings.columnTransactions,
                CliStrings.columnLastUsed,
                CliStrings.columnLastImported,
                CliStrings.columnUnreconciled,
                CliStrings.columnClosingDay,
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
        params: [
          const CommandParam.text(name: 'name', description: CliStrings.paramAccount),
          const CommandParam.text(name: 'start-date', description: CliStrings.paramStartDate),
          const CommandParam.text(name: 'balance', description: CliStrings.paramInitialBalance, isRequired: false),
          const CommandParam.boolean(name: 'on-budget', description: CliStrings.paramOnBudget, isRequired: false),
          const CommandParam.integer(name: 'closing-day', description: CliStrings.paramClosingDay, isRequired: false),
          _noteParam,
          _showInBudgetParam,
          typeParam,
          _institutionParam,
          _ownerParam,
          _openingDateParam,
          _priorDepositsParam,
        ],
        handler: (args, context) async {
          final balance = args.optionalText('balance');
          final balanceCents = balance == null ? 0 : Money.parseToCents(balance);
          if (balanceCents == null) {
            return invalidAmount(balance ?? '');
          }
          final prior = args.optionalText('prior-deposits');
          final priorCents = prior == null ? null : Money.parseToCents(prior);
          if (prior != null && priorCents == null) {
            return invalidAmount(prior);
          }
          final result = accounts.create(
            name: args.text('name'),
            startDate: args.text('start-date'),
            onBudget: args.optionalBoolean('on-budget') ?? true,
            initialBalanceCents: balanceCents,
            closingDay: args.optionalInteger('closing-day'),
            note: args.optionalText('note') ?? '',
            showInBudget: args.optionalBoolean(_showInBudgetName) ?? true,
            accountType: args.optionalText('type'),
            institution: args.optionalText('institution'),
            owner: args.optionalText('owner'),
            openingDate: args.optionalText('opening-date'),
            priorDepositsCents: priorCents,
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
          typeParam,
          _institutionParam,
          _ownerParam,
          _openingDateParam,
          _priorDepositsParam,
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
          final prior = args.optionalText('prior-deposits');
          final priorCents = prior == null ? null : Money.parseToCents(prior);
          if (prior != null && priorCents == null) {
            return invalidAmount(prior);
          }
          final result = accounts.update(
            account.id,
            name: args.optionalText('name'),
            initialBalanceCents: balanceCents,
            note: args.optionalText('note'),
            showInBudget: args.optionalBoolean(_showInBudgetName),
            accountType: args.optionalText('type'),
            institution: args.optionalText('institution'),
            owner: args.optionalText('owner'),
            openingDate: args.optionalText('opening-date'),
            priorDepositsCents: priorCents,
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
          accountParam,
          const CommandParam.text(name: 'balance', description: CliStrings.paramStatementBalance),
          const CommandParam.text(name: 'date', description: CliStrings.paramStatementDate),
          const CommandParam.boolean(name: 'adjust', description: CliStrings.paramAdjust, isRequired: false),
        ],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'));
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
    ],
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
    account.accountType?.name ?? '',
    stats.transactionCount.toString(),
    lastUsed == null ? '' : DayDate.format(lastUsed),
    lastImported == null ? '' : DayDate.format(lastImported),
    stats.unreconciledCount.toString(),
    account.closingDay?.toString() ?? '',
  ]);
}

CommandTableRow _netWorthRow(MonthNetWorth month) => CommandTableRow([
  month.month.toString(),
  Money.formatCurrency(month.netWorth.onBudgetCents),
  Money.formatCurrency(month.netWorth.offBudgetCents),
  Money.formatCurrency(month.netWorth.totalCents),
]);

CommandField _moneyField(String label, int cents) => CommandField(label: label, value: Money.formatCurrency(cents));
