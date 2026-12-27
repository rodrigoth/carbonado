import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:carbonado_domain/dto/webdav_account.dart';

// ---------------------------------------------------------------------------
// In-process WebDAV server for tests
// ---------------------------------------------------------------------------

class FakeWebDavServer {
  static const String user = 'user';
  static const String password = 'secret';
  static const String _rootSegment = 'dav';
  static const int _multiStatus = 207;

  static const String _certificateFolder = 'test/sync/certificate';

  final HttpServer _server;
  final String _scheme;
  final Map<String, List<int>> files = {};
  final Set<String> folders = {};
  bool ignoreIfNoneMatch = false;
  Duration delay = Duration.zero;
  int? Function(String method, String path)? intercept;

  FakeWebDavServer._(this._server, this._scheme) {
    _server.listen(_handle);
  }

  static Future<FakeWebDavServer> start() async =>
      FakeWebDavServer._(await HttpServer.bind(InternetAddress.loopbackIPv4, 0), 'http');

  static Future<FakeWebDavServer> startSecure({String certificateFolder = _certificateFolder}) async {
    final context = SecurityContext()
      ..useCertificateChain('$certificateFolder/cert.pem')
      ..usePrivateKey('$certificateFolder/key.pem');
    return FakeWebDavServer._(await HttpServer.bindSecure(InternetAddress.loopbackIPv4, 0, context), 'https');
  }

  Uri get url => Uri.parse('$_scheme://${_server.address.host}:${_server.port}/$_rootSegment/');

  WebDavAccount account({String password = password, bool safeCreate = true}) =>
      WebDavAccount(url: url, user: user, password: password, safeCreate: safeCreate);

  Future<void> close() => _server.close(force: true);

  // ---------------------------------------------------------------------------
  // Requests
  // ---------------------------------------------------------------------------

  Future<void> _handle(HttpRequest request) async {
    final body = await request.fold<List<int>>([], (bytes, chunk) => bytes..addAll(chunk));
    await Future<void>.delayed(delay);
    final response = request.response;
    final expected = 'Basic ${base64Encode(utf8.encode('$user:$password'))}';
    if (request.headers.value(HttpHeaders.authorizationHeader) != expected) {
      response.statusCode = HttpStatus.unauthorized;
      await response.close();
      return;
    }

    final path = request.uri.pathSegments.where((segment) => segment.isNotEmpty).skip(1).join('/');
    final out = BytesBuilder();
    final status =
        intercept?.call(request.method, path) ??
        switch (request.method) {
          'PROPFIND' => _list(path, out),
          'GET' => _get(path, out),
          'PUT' => _put(path, body, request.headers.value('If-None-Match')),
          'DELETE' => _delete(path),
          'MKCOL' => _createFolder(path),
          _ => HttpStatus.methodNotAllowed,
        };
    response
      ..statusCode = status
      ..add(out.takeBytes());
    await response.close();
  }

  int _list(String path, BytesBuilder out) {
    if (!folders.contains(path)) return HttpStatus.notFound;
    final children = {
      for (final name in [...folders, ...files.keys])
        if (name.isNotEmpty && _parent(name) == path) name,
    };
    out.add(utf8.encode('<?xml version="1.0"?><d:multistatus xmlns:d="DAV:">'));
    for (final name in [path, ...children]) {
      final segments = [_rootSegment, ...name.split('/').where((segment) => segment.isNotEmpty)];
      final href = Uri(pathSegments: [...segments, if (folders.contains(name)) '']).path;
      out.add(
        utf8.encode(
          '<d:response><d:href>${const HtmlEscape(HtmlEscapeMode.element).convert('/$href')}</d:href></d:response>',
        ),
      );
    }
    out.add(utf8.encode('</d:multistatus>'));
    return _multiStatus;
  }

  int _get(String path, BytesBuilder out) {
    final bytes = files[path];
    if (bytes == null) return HttpStatus.notFound;
    out.add(bytes);
    return HttpStatus.ok;
  }

  int _put(String path, List<int> body, String? ifNoneMatch) {
    if (!folders.contains(_parent(path))) return HttpStatus.conflict;
    if (ifNoneMatch == '*' && files.containsKey(path) && !ignoreIfNoneMatch) return HttpStatus.preconditionFailed;
    final existed = files.containsKey(path);
    files[path] = body;
    return existed ? HttpStatus.noContent : HttpStatus.created;
  }

  int _delete(String path) {
    if (folders.contains(path)) {
      bool inside(String name) => name == path || name.startsWith('$path/');
      folders.removeWhere(inside);
      files.removeWhere((name, _) => inside(name));
      return HttpStatus.noContent;
    }
    return files.remove(path) == null ? HttpStatus.notFound : HttpStatus.noContent;
  }

  int _createFolder(String path) {
    if (folders.contains(path)) return HttpStatus.methodNotAllowed;
    if (path.isNotEmpty && !folders.contains(_parent(path))) return HttpStatus.conflict;
    folders.add(path);
    return HttpStatus.created;
  }

  static String _parent(String path) => path.contains('/') ? path.substring(0, path.lastIndexOf('/')) : '';
}
