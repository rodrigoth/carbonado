import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:carbonado_domain/dto/webdav_account.dart';
import 'package:crypto/crypto.dart';
import 'package:carbonado_domain/strings/strings.dart';

// ---------------------------------------------------------------------------
// WebDAV error
// ---------------------------------------------------------------------------

class WebDavException implements Exception {
  final String detail;
  final int? statusCode;
  final bool untrustedCertificate;

  const WebDavException(this.detail, {this.statusCode, this.untrustedCertificate = false});

  bool get isUnauthorized => statusCode == HttpStatus.unauthorized || statusCode == HttpStatus.forbidden;

  String get userMessage => switch (statusCode) {
    null when untrustedCertificate => WebDavStrings.certificateUntrusted,
    null => WebDavStrings.unreachable,
    _ when isUnauthorized => WebDavStrings.loginFailed,
    _ => WebDavStrings.requestFailed,
  };

  @override
  String toString() => 'WebDavException: $detail';
}

// ---------------------------------------------------------------------------
// WebDAV client
// ---------------------------------------------------------------------------

class WebDavClient {
  static const Duration defaultTimeout = Duration(seconds: 30);
  static const int _multiStatus = 207;
  static const String _propfind = 'PROPFIND';
  static const String _mkcol = 'MKCOL';
  static const String _options = 'OPTIONS';
  static const String _fingerprintSeparator = ':';
  static const int _hexRadix = 16;
  static const int _hexByteWidth = 2;
  static const String _listBody =
      '<?xml version="1.0" encoding="utf-8"?>'
      '<d:propfind xmlns:d="DAV:"><d:prop><d:resourcetype/></d:prop></d:propfind>';
  static final RegExp _href = RegExp(r'<(?:[\w-]+:)?href>([^<]*)</(?:[\w-]+:)?href>', caseSensitive: false);

  final WebDavAccount account;
  final Duration timeout;
  final HttpClient _http;

  WebDavClient(this.account, {this.timeout = defaultTimeout})
    : _http = HttpClient()
        ..connectionTimeout = timeout
        ..badCertificateCallback = ((certificate, host, port) =>
            account.certificateSha256 != null && fingerprintOf(certificate) == account.certificateSha256);

  static String fingerprintOf(X509Certificate certificate) => [
    for (final byte in sha256.convert(certificate.der).bytes)
      byte.toRadixString(_hexRadix).padLeft(_hexByteWidth, '0').toUpperCase(),
  ].join(_fingerprintSeparator);

  static Future<String?> untrustedCertificate(Uri url, {Duration timeout = defaultTimeout}) async {
    String? seen;
    final http = HttpClient()
      ..connectionTimeout = timeout
      ..badCertificateCallback = (certificate, host, port) {
        seen = fingerprintOf(certificate);
        return false;
      };
    try {
      final request = await http.openUrl(_options, url).timeout(timeout);
      await (await request.close().timeout(timeout)).drain<void>();
    } on IOException {
      return seen;
    } on TimeoutException {
      return seen;
    } finally {
      http.close(force: true);
    }
    return seen;
  }

  Future<List<String>> list(String folder) async {
    final uri = _folderUri(folder);
    final response = await _send(
      _propfind,
      uri,
      headers: {'Depth': '1', HttpHeaders.contentTypeHeader: 'application/xml; charset=utf-8'},
      body: utf8.encode(_listBody),
    );
    if (response.status == HttpStatus.notFound) return const [];
    _expect(response, _propfind, uri, [_multiStatus]);
    final self = _segments(uri.path);
    return [
      for (final match in _href.allMatches(utf8.decode(response.body)))
        if (_segments(Uri.parse(_unescapeXml(match[1]!)).path) case final segments
            when segments.length == self.length + 1)
          segments.last,
    ];
  }

