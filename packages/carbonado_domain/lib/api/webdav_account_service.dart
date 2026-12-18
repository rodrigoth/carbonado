import 'dart:convert';
import 'dart:io';

import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/dto/webdav_account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/sync/webdav_client.dart';
import 'package:carbonado_domain/util/id_generator.dart';
import 'package:carbonado_platform/config/application_paths.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// WebDAV account (local file encrypted with the vault key, never in app.db)
// ---------------------------------------------------------------------------

class WebDavAccountService {
  static const String fileName = 'webdav_account.json';
  static const String _tempSuffix = '.tmp';
  static const String _rootFolder = '';
  static const String _checkFilePrefix = '.carbonado-check-';
  static const String _secureScheme = 'https';
  static const Set<String> _schemes = {_secureScheme, 'http'};

  final VaultService _vault;
  final LogService _log;
  final String _path;

  WebDavAccountService(this._vault, this._log, {String? path}) : _path = path ?? ApplicationPaths.filePath(fileName);

  Future<WebDavAccount?> load() async {
    final cipher = _vault.accountCipher;
    final file = File(_path);
    if (cipher == null || !file.existsSync()) return null;
    final content = await cipher.decrypt(await file.readAsBytes());
    if (content == null) {
      _log.warn('WebDAV account in $_path does not open with the vault key');
      return null;
    }
    return WebDavAccount.decode(utf8.decode(content));
  }

  Future<String?> untrustedCertificate(String url) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || uri.scheme != _secureScheme || uri.host.isEmpty) return null;
    final fingerprint = await WebDavClient.untrustedCertificate(uri);
    if (fingerprint != null) _log.info('WebDAV server $uri has an untrusted certificate $fingerprint');
    return fingerprint;
  }

  Future<OpResult<void>> save({
    required String url,
    required String user,
    required String password,
    String? certificateSha256,
  }) async {
    final checked = await check(url: url, user: user, password: password, certificateSha256: certificateSha256);
    final account = checked.data;
    if (account == null) return checked;
    final stored = await store(account);
    return stored.ok ? stored.withWarning(checked.warning) : stored;
  }

  Future<OpResult<WebDavAccount>> check({
    required String url,
    required String user,
    required String password,
    String? certificateSha256,
  }) async {
    final uri = Uri.tryParse(url.trim());
    if (uri == null || !_schemes.contains(uri.scheme) || uri.host.isEmpty) {
      return failWithLog(
        _log,
        code: OpErrorCode.invalidValue,
        message: WebDavStrings.urlInvalid,
        detail: 'WebDAV account rejected: invalid url "$url"',
      );
    }

    final account = WebDavAccount(
      url: uri,
      user: user.trim(),
      password: password,
      certificateSha256: certificateSha256,
    );
    return _check(account);
  }

  Future<OpResult<void>> store(WebDavAccount account) async {
    final cipher = _vault.accountCipher;
    if (cipher == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: VaultStrings.locked,
        detail: 'WebDAV account save rejected: vault is locked',
      );
    }
    final temp = File('$_path$_tempSuffix');
    await temp.parent.create(recursive: true);
    await temp.writeAsBytes(await cipher.encrypt(utf8.encode(account.encode())), flush: true);
    await temp.rename(_path);
    _log.info('WebDAV account saved: ${account.url} as ${account.user}');
    return const OpResult.ok();
  }

  Future<OpResult<void>> remove() async {
    final file = File(_path);
    if (file.existsSync()) await file.delete();
    _log.info('WebDAV account removed');
    return const OpResult.ok();
  }

  // ---------------------------------------------------------------------------
  // Account check
  // ---------------------------------------------------------------------------

  Future<OpResult<WebDavAccount>> _check(WebDavAccount account) async {
    final client = WebDavClient(account);
    final checkFile = '$_checkFilePrefix${newId()}';
    try {
      await client.createFolder(_rootFolder);
      await client.put(checkFile, const [], onlyNew: true);
      final replaced = await client.put(checkFile, const [], onlyNew: true);
      await client.delete(checkFile);
      if (replaced) {
        _log.warn(
          'WebDAV server ${account.url} accepted a second PUT with If-None-Match: *, sync checks before writing',
        );
        return OpResult.okData(account.withoutSafeCreate()).withWarning(WebDavStrings.checkBeforeWrite);
      }
      return OpResult.okData(account);
    } on WebDavException catch (error) {
      return failWithLog(
        _log,
        code: OpErrorCode.serviceFailure,
        message: error.userMessage,
        detail: 'WebDAV account check failed: ${error.detail}',
      );
    } finally {
      client.close();
    }
  }
}
