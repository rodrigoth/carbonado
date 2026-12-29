import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:carbonado_domain/dto/key_record.dart';

// ---------------------------------------------------------------------------
// Backup file: key records and encrypted database, as compressed JSON
// ---------------------------------------------------------------------------

class BackupFile {
  static const int formatVersion = 1;
  static const String extension = '.backup';
  static const String formatField = 'format';
  static const String keysField = 'keys';
  static const String databaseField = 'database';

  final List<KeyRecord> keys;
  final Uint8List database;

  const BackupFile({required this.keys, required this.database});

  List<int> encode() => gzip.encode(
    utf8.encode(
      jsonEncode({
        formatField: formatVersion,
        keysField: [for (final key in keys) key.toJson()],
        databaseField: base64Encode(database),
      }),
    ),
  );

  static BackupFile? tryParse(List<int> bytes) {
    try {
      if (jsonDecode(utf8.decode(gzip.decode(bytes))) case {
        formatField: formatVersion,
        keysField: final List<dynamic> keys,
        databaseField: final String database,
      }) {
        return BackupFile(keys: [for (final key in keys) KeyRecord.fromJson(key)], database: base64Decode(database));
      }
      return null;
    } on FormatException {
      return null;
    }
  }
}
