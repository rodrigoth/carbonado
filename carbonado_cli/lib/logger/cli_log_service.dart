import 'dart:io';

import 'package:carbonado_platform/logger/log_service.dart';

const _infoTag = '[INFO]';
const _warnTag = '[WARN]';
const _errorTag = '[ERROR]';

/// [LogService] adapter that writes log calls to stderr.
///
/// Used by [setupCliDependencies] when the `--debug` flag is active.
class CliLogService implements LogService {
  const CliLogService();

  @override
  void info(String message) => stderr.writeln('$_infoTag $message');
  @override
  void warn(String message) => stderr.writeln('$_warnTag $message');
  @override
  void error(String message) => stderr.writeln('$_errorTag $message');
}
