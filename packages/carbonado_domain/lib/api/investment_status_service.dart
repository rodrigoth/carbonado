import 'dart:math';

import 'package:carbonado_domain/api/investment_adjustments.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment/locked_month.dart';
import 'package:carbonado_domain/dto/investment/monthly_reminder.dart';
import 'package:carbonado_domain/dto/investment/safety_cushion.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/repository/local_store.dart';

// ---------------------------------------------------------------------------
// Investment status service
// ---------------------------------------------------------------------------

class InvestmentStatusService {
  static const int cushionMonths = 6;
  static const int _tenthsPerMonth = 10;

  final LocalStore _store;
  final InvestmentService _investments;

  InvestmentStatusService(this._store, this._investments);

  SafetyCushion? safetyCushion() {
    final livrets = [
      for (final account in _startedAccounts())
        if (account.accountType == AccountType.livret) account,
    ];
    final spending = _monthlySpending([for (final livret in livrets) livret.id]);
    if (livrets.isEmpty || spending.isEmpty) {
      return null;
    }
    final savingsCents = livrets.fold(
      0,
      (sum, account) =>
          sum + account.initialBalanceCents + _store.transactions.sumThrough(account.id, _investments.today),
    );
    final spentCents = spending.fold(0, (sum, cents) => sum + cents);
    return SafetyCushion(
      savingsCents: savingsCents,
      coveredMonthTenths: max(0, savingsCents) * spending.length * _tenthsPerMonth ~/ spentCents,
      basedOnMonths: spending.length,
    );
  }

  MonthlyReminder monthlyReminder() {
    final month = _investments.currentMonth;
    var updatedCount = 0;
    var accountCount = 0;
    for (final account in _store.accounts.getAll()) {
      final positions = _investments.listMonth(accountId: account.id, month: '$month').data!;
      final invested = positions.where((position) => position.investment.assetClass != AssetClass.cash);
      final isUpdated = (invested.isEmpty ? positions : invested).any((position) => position.amountMonth == month);
      if (isUpdated) updatedCount++;
      if (isUpdated || positions.any((position) => !position.isSold)) accountCount++;
    }
    return MonthlyReminder(month: month, updatedCount: updatedCount, accountCount: accountCount);
  }

  List<LockedMonth> lockedMonths() => InvestmentAdjustments(_store).lockedMonths();

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Iterable<Account> _startedAccounts() =>
      _store.accounts.getAll().where((account) => account.startDate <= _investments.today);

  List<int> _monthlySpending(List<String> livretIds) {
    final countedIds = {
      for (final category in _store.categories.getAll())
        if (category.type == CategoryType.expense || category.type == CategoryType.debt) category.id,
    };
    final firstFullKey = _firstFullMonthKey();
    final spending = <int>[];
    var month = _investments.currentMonth;
    for (var count = 0; count < cushionMonths; count++) {
      month = month.previous();
      if (month.sortKey < firstFullKey) break;
      final signedCents = _store.transactions
          .sumByCategory(month, exceptTransfersWith: livretIds)
          .where((amount) => countedIds.contains(amount.categoryId))
          .fold(0, (sum, amount) => sum + amount.amountCents);
      if (signedCents < 0) spending.add(-signedCents);
    }
    return spending;
  }

  int _firstFullMonthKey() => _startedAccounts()
      .where((account) => account.onBudget)
      .map(
        (account) => BudgetMonth.forDate(
          account.startDate - Duration.millisecondsPerDay,
          closingDay: account.closingDay,
        ).next().sortKey,
      )
      .fold(0, max);
}
