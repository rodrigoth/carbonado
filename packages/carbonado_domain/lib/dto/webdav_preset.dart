// ---------------------------------------------------------------------------
// Places to keep the synced data
// ---------------------------------------------------------------------------

enum WebDavPreset {
  koofr('https://app.koofr.net/dav/Koofr/carbonado'),
  synology('https://<NAS address>:$_synologyPort/<shared folder>'),
  other(null);

  static const int _synologyPort = 5006;
  static const String _secureScheme = 'https';
  static const String _schemeSeparator = '://';
  static const String _pathSeparator = '/';

  final String? address;

  const WebDavPreset(this.address);

  static WebDavPreset of(Uri url) {
    if (url.toString() == koofr.address) return koofr;
    return url.scheme == _secureScheme && url.port == _synologyPort ? synology : other;
  }

  static String synologyAddress({required String host, required String folder}) {
    final server = Uri.tryParse('$_secureScheme$_schemeSeparator${host.trim().split(_schemeSeparator).last}');
    final folders = folder.trim().split(_pathSeparator).where((segment) => segment.isNotEmpty);
    if (server == null || folders.isEmpty) return '';

    return server.replace(port: server.hasPort ? server.port : _synologyPort, pathSegments: folders).toString();
  }
}
