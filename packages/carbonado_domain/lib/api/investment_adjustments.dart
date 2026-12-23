import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment/locked_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/entities/investment_amount.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/id_generator.dart';

// ---------------------------------------------------------------------------
// Balance adjustments of the holdings
// ---------------------------------------------------------------------------

class InvestmentAdjustments {
  static const String _idSeparator = ':';

  final LocalStore _store;
  final DateTime Function() _now;

  InvestmentAdjustments(this._store, {this._now = DateTime.now});

  int get today {
    final now = _now();
    return DateTime.utc(now.year, now.month, now.day).millisecondsSinceEpoch;
  }

  bool isAdjustment(Transaction transaction) =>
      transaction.isSystem &&
      _store.investmentAmounts
          .monthsOf(transaction.accountId)
          .any((month) => _adjustmentId(transaction.accountId, month) == transaction.id);

  // ---------------------------------------------------------------------------
  // Recalculation
  // ---------------------------------------------------------------------------

  void recalculateAll() {
    _restoreLocked();
    for (final account in _store.accounts.getAll()) {
      recalculate(account);
    }
  }

  void recalculateAccounts(Set<String> accountIds) {
    for (final account in _store.accounts.getAll()) {
      if (accountIds.contains(account.id)) recalculate(account);
    }
  }

  void recalculate(Account account, {BudgetMonth? entered, bool releaseHidden = false}) {
    final months = _store.investmentAmounts.monthsOf(account.id);
    final amounts = _store.investmentAmounts.byAccount(account.id);
    final withAmounts = {for (final amount in amounts) _monthOf(amount)};
    final adjustments = [for (final month in months) _adjustment(account, month)];
    for (final (index, month) in months.indexed) {
      final existing = adjustments[index];
      if (existing != null && existing.isReconciled && !(releaseHidden && existing.deleted)) continue;
      if (existing == null && !withAmounts.contains(month)) continue;
      final dateMs = existing == null || month == entered ? entryDate(month) : existing.dateOccurred;
      final laterCents = adjustments
          .skip(index)
          .nonNulls
          .where((other) => !other.deleted && other.dateOccurred <= dateMs)
          .fold(0, (sum, other) => sum + other.amountCents);
      final amountCents = withAmounts.contains(month)
          ? totalAt(amounts, month) - balanceThrough(account, dateMs) + laterCents
          : 0;
      final adjustment =
          existing ??
          Transaction(
            id: _adjustmentId(account.id, month),
            accountId: account.id,
            payee: InvestmentStrings.adjustmentPayee,
            amountCents: amountCents,
            dateOccurred: dateMs,
            budgetMonth: month.month,
            budgetYear: month.year,
            isSystem: true,
          );
      _store.transactions.save(
        adjustment.copyWith(
          amountCents: amountCents,
          dateOccurred: dateMs,
          isReconciled: false,
          deleted: amountCents == 0,
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Reconciled months
  // ---------------------------------------------------------------------------

  int lockThrough(Account account, int dateMs) {
    final withAmounts = {for (final amount in _store.investmentAmounts.byAccount(account.id)) _monthOf(amount)};
    final unlocked = [
      for (final month in _store.investmentAmounts.monthsOf(account.id))
        if (_adjustment(account, month) case final adjustment?
            when !adjustment.isReconciled &&
                adjustment.dateOccurred <= dateMs &&
                (!adjustment.deleted || withAmounts.contains(month)))
          adjustment,
    ];
    for (final adjustment in unlocked) {
      _store.transactions.saveWhole(adjustment.copyWith(isReconciled: true, deleted: false));
    }
    return unlocked.where((adjustment) => adjustment.deleted).length;
  }

  bool isLockedFrom(Account account, BudgetMonth from) => _store.investmentAmounts
      .monthsOf(account.id)
      .where((month) => month.sortKey >= from.sortKey)
      .map((month) => _adjustment(account, month))
      .any((adjustment) => adjustment != null && !adjustment.deleted && adjustment.isReconciled);

  List<LockedMonth> lockedMonths() => [
    for (final account in _store.accounts.getAll())
      if (_store.investmentAmounts.byAccount(account.id) case final amounts)
        for (final month in _store.investmentAmounts.monthsOf(account.id))
          if (_adjustment(account, month) case final adjustment? when adjustment.isReconciled)
            if (balanceThrough(account, adjustment.dateOccurred) != totalAt(amounts, month))
              LockedMonth(
                accountName: account.name,
                month: month,
                balanceCents: balanceThrough(account, adjustment.dateOccurred),
                holdingsCents: totalAt(amounts, month),
              ),
  ];

  void _restoreLocked() {
    final locked = [
      for (final account in _store.accounts.getAll())
        for (final month in _store.investmentAmounts.monthsOf(account.id))
          if (_adjustment(account, month) case final adjustment? when adjustment.isReconciled) adjustment,
    ];
    if (locked.isEmpty) return;
    final recorded = _store.transactions.whenReconciled([for (final adjustment in locked) adjustment.id]);
    for (final adjustment in locked) {
      final original = recorded[adjustment.id];
      if (original == null) continue;
      _store.transactions.save(
        adjustment.copyWith(
          amountCents: original.amountCents,
          dateOccurred: original.dateOccurred,
          deleted: original.deleted,
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // Cash
  // ---------------------------------------------------------------------------

  List<Investment> holdingsOf(String accountId) =>
      _store.investments.query('deleted = 0 AND account_id = ? ORDER BY name COLLATE NOCASE', [accountId]);

  Investment? cashOf(String accountId) =>
      holdingsOf(accountId).where((holding) => holding.assetClass == AssetClass.cash).firstOrNull;

  Investment newCash(Account account) {
    final isNameTaken = holdingsOf(
      account.id,
    ).any((holding) => holding.name.toLowerCase() == InvestmentStrings.cashName.toLowerCase());
    return Investment(
      id: newId(),
      accountId: account.id,
      name: isNameTaken ? InvestmentStrings.cashNameOf(account.name) : InvestmentStrings.cashName,
      assetClass: AssetClass.cash,
    );
  }

  // ---------------------------------------------------------------------------
  // Balances
  // ---------------------------------------------------------------------------

  int balanceThrough(Account account, int dateMs) =>
      account.initialBalanceCents + _store.transactions.sumThrough(account.id, dateMs);

  int totalAt(List<InvestmentAmount> amounts, BudgetMonth month) => {
    for (final amount in amounts) amount.investmentId,
  }.fold(0, (total, id) => total + (amountAt(id, amounts, month)?.amountCents ?? 0));

  InvestmentAmount? amountAt(String investmentId, List<InvestmentAmount> amounts, BudgetMonth month) {
    InvestmentAmount? latest;
    for (final amount in amounts) {
      if (amount.investmentId != investmentId || _monthOf(amount).sortKey > month.sortKey) continue;
      if (latest == null || _monthOf(amount).sortKey > _monthOf(latest).sortKey) latest = amount;
    }
    return latest;
  }

  int entryDate(BudgetMonth month) => min(today, DateTime.utc(month.year, month.month + 1, 0).millisecondsSinceEpoch);

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  BudgetMonth _monthOf(InvestmentAmount amount) => BudgetMonth(year: amount.year, month: amount.month);

  Transaction? _adjustment(Account account, BudgetMonth month) =>
      _store.transactions.getById(_adjustmentId(account.id, month));

  String _adjustmentId(String accountId, BudgetMonth month) =>
      sha256.convert(utf8.encode('$accountId$_idSeparator$month')).toString();
}
