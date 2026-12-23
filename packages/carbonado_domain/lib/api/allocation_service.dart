import 'dart:math';

import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/budget_setting.dart';
import 'package:carbonado_domain/dto/investment/allocation.dart';
import 'package:carbonado_domain/dto/investment/allocation_target.dart';
import 'package:carbonado_domain/dto/investment/asset_class_amount.dart';
import 'package:carbonado_domain/dto/investment/target_percent_input.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/proportional_split.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Allocation service
// ---------------------------------------------------------------------------

class AllocationService {
  static const String targetKey = 'allocation_target';
  static const int _shareTotalTenths = 1000;

  final LocalStore _store;
  final LogService _log;
  final InvestmentService _investments;

  AllocationService(this._store, this._log, this._investments);

  Allocation current() {
    final holdings = _holdings();
    final amounts = _amountsOf(holdings);
    final shares = splitProportionally(_shareTotalTenths, amounts);
    final savedTarget = target();
    return Allocation(
      totalCents: _sum(amounts),
      levels: [
        for (final assetClass in AssetClass.values)
          AllocationLevel(
            assetClass: assetClass,
            amountCents: amounts[assetClass.index],
            shareTenths: shares[assetClass.index],
            targetPercent: savedTarget?.percentOf(assetClass),
          ),
      ],
      risks: _risksOf(amounts),
      holdings: holdings,
    );
  }

  // ---------------------------------------------------------------------------
  // Target
  // ---------------------------------------------------------------------------

  AllocationTarget? target() {
    final setting = _store.budgetSettings.getById(targetKey);
    return setting == null ? null : AllocationTarget.tryParse(setting.value);
  }

  AllocationTarget startingTarget() =>
      AllocationTarget(splitProportionally(AllocationTarget.percentTotal, _amountsOf(_holdings())));

  OpResult<AllocationTarget> setTarget(List<TargetPercentInput> inputs) {
    final percents = List.filled(AssetClass.values.length, 0);
    final given = <AssetClass>{};
    for (final input in inputs) {
      final assetClass = AssetClass.values.asNameMap()[input.assetClass.trim()];
      if (assetClass == null) {
        return _invalid(
          InvestmentStrings.unknownAssetClass(input.assetClass, InvestmentService.assetClasses),
          'Target rejected: unknown asset class "${input.assetClass}"',
        );
      }
      if (!given.add(assetClass)) {
        return _invalid(InvestmentStrings.targetDuplicate, 'Target rejected: ${assetClass.name} is given twice');
      }
      if (input.percent < 0 || input.percent > AllocationTarget.percentTotal) {
        return _invalid(InvestmentStrings.targetOutOfRange, 'Target rejected: ${assetClass.name} ${input.percent}');
      }
      percents[assetClass.index] = input.percent;
    }
    final total = _sum(percents);
    if (total != AllocationTarget.percentTotal) {
      return _invalid(InvestmentStrings.targetTotal(total), 'Target rejected: total $total');
    }
    final newTarget = AllocationTarget(percents);
    return runWrite(_log, 'Target set $newTarget', () {
      _store.budgetSettings.save(BudgetSetting(key: targetKey, value: '$newTarget'));
      return newTarget;
    });
  }

  // ---------------------------------------------------------------------------
  // Monthly split
  // ---------------------------------------------------------------------------

  OpResult<List<AssetClassAmount>> split(int amountCents) {
    final savedTarget = target();
    if (savedTarget == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: InvestmentStrings.targetMissing,
        detail: 'Split rejected: no target',
      );
    }
    if (amountCents <= 0) {
      return _invalid(InvestmentStrings.splitAmountNotPositive, 'Split rejected: amount $amountCents');
    }
    final amounts = _amountsOf(_holdings());
    final newTotal = _sum(amounts) + amountCents;
    final gaps = [
      for (final assetClass in AssetClass.values)
        max(
          0,
          newTotal * savedTarget.percentOf(assetClass) - amounts[assetClass.index] * AllocationTarget.percentTotal,
        ),
    ];
    final parts = splitProportionally(amountCents, gaps);
    return OpResult.okData([
      for (final assetClass in AssetClass.values)
        AssetClassAmount(assetClass: assetClass, amountCents: parts[assetClass.index]),
    ]);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  List<AllocationHolding> _holdings() => [
    for (final account in _store.accounts.getAll())
      for (final position in _investments.listMonth(accountId: account.id, month: '${_investments.currentMonth}').data!)
        if ((position.amountCents ?? 0) > 0) AllocationHolding(account: account, position: position),
  ];

  List<int> _amountsOf(List<AllocationHolding> holdings) {
    final amounts = List.filled(AssetClass.values.length, 0);
    for (final holding in holdings) {
      amounts[holding.position.investment.assetClass.index] += holding.position.amountCents!;
    }
    return amounts;
  }

  RiskSummary _risksOf(List<int> amounts) {
    int amountOf(Set<RiskLevel> levels) => _sum([
      for (final assetClass in AssetClass.values)
        if (levels.contains(assetClass.risk)) amounts[assetClass.index],
    ]);

    final percents = splitProportionally(AllocationTarget.percentTotal, [
      amountOf({RiskLevel.veryLow, RiskLevel.low}),
      amountOf({RiskLevel.medium}),
      amountOf({RiskLevel.high, RiskLevel.veryHigh}),
    ]);
    return RiskSummary(lowPercent: percents[0], mediumPercent: percents[1], highPercent: percents[2]);
  }

  int _sum(List<int> values) => values.fold(0, (sum, value) => sum + value);

  OpResult<T> _invalid<T>(String message, String detail) =>
      failWithLog(_log, code: OpErrorCode.invalidValue, message: message, detail: detail);
}
