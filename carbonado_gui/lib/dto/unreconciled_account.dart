import 'package:carbonado_domain/entities/account.dart';

// ---------------------------------------------------------------------------
// Account with unreconciled transactions
// ---------------------------------------------------------------------------

class UnreconciledAccount {
  final Account account;
  final int count;

  const UnreconciledAccount({required this.account, required this.count});
}
