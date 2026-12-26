import 'dart:io';

import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/demo/demo_data.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Seed settings
// ---------------------------------------------------------------------------

const _usage = 'Usage: dart run tool/seed_dev_data.dart <data-folder>';
const _noPassword = 'No password is set in this folder. Start the app once and create a password.';
const _passwordPrompt = 'Password: ';

// ---------------------------------------------------------------------------
// Entry point
// ---------------------------------------------------------------------------

Future<void> main(List<String> args) async {
  if (args.length != 1) {
    stderr.writeln(_usage);
    exit(64);
  }
  const log = NullLogService();
  final vault = VaultService(log, path: '${args.first}${Platform.pathSeparator}${VaultService.folderName}');
  final login = LoginService(
    vault,
    WebDavAccountService(vault, log, path: '${args.first}${Platform.pathSeparator}${WebDavAccountService.fileName}'),
    log,
    databasePath: '${args.first}${Platform.pathSeparator}${AppDatabase.fileName}',
  );
  if (!login.hasPassword) {
    stderr.writeln(_noPassword);
    exit(1);
  }
  final unlocked = await login.loginWithPassword(_readPassword());
  final store = login.store;
  if (store == null) {
    stderr.writeln(unlocked.message);
    exit(1);
  }
  if (AccountService(store, log).list().isNotEmpty) {
    stdout.writeln('No demo data added: ${args.first} already has accounts.');
  } else {
    DemoData(store).fill();
    stdout.writeln('Demo data added to ${args.first}.');
  }
  login.logout();
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

String _readPassword() {
  stdout.write(_passwordPrompt);
  stdin.echoMode = false;
  final password = stdin.readLineSync() ?? '';
  stdin.echoMode = true;
  stdout.writeln();
  return password;
}
