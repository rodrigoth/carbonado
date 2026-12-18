import 'log_service.dart';

class LogServiceComposite implements LogService {
  const LogServiceComposite(this._delegates);

  final List<LogService> _delegates;

  @override
  void info(String message) {
    for (final delegate in _delegates) {
      delegate.info(message);
    }
  }

  @override
  void warn(String message) {
    for (final delegate in _delegates) {
      delegate.warn(message);
    }
  }

  @override
  void error(String message) {
    for (final delegate in _delegates) {
      delegate.error(message);
    }
  }
}
