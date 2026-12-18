enum OpErrorCode { invalidIndex, invalidValue, notFound, serviceFailure, repositoryFailure, notAllowed, objectInUse, otherKey, unauthorized, cancelled }

class OpResult<T> {
  final bool ok;
  final OpErrorCode? code;
  final String? message;
  final String? warning;
  final T? data;

  const OpResult._(this.ok, this.code, this.message, this.data, {this.warning});

  const OpResult.ok() : this._(true, null, null, null);

  const OpResult.okData(T data) : this._(true, null, null, data);

  const OpResult.fail({required OpErrorCode code, required String message}) : this._(false, code, message, null);

  bool get hasData => data != null;

  OpResult<T> withWarning(String? warning) => OpResult._(ok, code, message, data, warning: warning);

  OpResult<R> map<R>(R Function(T data) convert) {
    final value = data;
    return OpResult._(ok, code, message, value == null ? null : convert(value), warning: warning);
  }

  @override
  String toString() => ok ? 'OpResult(ok)' : 'OpResult(error: $code, message: $message)';
}
