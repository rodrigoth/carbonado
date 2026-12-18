import 'log_service.dart';

/// A no-op [LogService] that silently discards all log messages.
/// Used in CLI when debug mode is disabled.
class NullLogService implements LogService {
  const NullLogService();

  @override
  void info(String message) {}

  @override
  void warn(String message) {}

  @override
  void error(String message) {}
}
