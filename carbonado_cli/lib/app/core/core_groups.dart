import 'package:carbonado_cli/app/core/session_group.dart';
import 'package:carbonado_cli/app/core/tokens_group.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_domain/api/agent_token_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_group.dart';

// ---------------------------------------------------------------------------
// Core directories
// ---------------------------------------------------------------------------

List<CommandGroup> buildCoreGroups({
  required LoginService login,
  required AgentTokenService tokens,
  required ShellConsole console,
}) {
  return [
    buildSessionGroup(login: login, console: console),
    if (!login.isDemo) buildTokensGroup(tokens: tokens, login: login),
  ];
}
