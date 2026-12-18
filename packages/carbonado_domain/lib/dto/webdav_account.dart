import 'dart:convert';

// ---------------------------------------------------------------------------
// WebDAV account
// ---------------------------------------------------------------------------

class WebDavAccount {
  static const String _urlField = 'url';
  static const String _userField = 'user';
  static const String _passwordField = 'password';
  static const String _certificateField = 'certificateSha256';
  static const String _safeCreateField = 'safeCreate';

  final Uri url;
  final String user;
  final String password;
  final String? certificateSha256;
  final bool safeCreate;

  const WebDavAccount({
    required this.url,
    required this.user,
    required this.password,
    this.certificateSha256,
    this.safeCreate = true,
  });

  WebDavAccount withoutSafeCreate() =>
      WebDavAccount(url: url, user: user, password: password, certificateSha256: certificateSha256, safeCreate: false);

  String encode() => jsonEncode({
    _urlField: url.toString(),
    _userField: user,
    _passwordField: password,
    _certificateField: certificateSha256,
    _safeCreateField: safeCreate,
  });

  factory WebDavAccount.decode(String text) {
    final json = jsonDecode(text) as Map<String, dynamic>;
    return WebDavAccount(
      url: Uri.parse(json[_urlField] as String),
      user: json[_userField] as String,
      password: json[_passwordField] as String,
      certificateSha256: json[_certificateField] as String?,
      safeCreate: json[_safeCreateField] as bool? ?? true,
    );
  }
}
