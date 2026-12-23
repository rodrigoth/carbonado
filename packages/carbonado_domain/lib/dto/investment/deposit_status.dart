import 'package:carbonado_domain/entities/account.dart';

// ---------------------------------------------------------------------------
// Deposits of a PEA or PEA-PME against their limits
// ---------------------------------------------------------------------------

class DepositStatus {
  final Account account;
  final int depositsCents;
  final int limitCents;
  final int remainingCents;
  final bool isCombinedLimit;
  final bool needsOwner;
  final bool needsPriorDeposits;
  final int? fiveYearDate;
  final int? monthsToFiveYears;

  const DepositStatus({
    required this.account,
    required this.depositsCents,
    required this.limitCents,
    required this.remainingCents,
    required this.isCombinedLimit,
    required this.needsOwner,
    required this.needsPriorDeposits,
    this.fiveYearDate,
    this.monthsToFiveYears,
  });

  int get countedCents => limitCents - remainingCents;
}
