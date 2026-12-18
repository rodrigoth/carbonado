import 'dart:convert';

import 'package:carbonado_domain/dto/key_record.dart';
import 'package:carbonado_domain/sync/webdav_client.dart';
import 'package:carbonado_domain/vault/key_folder.dart';

// ---------------------------------------------------------------------------
// Key folder on the WebDAV server
// ---------------------------------------------------------------------------

class WebDavKeyFolder {
  final WebDavClient client;
  bool _folderReady = false;

  WebDavKeyFolder(this.client);

  Future<List<KeyRecord>> read() async {
    final records = <KeyRecord>[];
    for (final name in await client.list(KeyFolder.name)) {
      if (!name.endsWith(KeyFolder.extension)) continue;
      final bytes = await client.get('${KeyFolder.name}/$name');
      if (bytes == null) continue;
      records.addAll([?KeyFolder.tryParse(utf8.decode(bytes, allowMalformed: true), name)]);
    }
    return records;
  }

  Future<void> write(KeyRecord record) async {
    if (!_folderReady) {
      await client.createFolder(KeyFolder.name);
      _folderReady = true;
    }
    await client.put('${KeyFolder.name}/${KeyFolder.fileName(record.id)}', utf8.encode(KeyFolder.encode(record)));
  }
}
