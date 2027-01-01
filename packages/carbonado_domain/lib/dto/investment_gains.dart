// ---------------------------------------------------------------------------
// Gains of one investment per calendar month of a year
// ---------------------------------------------------------------------------

class AccountGains {
  final String accountName;
  final List<int> monthCents;

  const AccountGains({required this.accountName, required this.monthCents});

  int centsAt(int month) => monthCents[month - 1];

  bool get hasGains => monthCents.any((cents) => cents != 0);

  int get totalCents => monthCents.fold(0, (sum, cents) => sum + cents);
}

// ---------------------------------------------------------------------------
// Gains of all investments in a year
// ---------------------------------------------------------------------------

class InvestmentGains {
  final List<AccountGains> accounts;

  const InvestmentGains({required this.accounts});

  int centsAt(int month) => accounts.fold(0, (sum, account) => sum + account.centsAt(month));

  int get totalCents => accounts.fold(0, (sum, account) => sum + account.totalCents);
}
