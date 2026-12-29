import 'package:carbonado_domain/dto/shared_key.dart';

// ---------------------------------------------------------------------------
// Key of a backup, opened with its password or its recovery code
// ---------------------------------------------------------------------------

class BackupKey {
  final SharedKey shared;
  final bool byRecoveryCode;

  const BackupKey({required this.shared, required this.byRecoveryCode});
}
