import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/strings/strings.dart';

// ---------------------------------------------------------------------------
// Result helpers for command handlers
// ---------------------------------------------------------------------------

OpResult<CommandOutput> messageResult<T>(OpResult<T> result, String successMessage) {
  if (!result.ok) {
    return OpResult.fail(
      code: result.code ?? OpErrorCode.serviceFailure,
      message: result.message ?? CommandStrings.commandFailed,
    );
  }
  return OpResult.okData(MessageOutput(successMessage));
}
