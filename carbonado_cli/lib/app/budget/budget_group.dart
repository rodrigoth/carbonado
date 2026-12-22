import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/month_summary.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/util/money.dart';

// ---------------------------------------------------------------------------
// /budget
// ---------------------------------------------------------------------------

const _monthParam = CommandParam.text(name: 'month', description: CliStrings.paramMonth);
const _yearParam = CommandParam.text(name: 'year', description: CliStrings.paramYear);

CommandGroup buildBudgetGroup({required BudgetService budget}) {
  return CommandGroup(
    id: 'budget',
    description: CliStrings.budgetGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'categories',
        description: CliStrings.budgetCategoriesDescription,
        params: const [_monthParam],
        handler: (args, context) async {
          final result = budget.month(args.text('month'));
          final summary = result.data;
          if (summary == null) {
            return failureOf(result);
          }
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnCategory,
                CliStrings.columnType,
                CliStrings.columnPlanned,
                CliStrings.columnReal,
                CliStrings.columnRemaining,
              ],
              rows: [
                for (final line in summary.lines)
                  _amountRow(line.name, line.type.name, line.plannedCents, line.realCents, line.remainingCents),
                for (final type in CategoryType.values)
                  _totalsRow(type, switch (type) {
                    CategoryType.income => summary.income,
                    CategoryType.debt => summary.debt,
                    CategoryType.expense => summary.expense,
                    CategoryType.saving => summary.saving,
                  }),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'summary',
        description: CliStrings.budgetSummaryDescription,
        params: const [_monthParam],
        handler: (args, context) async {
          final result = budget.month(args.text('month'));
          final summary = result.data;
          if (summary == null) {
            return failureOf(result);
          }
          return OpResult.okData(
            FieldsOutput([
              CommandField(label: CliStrings.monthLabel, value: summary.month.toString()),
              _moneyField(CliStrings.carryInLabel, summary.carryInCents),
              _moneyField(CliStrings.startingBalancesLabel, summary.startingBalancesCents),
              _moneyField(CliStrings.incomeLabel, summary.income.realCents),
              _moneyField(CliStrings.debtLabel, summary.debt.realCents),
              _moneyField(CliStrings.expensesLabel, summary.expense.realCents),
              _moneyField(CliStrings.savingsLabel, summary.saving.realCents),
              _moneyField(CliStrings.adjustmentsLabel, summary.adjustmentsCents),
              _moneyField(CliStrings.leftoverLabel, summary.leftoverCents),
            ]),
          );
        },
      ),
      CommandDescriptor(
        id: 'year',
        description: CliStrings.budgetYearDescription,
        params: const [_yearParam],
        handler: (args, context) async {
          final result = budget.year(args.text('year'));
          final overview = result.data;
          if (overview == null) {
            return failureOf(result);
          }
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnCategory,
                CliStrings.columnType,
                CliStrings.columnMonth,
                CliStrings.columnPlanned,
                CliStrings.columnReal,
                CliStrings.columnRemaining,
              ],
              rows: [
                for (final line in overview.lines)
                  for (final amount in line.months)
                    if (amount.plannedCents != 0 || amount.realCents != 0)
                      _monthRow(
                        line.name,
                        line.type.name,
                        BudgetMonth(year: overview.year, month: amount.month).toString(),
                        PlanTotals(type: line.type, plannedCents: amount.plannedCents, realCents: amount.realCents),
                      ),
                for (final type in CategoryType.values)
                  _monthRow(CliStrings.totalLabel(type.name), '', '', overview.totals(type)),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'years',
        description: CliStrings.budgetYearsDescription,
        handler: (args, context) async => OpResult.okData(
          TableOutput(
            columns: const [CliStrings.columnYear],
            rows: [for (final year in budget.years()) CommandTableRow(['$year'])],
          ),
        ),
      ),
    ],
  );
}

CommandTableRow _amountRow(String label, String type, int plannedCents, int realCents, int remainingCents) =>
    CommandTableRow([label, type, Money.formatCurrency(plannedCents), Money.formatCurrency(realCents), Money.formatCurrency(remainingCents)]);

CommandTableRow _totalsRow(CategoryType type, PlanTotals totals) =>
    _amountRow(CliStrings.totalLabel(type.name), '', totals.plannedCents, totals.realCents, totals.remainingCents);

CommandTableRow _monthRow(String label, String type, String month, PlanTotals totals) => CommandTableRow([
  label,
  type,
  month,
  Money.formatCurrency(totals.plannedCents),
  Money.formatCurrency(totals.realCents),
  Money.formatCurrency(totals.remainingCents),
]);

CommandField _moneyField(String label, int cents) => CommandField(label: label, value: Money.formatCurrency(cents));
