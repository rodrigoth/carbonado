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
      ..db.execute('ALTER TABLE ${Tables.accounts} DROP COLUMN archived')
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
      ..db.execute('ALTER TABLE ${Tables.accounts} DROP COLUMN archived')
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
      ..db.execute('ALTER TABLE ${Tables.accounts} DROP COLUMN archived')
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

  test('a version 4 database is upgraded and its column mappings are kept', () {
    const schemaVersion4 = 4;
    AppDatabase.open(key: testKey, path: path)
      ..db.execute('ALTER TABLE ${Tables.accounts} DROP COLUMN archived')
      ..db.execute('ALTER TABLE ${Tables.importProfiles} DROP COLUMN money_out_column')
      ..db.execute('ALTER TABLE ${Tables.importProfiles} DROP COLUMN money_in_column')
      ..db.execute(
        'INSERT INTO ${Tables.importProfiles} (id, delimiter, encoding, skip_lines, date_column, date_format, '
        'amount_column, decimal_separator, invert_sign, payee_columns, notes_columns, deleted) '
        "VALUES ('acc_1', ';', 'latin1', 2, 1, 'dd/MM/yyyy', 3, ',', 1, '2,5', '4', 0)",
      )
      ..db.userVersion = schemaVersion4
      ..close();

    final database = AppDatabase.open(key: testKey, path: path);
    addTearDown(database.close);

    expect(database.db.userVersion, AppDatabase.schemaVersion);
    expect(database.db.select('SELECT * FROM ${Tables.importProfiles}').single, {
      'id': 'acc_1',
      'delimiter': ';',
      'encoding': 'latin1',
      'skip_lines': 2,
      'date_column': 1,
      'date_format': 'dd/MM/yyyy',
      'amount_column': 3,
      'money_out_column': null,
      'money_in_column': null,
      'decimal_separator': ',',
      'invert_sign': 1,
      'payee_columns': '2,5',
      'notes_columns': '4',
      'deleted': 0,
    });
  });

  test('a version 5 database is upgraded and its accounts are not archived', () {
    const schemaVersion5 = 5;
    AppDatabase.open(key: testKey, path: path)
      ..db.execute('ALTER TABLE ${Tables.accounts} DROP COLUMN archived')
      ..db.execute(
        'INSERT INTO ${Tables.accounts} (id, name, note, initial_balance_cents, start_date, deleted, icon_code, '
        "color_value, on_budget) VALUES ('acc_1', 'PEA', '', 0, 0, 0, 0, 0, 0)",
      )
      ..db.userVersion = schemaVersion5
      ..close();

    final database = AppDatabase.open(key: testKey, path: path);
    addTearDown(database.close);

    expect(database.db.userVersion, AppDatabase.schemaVersion);
    expect(database.db.select('SELECT archived FROM ${Tables.accounts}').single['archived'], 0);
  });
}
