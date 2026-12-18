import 'package:test/test.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/sync/sync_clock.dart';

// ---------------------------------------------------------------------------
// Sync clock test suite
// ---------------------------------------------------------------------------

void main() {
  late AppDatabase database;

  setUp(() => database = AppDatabase.inMemory());

  tearDown(() => database.close());

  test('next is strictly increasing even within the same millisecond', () {
    final clock = SyncClock(database);
    final stamps = List.generate(1000, (_) => clock.next());

    for (var i = 1; i < stamps.length; i++) {
      expect(stamps[i], greaterThan(stamps[i - 1]));
    }
  });

  test('next is later than the newest block', () {
    final clock = SyncClock(database);
    final futureMs = DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch;
    database.db.execute(
      'INSERT INTO ${Tables.blocks} (device_id, idx, hash, parent, ts, author, uploaded, content) '
      "VALUES ('other', 1, 'hash', NULL, ?, 'user', 1, '{}')",
      [futureMs],
    );

    expect(clock.next(), futureMs + 1);
    expect(clock.next(), futureMs + 2);
  });
}
