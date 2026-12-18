import 'dart:convert';

// ---------------------------------------------------------------------------
// Block pack: every block of one full folder of one device
// ---------------------------------------------------------------------------

class BlockPack {
  static const int formatVersion = 1;
  static const String formatField = 'format';
  static const String deviceField = 'device';
  static const String folderField = 'folder';
  static const String blocksField = 'blocks';

  final String deviceId;
  final int folder;
  final List<String> contents;

  const BlockPack({required this.deviceId, required this.folder, required this.contents});

  String get content =>
      jsonEncode({formatField: formatVersion, deviceField: deviceId, folderField: folder, blocksField: contents});

  static BlockPack? tryParse(String content) {
    final Object? json;
    try {
      json = jsonDecode(content);
    } on FormatException {
      return null;
    }
    if (json case {
      formatField: final int format,
      deviceField: final String deviceId,
      folderField: final int folder,
      blocksField: final List<dynamic> contents,
    } when format <= formatVersion && contents.every((content) => content is String)) {
      return BlockPack(deviceId: deviceId, folder: folder, contents: contents.cast<String>());
    }
    return null;
  }

  static bool isNewerFormat(String content) {
    try {
      return switch (jsonDecode(content)) {
        {formatField: final int format} => format > formatVersion,
        _ => false,
      };
    } on FormatException {
      return false;
    }
  }
}
