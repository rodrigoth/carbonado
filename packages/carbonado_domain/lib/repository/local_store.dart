import 'dart:convert';
import 'dart:typed_data';

import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/repository/account_repository.dart';
import 'package:carbonado_domain/repository/block_repository.dart';
import 'package:carbonado_domain/repository/block_writer.dart';
import 'package:carbonado_domain/repository/budget_setting_repository.dart';
import 'package:carbonado_domain/repository/category_period_repository.dart';
import 'package:carbonado_domain/repository/category_repository.dart';
import 'package:carbonado_domain/repository/history_repository.dart';
import 'package:carbonado_domain/repository/import_profile_repository.dart';
import 'package:carbonado_domain/repository/staged_transaction_repository.dart';
import 'package:carbonado_domain/repository/transaction_repository.dart';
import 'package:carbonado_domain/sync/sync_clock.dart';
import 'package:carbonado_domain/util/id_generator.dart';

// ---------------------------------------------------------------------------
// Local store
// ---------------------------------------------------------------------------

class LocalStore {
  static const String deviceIdKey = 'device_id';
  static const String sentKeyFilesKey = 'sent_key_files';

  final AppDatabase database;
  final BlockRepository blocks;
  final BlockWriter _blockWriter;
  final HistoryRepository history;
  final AccountRepository accounts;
  final CategoryRepository categories;
  final CategoryPeriodRepository categoryPeriods;
  final TransactionRepository transactions;
  final ImportProfileRepository importProfiles;
  final StagedTransactionRepository stagedTransactions;
  final BudgetSettingRepository budgetSettings;
  int _sessionStartMs = 0;

  LocalStore._(this.database, this.blocks, this._blockWriter)
    : history = HistoryRepository(database: database),
      accounts = AccountRepository(database: database, blockWriter: _blockWriter),
      categories = CategoryRepository(database: database, blockWriter: _blockWriter),
      categoryPeriods = CategoryPeriodRepository(database: database, blockWriter: _blockWriter),
      transactions = TransactionRepository(database: database, blockWriter: _blockWriter),
      importProfiles = ImportProfileRepository(database: database, blockWriter: _blockWriter),
      stagedTransactions = StagedTransactionRepository(database: database),
      budgetSettings = BudgetSettingRepository(database: database, blockWriter: _blockWriter) {
    categories.ensureSystemEnvelope();
    startSession();
  }

  factory LocalStore.open({required Uint8List key, String? path, ChangeSource source = ChangeSource.user}) =>
      LocalStore._fromDatabase(AppDatabase.open(key: key, path: path), source);

  factory LocalStore.inMemory({ChangeSource source = ChangeSource.user}) =>
      LocalStore._fromDatabase(AppDatabase.inMemory(), source);

  factory LocalStore._fromDatabase(AppDatabase database, ChangeSource source) {
    final deviceId = _loadDeviceId(database);
    final blocks = BlockRepository(database: database);
    return LocalStore._(
      database,
      blocks,
      BlockWriter(database: database, deviceId: deviceId, clock: SyncClock(database), blocks: blocks, author: source),
    );
  }

  String get deviceId => _blockWriter.deviceId;

  int get sessionStartMs => _sessionStartMs;

  void startSession() => _sessionStartMs = _blockWriter.clock.newestMs;

  void close() => database.close();

  String? meta(String key) {
    final rows = database.db.select('SELECT value FROM ${Tables.localMeta} WHERE key = ?', [key]);
    return rows.isEmpty ? null : rows.first['value'] as String;
  }

  void setMeta(String key, String value) =>
      database.db.execute('INSERT OR REPLACE INTO ${Tables.localMeta} (key, value) VALUES (?, ?)', [key, value]);

  void removeMeta(String key) => database.db.execute('DELETE FROM ${Tables.localMeta} WHERE key = ?', [key]);

  Set<String> get sentKeyFiles => {
    for (final mac in jsonDecode(meta(sentKeyFilesKey) ?? '[]') as List<dynamic>) mac as String,
  };

  void setSentKeyFiles(Set<String> macs) => setMeta(sentKeyFilesKey, jsonEncode(macs.toList()));

  int moveToNewDevice() {
    final from = deviceId;
    final to = newId();
    final moved = database.transaction(() {
      database.db.execute('UPDATE ${Tables.localMeta} SET value = ? WHERE key = ?', [to, deviceIdKey]);
      return blocks.moveAfter(fromDeviceId: from, index: blocks.waiting(from).first.index - 1, toDeviceId: to);
    });
    _blockWriter.deviceId = to;
    return moved;
  }

  void discardFrom(int index) => database.transaction(() {
    blocks
      ..deleteFrom(deviceId, index)
      ..rebuild();
    stagedTransactions.deleteWithoutAccount();
  });

  // ---------------------------------------------------------------------------
  // Device ID
  // ---------------------------------------------------------------------------

  static String _loadDeviceId(AppDatabase database) {
    final rows = database.db.select('SELECT value FROM ${Tables.localMeta} WHERE key = ?', [deviceIdKey]);
    if (rows.isNotEmpty) {
      return rows.first['value'] as String;
    }
    final deviceId = newId();
    database.db.execute('INSERT INTO ${Tables.localMeta} (key, value) VALUES (?, ?)', [deviceIdKey, deviceId]);
    return deviceId;
  }
}