  Future<Uint8List?> get(String path) async {
    final uri = _fileUri(path);
    final response = await _send('GET', uri);
    if (response.status == HttpStatus.notFound) return null;
    _expect(response, 'GET', uri, [HttpStatus.ok]);
    return response.body;
  }

  Future<bool> put(String path, List<int> bytes, {bool onlyNew = false}) async {
    final uri = _fileUri(path);
    final response = await _send('PUT', uri, headers: {if (onlyNew) 'If-None-Match': '*'}, body: bytes);
    if (onlyNew && response.status == HttpStatus.preconditionFailed) return false;
    _expect(response, 'PUT', uri, [HttpStatus.ok, HttpStatus.created, HttpStatus.noContent]);
    return true;
  }

  Future<void> delete(String path) async {
    final uri = _fileUri(path);
    final response = await _send('DELETE', uri);
    _expect(response, 'DELETE', uri, [HttpStatus.ok, HttpStatus.noContent, HttpStatus.notFound]);
  }

  Future<void> deleteFolder(String folder) async {
    final uri = _folderUri(folder);
    final response = await _send('DELETE', uri);
    _expect(response, 'DELETE', uri, [HttpStatus.ok, HttpStatus.noContent, HttpStatus.notFound]);
  }

  Future<void> createFolder(String folder) async {
    final uri = _folderUri(folder);
    final response = await _send(_mkcol, uri);
    _expect(response, _mkcol, uri, [HttpStatus.created, HttpStatus.methodNotAllowed]);
  }

  void close() => _http.close(force: true);

  // ---------------------------------------------------------------------------
  // Requests
  // ---------------------------------------------------------------------------

  Future<_Response> _send(String method, Uri uri, {Map<String, String> headers = const {}, List<int>? body}) async {
    try {
      return await _request(method, uri, headers, body).timeout(timeout);
    } on TimeoutException {
      throw WebDavException('$method $uri timed out after ${timeout.inSeconds} s');
    } on HandshakeException catch (error) {
      throw WebDavException('$method $uri refused the certificate: $error', untrustedCertificate: true);
    } on IOException catch (error) {
      throw WebDavException('$method $uri failed: $error');
    }
  }

  Future<_Response> _request(String method, Uri uri, Map<String, String> headers, List<int>? body) async {
    final request = await _http.openUrl(method, uri);
    request.headers.set(
      HttpHeaders.authorizationHeader,
      'Basic ${base64Encode(utf8.encode('${account.user}:${account.password}'))}',
    );
    headers.forEach(request.headers.set);
    if (body != null) {
      request
        ..contentLength = body.length
        ..add(body);
    }
    final response = await request.close();
    final bytes = BytesBuilder(copy: false);
    await response.forEach(bytes.add);
    return _Response(response.statusCode, bytes.takeBytes());
  }

  void _expect(_Response response, String method, Uri uri, List<int> expected) {
    if (!expected.contains(response.status)) {
      throw WebDavException('$method $uri returned ${response.status}', statusCode: response.status);
    }
  }

  // ---------------------------------------------------------------------------
  // Paths
  // ---------------------------------------------------------------------------

  Uri _fileUri(String path) => account.url.replace(pathSegments: [..._segments(account.url.path), ..._segments(path)]);

  Uri _folderUri(String folder) =>
      account.url.replace(pathSegments: [..._segments(account.url.path), ..._segments(folder), '']);

  static List<String> _segments(String path) => [
    for (final segment in path.split('/'))
      if (segment.isNotEmpty) Uri.decodeComponent(segment),
  ];

  static String _unescapeXml(String text) => text
      .replaceAll('&lt;', '<')
      .replaceAll('&gt;', '>')
      .replaceAll('&quot;', '"')
      .replaceAll('&apos;', "'")
      .replaceAll('&amp;', '&');
}

// ---------------------------------------------------------------------------
// Response
// ---------------------------------------------------------------------------

class _Response {
  final int status;
  final Uint8List body;

  const _Response(this.status, this.body);
}
