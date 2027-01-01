import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';
import 'package:carbonado_domain/database/database_encryption.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_platform/config/application_paths.dart';

// ---------------------------------------------------------------------------
// Database written by a newer version
// ---------------------------------------------------------------------------

class NewerDatabaseException implements Exception {
  final int foundVersion;
  final int supportedVersion;

  const NewerDatabaseException({required this.foundVersion, required this.supportedVersion});

  @override
  String toString() => 'NewerDatabaseException: schema version $foundVersion, supported up to $supportedVersion';
}

// ---------------------------------------------------------------------------
// Database written by Carbonado 1.x
// ---------------------------------------------------------------------------

class OldDatabaseException implements Exception {
  const OldDatabaseException();

  @override
  String toString() => 'OldDatabaseException: no ${Tables.blocks} table, the database is from Carbonado 1.x';
}

// ---------------------------------------------------------------------------
// App database
// ---------------------------------------------------------------------------

class AppDatabase {
  static const String fileName = 'app.db';
  static final List<List<String>> _migrations = [schemaV1, schemaV2, schemaV3, schemaV4, schemaV5, schemaV6];
  static final int schemaVersion = _migrations.length;
  static const String _savepoint = 'carbonado_write';

  final Database db;
  void Function()? beforeCommit;
  int _depth = 0;

  AppDatabase._(this.db) {
    try {
      _migrate();
    } catch (_) {
      db.close();
      rethrow;
    }
  }

  static String get defaultPath => ApplicationPaths.filePath(fileName);

  factory AppDatabase.open({required Uint8List key, String? path}) =>
      AppDatabase._(DatabaseEncryption.openKeyed(path ?? defaultPath, key));

  factory AppDatabase.inMemory() => AppDatabase._(sqlite3.openInMemory());

  String get path => db.select('PRAGMA database_list').first['file'] as String;

  T transaction<T>(T Function() action) {
    db.execute('SAVEPOINT $_savepoint');
    _depth++;
    try {
      final result = action();
      if (_depth == 1) beforeCommit?.call();
      db.execute('RELEASE $_savepoint');
      return result;
    } catch (_) {
      db.execute('ROLLBACK TO $_savepoint');
      db.execute('RELEASE $_savepoint');
      rethrow;
    } finally {
      _depth--;
    }
  }

  void rekey(Uint8List key) => DatabaseEncryption.applyKey(db, 'hexrekey', key);

  void close() => db.close();

  // ---------------------------------------------------------------------------
  // Migration
  // ---------------------------------------------------------------------------

  void _migrate() {
    final found = db.userVersion;
    if (found > schemaVersion) {
      throw NewerDatabaseException(foundVersion: found, supportedVersion: schemaVersion);
    }
    if (found > 0 &&
        db.select("SELECT 1 FROM sqlite_master WHERE type = 'table' AND name = ?", [Tables.blocks]).isEmpty) {
      throw const OldDatabaseException();
    }
    for (var version = found; version < schemaVersion; version++) {
      transaction(() {
        for (final statement in _migrations[version]) {
          db.execute(statement);
        }
        db.userVersion = version + 1;
      });
    }
  }
}
