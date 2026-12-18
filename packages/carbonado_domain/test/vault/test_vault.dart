import 'dart:io';

import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/dto/key_slot.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Unlocked test vault
// ---------------------------------------------------------------------------

const fastArgon2 = Argon2Params(memoryKiB: 64, iterations: 1, parallelism: 1);
const testPassword = 'correct horse';

VaultService testVaultIn(Directory directory) => VaultService(
  const NullLogService(),
  path: '${directory.path}${Platform.pathSeparator}${VaultService.folderName}',
  argon2: fastArgon2,
);

Future<VaultService> createTestVault(Directory directory) async {
  final vault = testVaultIn(directory);
  await vault.create(name: 'Ada', password: testPassword, confirmPassword: testPassword);
  vault.savePending();
  return vault;
}
