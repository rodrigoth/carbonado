import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/repository/synced_repository.dart';

// ---------------------------------------------------------------------------
// Account repository
// ---------------------------------------------------------------------------

class AccountRepository extends SyncedRepository<Account> {
  AccountRepository({required super.database, required super.blockWriter})
    : super(table: Tables.accounts, fromJson: Account.fromJson, toJson: _toJson);

  static Map<String, dynamic> _toJson(Account account) => account.toJson();
}
