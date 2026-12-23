import 'dart:math';

import 'package:carbonado_domain/api/investment_adjustments.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/investment_amount.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';

// ---------------------------------------------------------------------------
// Cash moved by the transfers
// ---------------------------------------------------------------------------

class InvestmentTransfers {
  final LocalStore _store;
  final InvestmentAdjustments _adjustments;

  const InvestmentTransfers(this._store, this._adjustments);

  int? availableCash(Account account, int dateMs) {
    final month = BudgetMonth.forDate(dateMs);
    final amounts = _store.investmentAmounts.byAccount(account.id);
    if (!_hasAmounts(amounts, month)) return null;

    final cash = _adjustments.cashOf(account.id);
    final isSellable = InvestmentService.sellableTypes.contains(account.accountType);
    if (!isSellable && (cash == null || account.accountType != AccountType.livret)) return null;

    return cash == null ? 0 : _centsAt(cash.id, amounts, month);
  }

  String? move(Account account, {required int dateMs, required int cents}) {
    if (dateMs > _adjustments.today) return null;
    final available = availableCash(account, dateMs);
    if (available == null || available + cents < 0) return null;

    final cash = _adjustments.cashOf(account.id) ?? _store.investments.save(_adjustments.newCash(account));
    _save(account.id, cash.id, BudgetMonth.forDate(dateMs), available + cents);
    return cash.id;
  }

  bool change(Transaction side, int cents) {
    final investmentId = side.investmentId;
    if (investmentId == null || cents == 0 || _store.investments.getById(investmentId)!.deleted) return true;
    final month = BudgetMonth.forDate(side.dateOccurred);
    final amounts = _store.investmentAmounts.byAccount(side.accountId);
    if (!_hasAmounts(amounts, month)) return true;

    final newCents = _centsAt(investmentId, amounts, month) + cents;
    _save(side.accountId, investmentId, month, max(0, newCents));
    return newCents >= 0;
  }

  Transaction reschedule(Transaction side, int dateMs) {
    final investmentId = side.investmentId;
    final moved = side.copyWith(dateOccurred: dateMs);
    if (investmentId == null) return moved;
    if (dateMs > _adjustments.today) {
      change(side, -side.amountCents);
      return moved.linkedTo(null);
    }

    final from = BudgetMonth.forDate(side.dateOccurred);
    final to = BudgetMonth.forDate(dateMs);
    if (to.sortKey < from.sortKey) {
      change(moved, side.amountCents);
    } else if (to.sortKey > from.sortKey && !_store.investments.getById(investmentId)!.deleted) {
      final amounts = _store.investmentAmounts.byAccount(side.accountId);
      _save(side.accountId, investmentId, to, _centsAt(investmentId, amounts, to));
      change(side, -side.amountCents);
    }
    return moved;
  }

  bool hasLaterAmounts(Transaction side) {
    final month = BudgetMonth.forDate(side.dateOccurred);
    return side.investmentId != null &&
        _store.investmentAmounts.byAccount(side.accountId).any((amount) => amount.period.sortKey > month.sortKey);
  }

  void recalculate(Transaction side) => _adjustments.recalculate(
    _store.accounts.getById(side.accountId)!,
    entered: side.investmentId == null ? null : BudgetMonth.forDate(side.dateOccurred),
  );

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  bool _hasAmounts(List<InvestmentAmount> amounts, BudgetMonth month) =>
      amounts.any((amount) => amount.period.sortKey <= month.sortKey);

  int _centsAt(String investmentId, List<InvestmentAmount> amounts, BudgetMonth month) =>
      _adjustments.amountAt(investmentId, amounts, month)?.amountCents ?? 0;

  void _save(String accountId, String investmentId, BudgetMonth month, int cents) {
    final amounts = _store.investmentAmounts.byAccount(accountId);
    final next = amounts.where((amount) => amount.period.sortKey > month.sortKey).firstOrNull?.period;
    if (next != null) {
      _store.investmentAmounts.save(
        InvestmentAmount.forMonth(investmentId, next, _centsAt(investmentId, amounts, next)),
      );
    }
    _store.investmentAmounts.save(InvestmentAmount.forMonth(investmentId, month, cents));
  }
}
