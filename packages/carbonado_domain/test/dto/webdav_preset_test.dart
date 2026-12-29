import 'package:carbonado_domain/dto/webdav_preset.dart';
import 'package:test/test.dart';

// ---------------------------------------------------------------------------
// WebDAV preset test suite
// ---------------------------------------------------------------------------

void main() {
  String address(String host, [String folder = 'budget']) => WebDavPreset.synologyAddress(host: host, folder: folder);

  test('the Synology address uses https, the default port and the folder', () {
    expect(address(' nas.local '), 'https://nas.local:5006/budget');
    expect(address('https://192.168.1.20/'), 'https://192.168.1.20:5006/budget');
    expect(address('nas.local:8443'), 'https://nas.local:8443/budget');
    expect(address('http://nas.local'), 'https://nas.local:5006/budget');
    expect(address('nas.local', '/home/my budget/'), 'https://nas.local:5006/home/my%20budget');
  });

  test('a missing NAS address or folder gives no valid address', () {
    expect(Uri.parse(address('')).host, isEmpty);
    expect(address('nas.local', ' / '), isEmpty);
  });

  test('finds the preset of a saved address', () {
    expect(WebDavPreset.of(Uri.parse(WebDavPreset.koofr.address!)), WebDavPreset.koofr);
    expect(WebDavPreset.of(Uri.parse(address('nas.local'))), WebDavPreset.synology);
    expect(WebDavPreset.of(Uri.parse('https://app.koofr.net/dav/Koofr/budget')), WebDavPreset.other);
    expect(WebDavPreset.of(Uri.parse('https://cloud.example.com/dav')), WebDavPreset.other);
  });
}
