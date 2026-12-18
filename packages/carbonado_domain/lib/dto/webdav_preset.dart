// ---------------------------------------------------------------------------
// Address patterns of known WebDAV providers
// ---------------------------------------------------------------------------

enum WebDavPreset {
  nextcloud('https://<server>/remote.php/dav/files/<user>/<folder>'),
  koofr('https://app.koofr.net/dav/Koofr/<folder>'),
  kdrive('https://<kDrive ID>.connect.kdrive.infomaniak.com/<folder>'),
  pcloudEu('https://ewebdav.pcloud.com/<folder>'),
  pcloudUs('https://webdav.pcloud.com/<folder>'),
  synology('https://<NAS address>:5006/<shared folder>');

  final String address;

  const WebDavPreset(this.address);
}
