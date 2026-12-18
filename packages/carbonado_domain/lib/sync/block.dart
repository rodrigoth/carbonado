import 'dart:convert';

import 'package:carbonado_domain/core/change_source.dart';
import 'package:crypto/crypto.dart';

// ---------------------------------------------------------------------------
// Block change
// ---------------------------------------------------------------------------

class BlockChange {
  final String table;
  final String rowId;
  final String column;
  final Object? value;

  const BlockChange({required this.table, required this.rowId, required this.column, required this.value});

  List<Object?> toJson() => [table, rowId, column, value];

  static BlockChange? tryParse(Object? json) {
    if (json case [
      final String table,
      final String rowId,
      final String column,
      final Object? value,
    ] when value == null || value is int || value is String) {
      return BlockChange(table: table, rowId: rowId, column: column, value: value);
    }
    return null;
  }
}

// ---------------------------------------------------------------------------
// Block: one transaction of one device
// ---------------------------------------------------------------------------

class Block {
  static const int formatVersion = 1;
  static const int firstIndex = 1;
  static const String formatField = 'format';
  static const String deviceField = 'device';
  static const String indexField = 'index';
  static const String parentField = 'parent';
  static const String tsField = 'ts';
  static const String authorField = 'author';
  static const String changesField = 'changes';

  final int format;
  final String deviceId;
  final int index;
  final String? parent;
  final int ts;
  final ChangeSource author;
  final List<BlockChange> changes;
  final String content;
  final String hash;

  Block._({
    required this.format,
    required this.deviceId,
    required this.index,
    required this.parent,
    required this.ts,
    required this.author,
    required this.changes,
    required this.content,
  }) : hash = hashOf(content);

  factory Block.create({
    required String deviceId,
    required int index,
    required String? parent,
    required int ts,
    required ChangeSource author,
    required List<BlockChange> changes,
  }) {
    final content = jsonEncode({
      formatField: formatVersion,
      deviceField: deviceId,
      indexField: index,
      parentField: parent,
      tsField: ts,
      authorField: author.name,
      changesField: [for (final change in changes) change.toJson()],
    });
    return Block._(
      format: formatVersion,
      deviceId: deviceId,
      index: index,
      parent: parent,
      ts: ts,
      author: author,
      changes: changes,
      content: content,
    );
  }

  static Block? tryParse(String content) {
    final Object? json;
    try {
      json = jsonDecode(content);
    } on FormatException {
      return null;
    }
    if (json case {
      formatField: final int format,
      deviceField: final String deviceId,
      indexField: final int index,
      tsField: final int ts,
      authorField: final String authorName,
      changesField: final List<dynamic> rawChanges,
    } when index >= firstIndex) {
      final parent = json[parentField];
      final author = ChangeSource.values.asNameMap()[authorName];
      final changes = [for (final change in rawChanges) BlockChange.tryParse(change)];
      if (author == null ||
          (parent != null && parent is! String) ||
          (index == firstIndex) != (parent == null) ||
          changes.contains(null)) {
        return null;
      }
      return Block._(
        format: format,
        deviceId: deviceId,
        index: index,
        parent: parent as String?,
        ts: ts,
        author: author,
        changes: changes.cast<BlockChange>(),
        content: content,
      );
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

  static String hashOf(String content) => sha256.convert(utf8.encode(content)).toString();
}
