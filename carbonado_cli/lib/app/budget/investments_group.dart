import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/allocation_service.dart';
import 'package:carbonado_domain/api/deposit_limit_service.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/investment_status_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_args.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_results.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment/allocation.dart';
import 'package:carbonado_domain/dto/investment/allocation_target.dart';
import 'package:carbonado_domain/dto/investment/deposit_status.dart';
import 'package:carbonado_domain/dto/investment/investment_amount_input.dart';
import 'package:carbonado_domain/dto/investment/investment_position.dart';
import 'package:carbonado_domain/dto/investment/target_percent_input.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';

// ---------------------------------------------------------------------------
// /investments
// ---------------------------------------------------------------------------

const _tenthsPerUnit = 10;

const _isinParam = CommandParam.text(name: 'isin', description: CliStrings.paramIsin, isRequired: false);

CommandGroup buildInvestmentsGroup({
  required InvestmentService investments,
  required AllocationService allocation,
  required InvestmentStatusService status,
  required DepositLimitService limits,
  required BudgetLookup lookup,
}) {
  final accountParam = CommandParam.choice(
    name: 'account',
    description: CliStrings.paramAccount,
    valuesProvider: lookup.investmentAccountNames,
  );
  final holdingParam = CommandParam.choice(
    name: 'holding',
    description: CliStrings.paramHolding,
    valuesProvider: () => {
      for (final account in lookup.accounts.list())
        for (final holding in investments.list(account.id)) holding.name,
    }.toList(),
  );

  return CommandGroup(
    id: 'investments',
    description: CliStrings.investmentsGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'list',
        description: CliStrings.investmentsListDescription,
        params: const [
          CommandParam.text(name: 'month', description: CliStrings.paramHoldingMonth, isRequired: false),
          CommandParam.boolean(name: 'sold', description: CliStrings.paramIncludeSold, isRequired: false),
        ],
        handler: (args, context) async {
          final month = args.optionalText('month') ?? '${investments.currentMonth}';
          if (BudgetMonth.tryParse(month) == null) {
            return OpResult.fail(code: OpErrorCode.invalidValue, message: DateStrings.invalidBudgetMonth(month));
          }
          final rows = <CommandTableRow>[];
          for (final account in lookup.accounts.list()) {
            final positions = investments
                .listMonth(accountId: account.id, month: month, includeSold: args.optionalBoolean('sold') ?? false)
                .data!;
            rows.addAll([for (final position in positions) _holdingRow(account, position)]);
          }
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnHolding,
                CliStrings.columnAccount,
                CliStrings.columnInstitution,
                CliStrings.columnOwner,
                CliStrings.columnAssetClass,
                CliStrings.columnRisk,
                CliStrings.columnAmount,
                CliStrings.columnMonth,
                CliStrings.columnIsin,
              ],
              rows: rows,
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'create',
        description: CliStrings.investmentsCreateDescription,
        params: [
          accountParam,
          const CommandParam.text(name: 'name', description: CliStrings.paramHolding),
          CommandParam.choice(
            name: 'class',
            description: CliStrings.paramAssetClass,
            choices: InvestmentService.assetClasses,
          ),
          _isinParam,
        ],
        handler: (args, context) async {
          final found = lookup.investmentAccount(args.text('account'));
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final name = args.text('name');
          final result = investments.create(
            accountId: account.id,
            name: name,
            assetClass: args.text('class'),
            isin: args.optionalText('isin') ?? '',
          );
          return dataResult(result, (holding) => CliStrings.holdingCreated(holding.name));
        },
      ),
      CommandDescriptor(
        id: 'update',
        description: CliStrings.investmentsUpdateDescription,
        params: [
          accountParam,
          holdingParam,
          const CommandParam.text(name: 'name', description: CliStrings.paramHolding, isRequired: false),
          CommandParam.choice(
            name: 'class',
            description: CliStrings.paramAssetClass,
            choices: InvestmentService.assetClasses,
            isRequired: false,
          ),
          _isinParam,
        ],
        handler: (args, context) async {
          final found = _holding(investments, lookup, args, allowDuplicate: true);
          final holding = found.data;
          if (holding == null) {
            return failureOf(found);
          }
          final result = investments.update(
            holding.id,
            name: args.optionalText('name'),
            assetClass: args.optionalText('class'),
            isin: args.optionalText('isin'),
          );
          return dataResult(result, (updated) => CliStrings.holdingUpdated(updated.name));
        },
      ),
      CommandDescriptor(
        id: 'delete',
        description: CliStrings.investmentsDeleteDescription,
        params: [accountParam, holdingParam],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          final found = _holding(investments, lookup, args);
          final holding = found.data;
          if (holding == null) {
            return failureOf(found);
          }
          return messageResult(investments.delete(holding.id), CliStrings.holdingDeleted(holding.name));
        },
      ),
      CommandDescriptor(
        id: 'set-amount',
        description: CliStrings.investmentsSetAmountDescription,
        params: [
          accountParam,
          holdingParam,
          const CommandParam.text(name: 'month', description: CliStrings.paramMonth),
          const CommandParam.text(name: 'amount', description: CliStrings.paramHoldingAmount),
        ],
        handler: (args, context) async {
          final found = _holding(investments, lookup, args);
          final holding = found.data;
          if (holding == null) {
            return failureOf(found);
          }
          final amount = args.text('amount');
          final amountCents = Money.parseToCents(amount);
          if (amountCents == null) {
            return invalidAmount(amount);
          }
          final month = args.text('month');
          final result = investments.save(
            accountId: holding.accountId,
            month: month,
            amounts: [InvestmentAmountInput(investmentId: holding.id, amountCents: amountCents)],
          );
          return dataResult(
            result,
            (balance) => _withBalance(
              CliStrings.holdingAmountSet(holding.name, month),
              args.text('account'),
              month,
              balance.newBalanceCents,
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'sell',
        description: CliStrings.investmentsSellDescription,
        params: [
          accountParam,
          holdingParam,
          const CommandParam.text(name: 'month', description: CliStrings.paramMonth),
          const CommandParam.text(name: 'received', description: CliStrings.paramReceived),
          const CommandParam.boolean(name: 'part', description: CliStrings.paramSellPart, isRequired: false),
        ],
        handler: (args, context) async {
          final found = _holding(investments, lookup, args);
          final holding = found.data;
          if (holding == null) {
            return failureOf(found);
          }
          final received = args.text('received');
          final receivedCents = Money.parseToCents(received);
          if (receivedCents == null) {
            return invalidAmount(received);
          }
          final month = args.text('month');
          final isPart = args.optionalBoolean('part') ?? false;
          final result = investments.sell(
            investmentId: holding.id,
            month: month,
            receivedCents: receivedCents,
            sellAll: !isPart,
          );
          final amount = Money.formatCurrency(receivedCents);
          return dataResult(
            result,
            (balance) => _withBalance(
              isPart ? CliStrings.holdingPartSold(holding.name, amount) : CliStrings.holdingSold(holding.name, amount),
              args.text('account'),
              month,
              balance.newBalanceCents,
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'allocation',
        description: CliStrings.investmentsAllocationDescription,
        handler: (args, context) async {
          final current = allocation.current();
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnAssetClass,
                CliStrings.columnRisk,
                CliStrings.columnAmount,
                CliStrings.columnShare,
                CliStrings.columnTarget,
              ],
              rows: [for (final level in current.levels) _levelRow(level)],
              note: current.totalCents == 0 ? null : _allocationNote(current),
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'set-target',
        description: CliStrings.investmentsSetTargetDescription,
        params: [
          for (final assetClass in InvestmentService.assetClasses)
            CommandParam.integer(name: assetClass, description: CliStrings.paramTargetPercent, isRequired: false),
        ],
        handler: (args, context) async => _saveTarget(allocation, [
          for (final assetClass in InvestmentService.assetClasses)
            TargetPercentInput(assetClass: assetClass, percent: args.optionalInteger(assetClass) ?? 0),
        ]),
      ),
      CommandDescriptor(
        id: 'use-current-target',
        description: CliStrings.investmentsUseCurrentTargetDescription,
        handler: (args, context) async {
          if (allocation.current().totalCents == 0) {
            return OpResult.fail(code: OpErrorCode.notAllowed, message: CliStrings.currentTargetEmpty);
          }
          final current = allocation.startingTarget();
          return _saveTarget(allocation, [
            for (final assetClass in AssetClass.values)
              TargetPercentInput(assetClass: assetClass.name, percent: current.percentOf(assetClass)),
          ]);
        },
      ),
      CommandDescriptor(
        id: 'split',
        description: CliStrings.investmentsSplitDescription,
        params: const [CommandParam.text(name: 'amount', description: CliStrings.paramInvestAmount)],
        handler: (args, context) async {
          final amount = args.text('amount');
          final amountCents = Money.parseToCents(amount);
          if (amountCents == null) {
            return invalidAmount(amount);
          }
          final result = allocation.split(amountCents);
          final parts = result.data;
          if (parts == null) {
            return failureOf(result);
          }
          return OpResult.okData(
            TableOutput(
              columns: const [CliStrings.columnAssetClass, CliStrings.columnAmount],
              rows: [
                for (final part in parts)
                  CommandTableRow([part.assetClass.name, Money.formatCurrency(part.amountCents)]),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'classes',
        description: CliStrings.investmentsClassesDescription,
        handler: (args, context) async => OpResult.okData(
          TableOutput(
            columns: const [CliStrings.columnAssetClass, CliStrings.columnRisk, CliStrings.columnExplanation],
            rows: [
              for (final assetClass in AssetClass.values)
                CommandTableRow([
                  assetClass.name,
                  _riskLabel(assetClass),
                  InvestmentStrings.riskExplanations[assetClass.name]!,
                ]),
            ],
          ),
        ),
      ),
      CommandDescriptor(
        id: 'limits',
        description: CliStrings.investmentsLimitsDescription,
        handler: (args, context) async {
          final statuses = limits.list();
          final notes = [
            if (statuses.any((status) => status.needsOwner)) InvestmentStrings.depositOwnerNeeded,
            if (statuses.any((status) => status.needsPriorDeposits)) InvestmentStrings.priorDepositsNeeded,
          ];
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnAccount,
                CliStrings.columnOwner,
                CliStrings.columnDeposits,
                CliStrings.columnCounted,
                CliStrings.columnLimit,
                CliStrings.columnRoom,
                CliStrings.columnOpened,
                CliStrings.columnFiveYears,
              ],
              rows: [for (final status in statuses) _depositRow(status)],
              note: notes.isEmpty ? null : notes.join(' '),
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'status',
        description: CliStrings.investmentsStatusDescription,
        handler: (args, context) async {
          final reminder = status.monthlyReminder();
          return OpResult.okData(
            FieldsOutput([
              CommandField(label: CliStrings.cushionLabel, value: _cushionText(status)),
              CommandField(
                label: CliStrings.reminderLabel,
                value: InvestmentStrings.monthlyReminder(
                  '${reminder.month}',
                  reminder.updatedCount,
                  reminder.accountCount,
                ),
              ),
              for (final locked in status.lockedMonths())
                CommandField(
                  label: CliStrings.lockedMonthLabel,
                  value: InvestmentStrings.lockedMonth(
                    locked.accountName,
                    '${locked.month}',
                    Money.formatCurrency(locked.balanceCents),
                    Money.formatCurrency(locked.holdingsCents),
                  ),
                ),
            ]),
          );
        },
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

OpResult<Investment> _holding(
  InvestmentService investments,
  BudgetLookup lookup,
  CommandArgs args, {
  bool allowDuplicate = false,
}) {
  final found = lookup.investmentAccount(args.text('account'));
  final account = found.data;
  if (account == null) {
    return OpResult.fail(code: found.code!, message: found.message!);
  }
  final name = args.text('holding');
  final matches = investments.list(account.id).where((holding) => holding.name == name).toList();
  if (matches.isEmpty) {
    return OpResult.fail(code: OpErrorCode.notFound, message: CliStrings.holdingNotFound(name, account.name));
  }
  if (matches.length > 1 && !allowDuplicate) {
    return OpResult.fail(code: OpErrorCode.invalidValue, message: CliStrings.holdingAmbiguous(name, account.name));
  }
  return OpResult.okData(matches.first);
}

OpResult<CommandOutput> _saveTarget(AllocationService allocation, List<TargetPercentInput> percents) =>
    dataResult(allocation.setTarget(percents), (target) => CliStrings.targetSet(_targetText(target)));

String _targetText(AllocationTarget target) => [
  for (final assetClass in AssetClass.values)
    if (target.percentOf(assetClass) > 0) CliStrings.targetPart(assetClass.name, target.percentOf(assetClass)),
].join(', ');

String _withBalance(String message, String account, String month, int balanceCents) =>
    '$message ${CliStrings.holdingBalance(account, month, Money.formatCurrency(balanceCents))}';

String _riskLabel(AssetClass assetClass) => InvestmentStrings.riskLevels[assetClass.risk.name]!;

String _allocationNote(Allocation allocation) {
  final risks = allocation.risks;
  return '${CliStrings.investmentTotal(Money.formatCurrency(allocation.totalCents))} '
      '${InvestmentStrings.riskSummary(risks.lowPercent, risks.mediumPercent, risks.highPercent)}';
}

String _cushionText(InvestmentStatusService status) {
  final cushion = status.safetyCushion();
  if (cushion == null) {
    return CliStrings.cushionNotAvailable;
  }
  final tenths = cushion.coveredMonthTenths;
  return '${InvestmentStrings.safetyCushion(tenths ~/ _tenthsPerUnit, tenths % _tenthsPerUnit)} '
      '${InvestmentStrings.cushionBasis(cushion.basedOnMonths)}';
}

// ---------------------------------------------------------------------------
// Rows
// ---------------------------------------------------------------------------

CommandTableRow _holdingRow(Account account, InvestmentPosition position) {
  final holding = position.investment;
  final amountCents = position.amountCents;
  return CommandTableRow([
    holding.name,
    account.name,
    account.institution ?? '',
    account.owner ?? '',
    holding.assetClass.name,
    _riskLabel(holding.assetClass),
    amountCents == null ? '' : Money.formatCurrency(amountCents),
    position.amountMonth?.toString() ?? '',
    holding.isin ?? '',
  ]);
}

CommandTableRow _levelRow(AllocationLevel level) {
  final targetPercent = level.targetPercent;
  return CommandTableRow([
    level.assetClass.name,
    _riskLabel(level.assetClass),
    Money.formatCurrency(level.amountCents),
    CliStrings.percentTenths(level.shareTenths ~/ _tenthsPerUnit, level.shareTenths % _tenthsPerUnit),
    targetPercent == null ? '' : CliStrings.percent(targetPercent),
  ]);
}

CommandTableRow _depositRow(DepositStatus status) {
  final account = status.account;
  final openingDate = account.openingDate;
  final limit = Money.formatCurrency(status.limitCents);
  return CommandTableRow([
    account.name,
    account.owner ?? '',
    Money.formatCurrency(status.depositsCents),
    Money.formatCurrency(status.countedCents),
    status.isCombinedLimit ? CliStrings.combinedLimit(limit) : limit,
    status.remainingCents < 0
        ? InvestmentStrings.depositOver(Money.formatCurrency(-status.remainingCents))
        : InvestmentStrings.depositLeft(Money.formatCurrency(status.remainingCents)),
    openingDate == null ? '' : DayDate.format(openingDate),
    _fiveYearsText(status),
  ]);
}

String _fiveYearsText(DepositStatus status) {
  final date = status.fiveYearDate;
  final months = status.monthsToFiveYears;
  if (date == null || months == null) {
    return '';
  }
  return '${DayDate.format(date)}, ${months == 0 ? InvestmentStrings.fiveYearsReached : InvestmentStrings.fiveYearsIn(months)}';
}
