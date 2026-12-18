import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';

// ---------------------------------------------------------------------------
// Database encryption (SQLite3 Multiple Ciphers)
// ---------------------------------------------------------------------------

abstract final class DatabaseEncryption {
  static const String _cipher = 'chacha20';
  static const int _hexRadix = 16;
  static const int _hexByteWidth = 2;

  static Database openKeyed(String path, Uint8List key) {
    final db = sqlite3.open(path);
    applyKey(db, 'hexkey', key);
    return db;
  }

  static bool opensWith(String path, Uint8List key) {
    final db = openKeyed(path, key);
    try {
      db.select('SELECT count(*) FROM sqlite_master');
      return true;
    } on SqliteException {
      return false;
    } finally {
      db.close();
    }
  }

  static void applyKey(Database db, String pragma, Uint8List key) {
    final hex = key.map((byte) => byte.toRadixString(_hexRadix).padLeft(_hexByteWidth, '0')).join();
    db
      ..execute("PRAGMA cipher = '$_cipher'")
      ..execute("PRAGMA $pragma = '$hex'");
  }
}
