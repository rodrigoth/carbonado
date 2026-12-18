import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/console/text_renderer.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/vault/recovery_code.dart';

// ---------------------------------------------------------------------------
// Recovery code shown once and confirmed
// ---------------------------------------------------------------------------

Future<bool> confirmRecoveryCode(ShellConsole console, String code) async {
  for (final line in [CliStrings.recoveryCodeTitle, '', code, '']) {
    console.writeLine(line);
  }
  for (final line in renderMessage(CliStrings.recoveryCodeHint, width: console.width)) {
    console.writeLine(line);
  }
  while (true) {
    final typed = await console.readLine(CliStrings.recoveryCodeConfirmPrompt(RecoveryCode.confirmLength));
    if (typed == null || typed.trim().isEmpty) return false;
    if (RecoveryCode.confirms(code, typed)) return true;
    console.writeErrorLine(CliStrings.recoveryCodeMismatch);
  }
}
