import 'dart:math';

import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/investment/deposit_status.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/repository/local_store.dart';

// ---------------------------------------------------------------------------
// Deposit limits of the PEA and the PEA-PME
// ---------------------------------------------------------------------------

class DepositLimitService {
  static const int peaLimitCents = 15000000;
  static const int combinedLimitCents = 22500000;
  static const int taxYears = 5;
  static const Set<AccountType> limitedTypes = {AccountType.pea, AccountType.peaPme};

  final LocalStore _store;
  final InvestmentService _investments;

  DepositLimitService(this._store, this._investments);

  List<DepositStatus> list() {
    final accounts = _store.accounts.getAll().where((account) => limitedTypes.contains(account.accountType)).toList();
    return [for (final account in accounts) _statusOf(account, accounts)];
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  DepositStatus _statusOf(Account account, List<Account> accounts) {
    final owned = accounts.where((other) => _hasSameOwner(account, other)).toList();
    final typeLimitCents = account.accountType == AccountType.pea ? peaLimitCents : combinedLimitCents;
    final typeRemainingCents =
        typeLimitCents - _sum(owned.where((other) => other.accountType == account.accountType), owned);
    final combinedRemainingCents = combinedLimitCents - _sum(owned, owned);
    final isCombinedLimit = combinedRemainingCents < typeRemainingCents;
    final fiveYearDate = _fiveYearDate(account);
    return DepositStatus(
      account: account,
      depositsCents: _depositsOf(account, owned),
      limitCents: isCombinedLimit ? combinedLimitCents : typeLimitCents,
      remainingCents: min(typeRemainingCents, combinedRemainingCents),
      isCombinedLimit: isCombinedLimit,
      needsOwner: _ownerOf(account).isEmpty && accounts.length > 1,
      needsPriorDeposits: account.priorDepositsCents == null,
      fiveYearDate: fiveYearDate,
      monthsToFiveYears: fiveYearDate == null ? null : _monthsUntil(fiveYearDate),
    );
  }

  int _sum(Iterable<Account> accounts, List<Account> owned) =>
      accounts.fold(0, (sum, account) => sum + _depositsOf(account, owned));

  int _depositsOf(Account account, List<Account> owned) =>
      (account.priorDepositsCents ?? 0) +
      _store.transactions.sumDeposits(
        account.id,
        fromMs: account.startDate,
        toMs: _investments.today,
        exceptFrom: [
          for (final other in owned)
            if (other.accountType == account.accountType) other.id,
        ],
      );

  bool _hasSameOwner(Account account, Account other) =>
      account.id == other.id || (_ownerOf(account).isNotEmpty && _ownerOf(account) == _ownerOf(other));

  String _ownerOf(Account account) => (account.owner ?? '').toLowerCase();

  int? _fiveYearDate(Account account) {
    final openingDate = account.openingDate;
    if (openingDate == null) {
      return null;
    }
    final opened = DateTime.fromMillisecondsSinceEpoch(openingDate, isUtc: true);
    return DateTime.utc(opened.year + taxYears, opened.month, opened.day).millisecondsSinceEpoch;
  }

  int _monthsUntil(int dateMs) {
    final date = DateTime.fromMillisecondsSinceEpoch(dateMs, isUtc: true);
    final today = DateTime.fromMillisecondsSinceEpoch(_investments.today, isUtc: true);
    final months = (date.year - today.year) * BudgetMonth.monthsInYear + date.month - today.month;
    return max(0, date.day > today.day ? months + 1 : months);
  }
}
