// ---------------------------------------------------------------------------
// Signed transaction total for one account and calendar month
// ---------------------------------------------------------------------------

class AccountMonthAmount {
  final String accountId;
  final int month;
  final int amountCents;

  const AccountMonthAmount({required this.accountId, required this.month, required this.amountCents});
}
