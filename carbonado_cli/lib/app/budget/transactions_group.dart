import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/command/command_args.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_results.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';

// ---------------------------------------------------------------------------
// /transactions
// ---------------------------------------------------------------------------

const _idParam = CommandParam.text(name: 'id', description: CliStrings.paramTransactionId);
const _dateParam = CommandParam.text(name: 'date', description: CliStrings.paramDate);
const _payeeParam = CommandParam.text(name: 'payee', description: CliStrings.paramPayee, isRequired: false);
const _notesParam = CommandParam.text(name: 'notes', description: CliStrings.paramNotes, isRequired: false);
const _monthParam = CommandParam.text(name: 'month', description: CliStrings.paramBudgetMonth, isRequired: false);

CommandGroup buildTransactionsGroup({
  required TransactionService transactions,
  required ReconciliationService reconciliation,
  required BudgetLookup lookup,
}) {
  CommandParam accountParam(String name, String description) =>
      CommandParam.choice(name: name, description: description, valuesProvider: lookup.unarchivedAccountNames);

  final categoryParam = CommandParam.choice(
    name: 'category',
    description: CliStrings.paramCategory,
    valuesProvider: lookup.unarchivedCategoryNames,
    isRequired: false,
  );

  return CommandGroup(
    id: 'transactions',
    description: CliStrings.transactionsGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'list',
        description: CliStrings.transactionsListDescription,
        params: [
          CommandParam.choice(
            name: 'account',
            description: CliStrings.paramAccount,
            valuesProvider: lookup.accountNames,
          ),
        ],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'));
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final accountNames = lookup.accountNamesById();
          final categoryNames = lookup.categoryNamesById();
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnId,
                CliStrings.columnDate,
                CliStrings.columnMonth,
                CliStrings.columnPayee,
                CliStrings.columnCategory,
                CliStrings.columnTransfer,
                CliStrings.columnAmount,
                CliStrings.columnReconciled,
              ],
              rows: [
                for (final transaction in transactions.listByAccount(account.id))
                  CommandTableRow([
                    transaction.id,
                    DayDate.format(transaction.dateOccurred),
                    BudgetMonth(year: transaction.budgetYear, month: transaction.budgetMonth).toString(),
                    transaction.payee,
                    categoryNames[transaction.categoryId] ?? '',
                    accountNames[transaction.transferAccountId] ?? '',
                    Money.formatCurrency(transaction.amountCents),
                    transaction.isReconciled ? CliStrings.yesLabel : '',
                  ]),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'create',
        description: CliStrings.transactionsCreateDescription,
        params: [
          accountParam('account', CliStrings.paramAccount),
          const CommandParam.text(name: 'amount', description: CliStrings.paramAmount),
          _dateParam,
          categoryParam,
          _payeeParam,
          _notesParam,
          _monthParam,
        ],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'), archived: false);
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final amount = args.text('amount');
          final amountCents = Money.parseToCents(amount);
          if (amountCents == null) {
            return invalidAmount(amount);
          }
          final category = _optionalCategory(lookup, args);
          if (category != null && !category.ok) {
            return failureOf(category);
          }
          final result = transactions.create(
            accountId: account.id,
            amountCents: amountCents,
            date: args.text('date'),
            categoryId: category?.data?.id,
            payee: args.optionalText('payee') ?? '',
            notes: args.optionalText('notes') ?? '',
            budgetMonth: args.optionalText('month'),
          );
          return dataResult(result, (transaction) => CliStrings.transactionCreated(transaction.id));
        },
      ),
      CommandDescriptor(
        id: 'transfer',
        description: CliStrings.transactionsTransferDescription,
        params: [
          accountParam('from', CliStrings.paramFromAccount),
          accountParam('to', CliStrings.paramToAccount),
          const CommandParam.text(name: 'amount', description: CliStrings.paramTransferAmount),
          _dateParam,
          categoryParam,
          _payeeParam,
          _notesParam,
          _monthParam,
        ],
        handler: (args, context) async {
          final foundFrom = lookup.account(args.text('from'), archived: false);
          final from = foundFrom.data;
          if (from == null) {
            return failureOf(foundFrom);
          }
          final foundTo = lookup.account(args.text('to'), archived: false);
          final to = foundTo.data;
          if (to == null) {
            return failureOf(foundTo);
          }
          final amount = args.text('amount');
          final amountCents = Money.parseToCents(amount);
          if (amountCents == null) {
            return invalidAmount(amount);
          }
          final category = _optionalCategory(lookup, args);
          if (category != null && !category.ok) {
            return failureOf(category);
          }
          final result = transactions.createTransfer(
            fromAccountId: from.id,
            toAccountId: to.id,
            amountCents: amountCents,
            date: args.text('date'),
            categoryId: category?.data?.id,
            payee: args.optionalText('payee') ?? '',
            notes: args.optionalText('notes') ?? '',
            budgetMonth: args.optionalText('month'),
          );
          return dataResult(result, (pair) => CliStrings.transferCreated(pair.first.id, pair.last.id));
        },
      ),
      CommandDescriptor(
        id: 'update',
        description: CliStrings.transactionsUpdateDescription,
        params: [
          _idParam,
          const CommandParam.text(name: 'amount', description: CliStrings.paramAmount, isRequired: false),
          const CommandParam.text(name: 'date', description: CliStrings.paramDate, isRequired: false),
          categoryParam,
          _payeeParam,
          _notesParam,
          _monthParam,
        ],
        handler: (args, context) async {
          final amount = args.optionalText('amount');
          final amountCents = amount == null ? null : Money.parseToCents(amount);
          if (amount != null && amountCents == null) {
            return invalidAmount(amount);
          }
          final category = _optionalCategory(lookup, args);
          if (category != null && !category.ok) {
            return failureOf(category);
          }
          final result = transactions.update(
            args.text('id'),
            amountCents: amountCents,
            date: args.optionalText('date'),
            categoryId: category?.data?.id,
            payee: args.optionalText('payee'),
            notes: args.optionalText('notes'),
            budgetMonth: args.optionalText('month'),
          );
          return dataResult(result, (transaction) => CliStrings.transactionUpdated(transaction.id));
        },
      ),
      CommandDescriptor(
        id: 'unlock',
        description: CliStrings.transactionsUnlockDescription,
        params: const [_idParam],
        handler: (args, context) async {
          final result = reconciliation.unlock(args.text('id'));
          return dataResult(result, (transaction) => CliStrings.transactionUnlocked(transaction.id));
        },
      ),
      CommandDescriptor(
        id: 'delete',
        description: CliStrings.transactionsDeleteDescription,
        params: const [_idParam],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          final id = args.text('id');
          return messageResult(transactions.delete(id), CliStrings.transactionDeleted(id));
        },
      ),
    ],
  );
}

OpResult<Category>? _optionalCategory(BudgetLookup lookup, CommandArgs args) {
  final name = args.optionalText('category');
  return name == null ? null : lookup.category(name, archived: false);
}
