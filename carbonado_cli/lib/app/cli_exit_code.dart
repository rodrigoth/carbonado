import 'package:carbonado_cli/app/command_runner.dart';

// ---------------------------------------------------------------------------
// Exit codes
// ---------------------------------------------------------------------------

enum CliExitCode {
  ok(0),
  failed(1),
  usageError(2),
  loginFailed(3),
  preconditionFailed(4);

  final int value;

  const CliExitCode(this.value);

  static CliExitCode fromRunStatus(CommandRunStatus status) => switch (status) {
    CommandRunStatus.ok => CliExitCode.ok,
    CommandRunStatus.failed => CliExitCode.failed,
    CommandRunStatus.usageError || CommandRunStatus.cancelled => CliExitCode.usageError,
    CommandRunStatus.preconditionFailed => CliExitCode.preconditionFailed,
  };
}
