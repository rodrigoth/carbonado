import 'package:carbonado_cli/console/recovery_code_prompt.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_results.dart';
import 'package:carbonado_domain/util/day_date.dart';

// ---------------------------------------------------------------------------
// /session
// ---------------------------------------------------------------------------

CommandGroup buildSessionGroup({required LoginService login, required ShellConsole console}) {
  return CommandGroup(
    id: 'session',
    description: CliStrings.sessionGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'logout',
        description: CliStrings.logoutDescription,
        handler: (args, context) async {
          login.logout();
          return OpResult.okData(const MessageOutput(CliStrings.loggedOut));
        },
      ),
      if (!login.isDemo) ...[
        CommandDescriptor(
          id: 'password',
          description: CliStrings.passwordDescription,
          handler: (args, context) async {
            if (login.isAgent) {
              return const OpResult.fail(code: OpErrorCode.notAllowed, message: CliStrings.passwordAgentRefused);
            }
            final current = await console.readSecret(CliStrings.currentPasswordPrompt) ?? '';
            final password = await console.readSecret(CliStrings.newPasswordPrompt) ?? '';
            final confirm = await console.readSecret(CliStrings.confirmPasswordPrompt) ?? '';
            final changed = await login.changePassword(
              currentPassword: current,
              newPassword: password,
              confirmPassword: confirm,
            );
            return messageResult(changed, CliStrings.passwordChanged);
          },
        ),
        CommandDescriptor(
          id: 'recovery-code',
          description: CliStrings.recoveryCodeDescription,
          handler: (args, context) async {
            if (login.isAgent) {
              return const OpResult.fail(code: OpErrorCode.notAllowed, message: CliStrings.recoveryCodeAgentRefused);
            }
            final createdMs = login.recoveryCreatedMs;
            if (createdMs != null) {
              console.writeLine(CliStrings.recoveryCodeMade(DayDate.format(HistoryService.dayOf(createdMs))));
            }
            final current = await console.readSecret(CliStrings.currentPasswordPrompt) ?? '';
            final made = await login.newRecoveryCode(current);
            final code = made.data;
            if (code == null) return made.map((_) => const MessageOutput(''));
            if (!await confirmRecoveryCode(console, code)) {
              return const OpResult.fail(code: OpErrorCode.notAllowed, message: CliStrings.recoveryCodeNotSaved);
            }
            return messageResult(login.saveNewRecoveryCode(), CliStrings.recoveryCodeReplaced);
          },
        ),
      ],
    ],
  );
}
