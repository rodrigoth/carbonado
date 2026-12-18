import 'package:carbonado_platform/logger/log_service.dart';
import 'package:logger/logger.dart';

class LogServicePretty implements LogService {
  bool skipLogError = false;

  static final Logger _logger = Logger(
    printer: PrettyPrinter(printEmojis: false, methodCount: 0, errorMethodCount: 0, noBoxingByDefault: true),
  );

  String _withTime(String message) {
    final now = DateTime.now();
    final hour = now.hour.toString().padLeft(2, '0');
    final minute = now.minute.toString().padLeft(2, '0');
    final second = now.second.toString().padLeft(2, '0');
    final millisecond = now.millisecond.toString().padLeft(3, '0');
    return '$hour:$minute:$second.$millisecond - $message';
  }

  @override
  void info(String message) {
    _logger.i(_withTime(message));
  }

  @override
  void warn(String message) {
    if (!skipLogError) {
      _logger.w(_withTime(message));
    }
  }

  @override
  void error(String message) {
    if (!skipLogError) {
      _logger.e(_withTime(message));
    }
  }
}
