import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:carbonado_cli/console/console_progress.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Runtime context implementations
// ---------------------------------------------------------------------------

CommandContext buildCliCommandContext({
  required LogService log,
  required ShellConsole console,
}) {
  return CommandContext(
    progress: ConsoleProgress(console),
    files: _CliCommandFiles(log),
  );
}

final class _CliCommandFiles implements CommandFiles {
  static const _readOperation = 'read';
  static const _writeOperation = 'write';

  final LogService _log;

  const _CliCommandFiles(this._log);

  @override
  Future<OpResult<Uint8List>> readBytes(String path) {
    return _attempt(path, _readOperation, () async {
      return OpResult.okData(Uint8List.fromList(await File(path).readAsBytes()));
    });
  }

  @override
  Future<OpResult<List<String>>> readLines(String path) {
    return _attempt(path, _readOperation, () async {
      return OpResult.okData(const LineSplitter().convert(await File(path).readAsString()));
    });
  }

  @override
  Future<OpResult<void>> writeBytes(String path, Uint8List bytes) {
    return _attempt(path, _writeOperation, () async {
      await File(path).writeAsBytes(bytes);
      return const OpResult.ok();
    });
  }

  @override
  Future<OpResult<void>> writeText(String path, String text) {
    return _attempt(path, _writeOperation, () async {
      await File(path).writeAsString(text);
      return const OpResult.ok();
    });
  }

  Future<OpResult<T>> _attempt<T>(String path, String operation, Future<OpResult<T>> Function() action) async {
    try {
      return await action();
    } catch (error, stackTrace) {
      _log.error('File $operation failed for $path: $error\n$stackTrace');
      return OpResult.fail(code: OpErrorCode.serviceFailure, message: CliStrings.fileOperationFailed(operation, path));
    }
  }
}
