import 'dart:math';

import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/database/schema.dart';

// ---------------------------------------------------------------------------
// Sync clock
// ---------------------------------------------------------------------------

class SyncClock {
  final AppDatabase _database;
  int _lastMs = 0;

  SyncClock(this._database);

  int get newestMs =>
      _database.db.select('SELECT COALESCE(MAX(ts), 0) AS ts FROM ${Tables.blocks}').first['ts'] as int;

  int next() {
    _lastMs = [DateTime.now().millisecondsSinceEpoch, _lastMs + 1, newestMs + 1].reduce(max);
    return _lastMs;
  }
}
