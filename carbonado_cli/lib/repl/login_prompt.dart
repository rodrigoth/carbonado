import 'package:carbonado_cli/app/sync/sync_group.dart';
import 'package:carbonado_cli/console/recovery_code_prompt.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/repl/shell_result.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_platform/system_user/system_user_name.dart';

// ---------------------------------------------------------------------------
// Login
// ---------------------------------------------------------------------------

final class JoinRequest {
  final String address;
  final String user;
  final String? certificate;

  const JoinRequest({required this.address, required this.user, this.certificate});
}

Future<LocalStore?> loginSession(
  LoginService login,
  WebDavAccountService accounts,
  ShellConsole console, {
  required String? token,
  required JoinRequest? join,
  required String? restorePath,
  required bool demo,
}) async {
  if (demo) {
    login.openDemo();
    return login.store;
  }
  final error = restorePath != null
      ? await _restore(login, console, restorePath, token)
      : join != null && !login.hasPassword
      ? await _join(login, accounts, console, join, token)
      : token != null
      ? (await login.loginWithToken(token)).message
      : login.hasPassword
      ? await _unlock(login, console)
      : login.hasData
      ? await _recover(login, console, CliStrings.missingPasswordIntro)
      : await _createPassword(login, console);

  if (error == null) return login.store;
  writeFailure(console, error);
  return null;
}

Future<String?> _join(
  LoginService login,
  WebDavAccountService accounts,
  ShellConsole console,
  JoinRequest join,
  String? token,
) async {
  final certificate = await trustedCertificate(accounts, join.address, join.certificate);
  if (!certificate.ok) return certificate.message;
  writeMessage(console, CliStrings.joinPrompt(join.address));
  final appPassword = await console.readSecret(CliStrings.appPasswordPrompt) ?? '';
  final secret = token ?? await console.readSecret(CliStrings.passwordPrompt) ?? '';
  final joined = await login.join(
    url: join.address,
    user: join.user,
    appPassword: appPassword,
    secret: secret,
    certificateSha256: certificate.data,
  );
  return joined.message;
}

Future<String?> _restore(LoginService login, ShellConsole console, String path, String? token) async {
  if (token != null) return CliStrings.restoreAgentRefused;
  writeMessage(console, CliStrings.restorePrompt(path));
  final secret = await console.readSecret(CliStrings.passwordPrompt) ?? '';
  final restored = await login.restore(path: path, secret: secret);
  if (!restored.ok || login.isLoggedIn) return restored.message;
  return _recover(login, console, CliStrings.restoredIntro);
}

Future<String?> _unlock(LoginService login, ShellConsole console) async {
  writeMessage(console, CliStrings.unlockPrompt(login.userName));
  final password = await console.readSecret(CliStrings.passwordPrompt) ?? '';
  return (await login.loginWithPassword(password)).message;
}

Future<String?> _createPassword(LoginService login, ShellConsole console) async {
  writeMessage(console, CliStrings.setupIntro);
  final systemName = SystemUserName.read();
  final typedName = (await console.readLine(CliStrings.namePrompt(systemName)))?.trim() ?? '';
  final password = await console.readSecret(CliStrings.passwordPrompt) ?? '';
  final confirm = await console.readSecret(CliStrings.confirmPasswordPrompt) ?? '';

  final created = await login.createPassword(
    name: typedName.isEmpty ? systemName : typedName,
    password: password,
    confirmPassword: confirm,
  );
  return _confirmRecoveryCode(login, console, created);
}

Future<String?> _recover(LoginService login, ShellConsole console, String intro) async {
  writeMessage(console, intro);
  final recoveryCode = await console.readSecret(CliStrings.recoveryCodePrompt) ?? '';
  final password = await console.readSecret(CliStrings.newPasswordPrompt) ?? '';
  final confirm = await console.readSecret(CliStrings.confirmPasswordPrompt) ?? '';

  final recovered = await login.recover(
    recoveryCode: recoveryCode,
    newPassword: password,
    confirmPassword: confirm,
    name: SystemUserName.read(),
  );
  return _confirmRecoveryCode(login, console, recovered);
}

Future<String?> _confirmRecoveryCode(LoginService login, ShellConsole console, OpResult<String> result) async {
  final code = result.data;
  if (code == null) return result.message;

  if (!await confirmRecoveryCode(console, code)) return CliStrings.recoveryCodeNotSaved;
  return login.confirmRecoveryCodeSaved().message;
}
