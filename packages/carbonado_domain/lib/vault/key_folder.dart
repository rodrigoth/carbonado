import 'dart:convert';
import 'dart:io';

import 'package:carbonado_domain/dto/key_record.dart';

// ---------------------------------------------------------------------------
// Key folder: one file per key record
// ---------------------------------------------------------------------------

class KeyFolder {
  static const String name = 'keys';
  static const String extension = '.json';
  static const String _tempSuffix = '.tmp';

  final String path;

  const KeyFolder(this.path);

  List<KeyRecord> read() {
    final directory = Directory(path);
    if (!directory.existsSync()) return const [];
    return [
      for (final file in directory.listSync().whereType<File>())
        if (file.path.endsWith(extension)) ?tryParse(file.readAsStringSync(), file.uri.pathSegments.last),
    ];
  }

  void write(KeyRecord record) {
    File('${_pathOf(record.id)}$_tempSuffix')
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(encode(record), flush: true)
      ..renameSync(_pathOf(record.id));
  }

  void delete(String id) => File(_pathOf(id)).deleteSync();

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static String fileName(String id) => '$id$extension';

  static String encode(KeyRecord record) => const JsonEncoder.withIndent('  ').convert(record.toJson());

  static KeyRecord? tryParse(String text, String fileName) {
    try {
      final record = KeyRecord.fromJson(jsonDecode(text));
      return fileName == KeyFolder.fileName(record.id) ? record : null;
    } on FormatException {
      return null;
    }
  }

  String _pathOf(String id) => '$path${Platform.pathSeparator}${fileName(id)}';
}
