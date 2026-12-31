import 'dart:io';
import 'dart:typed_data';

import 'package:sqlite3/sqlite3.dart';
import 'package:test/test.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/database/schema.dart';

import 'test_key.dart';

// ---------------------------------------------------------------------------
// App database test suite
// ---------------------------------------------------------------------------

void main() {
  late Directory folder;
  late String path;

  setUp(() {
    folder = Directory.systemTemp.createTempSync('carbonado_db_');
    path = '${folder.path}${Platform.pathSeparator}${AppDatabase.fileName}';
  });

  tearDown(() => folder.deleteSync(recursive: true));

  Set<String> tablesOf(Database db) => {
    for (final row in db.select("SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'"))
      row['name'] as String,
  };

  test('a new database has the current schema', () {
    final database = AppDatabase.open(key: testKey, path: path);
    addTearDown(database.close);

    expect(database.db.userVersion, AppDatabase.schemaVersion);
    expect(tablesOf(database.db), {
      ...Tables.synced,
      Tables.localMeta,
      Tables.blocks,
      Tables.stagedTransactions,
    });
  });

  test('reopening keeps the rows', () {
    AppDatabase.open(key: testKey, path: path)
      ..db.execute("INSERT INTO ${Tables.localMeta} (key, value) VALUES ('k', 'v')")
      ..close();

    final database = AppDatabase.open(key: testKey, path: path);
    addTearDown(database.close);

    expect(database.db.select('SELECT value FROM ${Tables.localMeta} WHERE key = ?', ['k']).single['value'], 'v');
  });

  test('a database from a newer version is refused and stays untouched', () {
    AppDatabase.open(key: testKey, path: path)
      ..db.userVersion = AppDatabase.schemaVersion + 1
      ..close();
    final before = File(path).readAsBytesSync();

    expect(
      () => AppDatabase.open(key: testKey, path: path),
      throwsA(
        isA<NewerDatabaseException>()
            .having((error) => error.foundVersion, 'foundVersion', AppDatabase.schemaVersion + 1)
            .having((error) => error.supportedVersion, 'supportedVersion', AppDatabase.schemaVersion),
      ),
    );
    expect(File(path).readAsBytesSync(), before);
    expect(folder.listSync(), hasLength(1));
  });

  test('a database from Carbonado 1.x is refused', () {
    AppDatabase.open(key: testKey, path: path)
      ..db.execute('DROP TABLE ${Tables.blocks}')
      ..close();

    expect(() => AppDatabase.open(key: testKey, path: path), throwsA(isA<OldDatabaseException>()));
  });

  test('a wrong key cannot open the database', () {
    AppDatabase.open(key: testKey, path: path).close();

    expect(() => AppDatabase.open(key: Uint8List(testKey.length), path: path), throwsA(isA<SqliteException>()));
  });

  test('a version 1 database is upgraded and its accounts are shown in the budget', () {
    const schemaVersion1 = 1;
    AppDatabase.open(key: testKey, path: path)
      ..db.execute('ALTER TABLE ${Tables.accounts} DROP COLUMN show_in_budget')
      ..db.execute('ALTER TABLE ${Tables.categories} DROP COLUMN archived')
      ..db.execute('ALTER TABLE ${Tables.accounts} DROP COLUMN asset_split')
      ..db.execute(
        'INSERT INTO ${Tables.accounts} (id, name, note, initial_balance_cents, start_date, deleted, icon_code, '
        "color_value, on_budget) VALUES ('acc_1', 'PEA', '', 0, 0, 0, 0, 0, 0)",
      )
      ..db.userVersion = schemaVersion1
      ..close();

    final database = AppDatabase.open(key: testKey, path: path);
    addTearDown(database.close);

    expect(database.db.userVersion, AppDatabase.schemaVersion);
    expect(database.db.select('SELECT show_in_budget FROM ${Tables.accounts}').single['show_in_budget'], 1);
  });

  test('a version 2 database is upgraded and its categories are not archived', () {
    const schemaVersion2 = 2;
    AppDatabase.open(key: testKey, path: path)
      ..db.execute('ALTER TABLE ${Tables.categories} DROP COLUMN archived')
      ..db.execute('ALTER TABLE ${Tables.accounts} DROP COLUMN asset_split')
      ..db.execute(
        'INSERT INTO ${Tables.categories} (id, name, icon_code, color_value, note, is_recurrent, is_system, type, '
        "deleted) VALUES ('cat_1', 'Rent', 0, 0, '', 0, 0, 0, 0)",
      )
      ..db.userVersion = schemaVersion2
      ..close();

    final database = AppDatabase.open(key: testKey, path: path);
    addTearDown(database.close);

    expect(database.db.userVersion, AppDatabase.schemaVersion);
    expect(database.db.select('SELECT archived FROM ${Tables.categories}').single['archived'], 0);
  });

  test('a version 3 database is upgraded and its accounts are unclassified', () {
    const schemaVersion3 = 3;
    AppDatabase.open(key: testKey, path: path)
      ..db.execute('ALTER TABLE ${Tables.accounts} DROP COLUMN asset_split')
      ..db.execute(
        'INSERT INTO ${Tables.accounts} (id, name, note, initial_balance_cents, start_date, deleted, icon_code, '
        "color_value, on_budget) VALUES ('acc_1', 'PEA', '', 0, 0, 0, 0, 0, 0)",
      )
      ..db.userVersion = schemaVersion3
      ..close();

    final database = AppDatabase.open(key: testKey, path: path);
    addTearDown(database.close);

    expect(database.db.userVersion, AppDatabase.schemaVersion);
    expect(database.db.select('SELECT asset_split FROM ${Tables.accounts}').single['asset_split'], '');
  });
}
