import 'dart:convert';
import 'dart:io';

// ---------------------------------------------------------------------------
// API key refused by the provider
// ---------------------------------------------------------------------------

class AiKeyRefusedException implements Exception {
  final int statusCode;
  final String reason;

  const AiKeyRefusedException({required this.statusCode, required this.reason});

  @override
  String toString() => 'the server returned $statusCode: $reason';
}

// ---------------------------------------------------------------------------
// Request refused by the server
// ---------------------------------------------------------------------------

class AiRequestException extends HttpException {
  static final RegExp _toolsPattern = RegExp('tool|function', caseSensitive: false);

  final int statusCode;
  final String reason;

  AiRequestException({required this.statusCode, required this.reason, super.uri})
    : super('the server returned $statusCode: $reason');

  bool refusesToolsOf(String model) =>
      statusCode < HttpStatus.internalServerError &&
      statusCode != HttpStatus.tooManyRequests &&
      _toolsPattern.hasMatch(reason.replaceAll(model, ''));
}

// ---------------------------------------------------------------------------
// HTTPS connections that also trust the root of Mistral, missing on some Windows PCs
// ---------------------------------------------------------------------------

class AiHttp {
  static const Set<int> _refusedStatuses = {HttpStatus.unauthorized, HttpStatus.forbidden};
  static const String _bearer = 'Bearer';
  static const String _hiddenText = '***';
  static const String _unknownReason = 'no readable reason';
  static const int _reasonMaxLength = 300;
  static final RegExp _blanks = RegExp(r'\s+');
  static final SecurityContext _context = SecurityContext(withTrustedRoots: true)
    ..setTrustedCertificatesBytes(utf8.encode(_googleRootR4));

  static HttpClient open(Duration connectionTimeout) =>
      HttpClient(context: _context)..connectionTimeout = connectionTimeout;

  static void addKey(HttpClientRequest request, String apiKey) =>
      request.headers.set(HttpHeaders.authorizationHeader, '$_bearer $apiKey');

  static Future<Exception> failure(HttpClientResponse response, Uri url, {required List<String> secrets}) async {
    final body = await utf8.decodeStream(response);
    final hidden = secrets
        .where((secret) => secret.isNotEmpty)
        .fold(_reasonOf(body), (reason, secret) => reason.replaceAll(secret, _hiddenText))
        .replaceAll(_blanks, ' ');
    final reason = hidden.length > _reasonMaxLength ? hidden.substring(0, _reasonMaxLength) : hidden;
    final statusCode = response.statusCode;
    return _refusedStatuses.contains(statusCode)
        ? AiKeyRefusedException(statusCode: statusCode, reason: reason)
        : AiRequestException(statusCode: statusCode, reason: reason, uri: url);
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static String _reasonOf(String body) {
    try {
      return switch (jsonDecode(body)) {
        {'error': {'message': final String message}} => message,
        [{'error': {'message': final String message}}] => message,
        {'error': final String message} => message,
        {'message': final String message} => message,
        {'detail': final String message} => message,
        _ => _unknownReason,
      };
    } on FormatException {
      return _unknownReason;
    }
  }

  // ---------------------------------------------------------------------------
  // Public root certificate
  // ---------------------------------------------------------------------------

  static const String _googleRootR4 = '''
-----BEGIN CERTIFICATE-----
MIICCTCCAY6gAwIBAgINAgPlwGjvYxqccpBQUjAKBggqhkjOPQQDAzBHMQswCQYD
VQQGEwJVUzEiMCAGA1UEChMZR29vZ2xlIFRydXN0IFNlcnZpY2VzIExMQzEUMBIG
A1UEAxMLR1RTIFJvb3QgUjQwHhcNMTYwNjIyMDAwMDAwWhcNMzYwNjIyMDAwMDAw
WjBHMQswCQYDVQQGEwJVUzEiMCAGA1UEChMZR29vZ2xlIFRydXN0IFNlcnZpY2Vz
IExMQzEUMBIGA1UEAxMLR1RTIFJvb3QgUjQwdjAQBgcqhkjOPQIBBgUrgQQAIgNi
AATzdHOnaItgrkO4NcWBMHtLSZ37wWHO5t5GvWvVYRg1rkDdc/eJkTBa6zzuhXyi
QHY7qca4R9gq55KRanPpsXI5nymfopjTX15YhmUPoYRlBtHci8nHc8iMai/lxKvR
HYqjQjBAMA4GA1UdDwEB/wQEAwIBhjAPBgNVHRMBAf8EBTADAQH/MB0GA1UdDgQW
BBSATNbrdP9JNqPV2Py1PsVq8JQdjDAKBggqhkjOPQQDAwNpADBmAjEA6ED/g94D
9J+uHXqnLrmvT/aDHQ4thQEd0dlq7A/Cr8deVl5c1RxYIigL9zC2L7F8AjEA8GE8
p/SgguMh1YQdc4acLa/KNJvxn7kjNuK8YAOdgLOaVsjh4rsUecrNIdSUtUlD
-----END CERTIFICATE-----''';
}
