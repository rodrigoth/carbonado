import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/category_period.dart';
import 'package:carbonado_domain/entities/transaction.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/sync/block.dart';

import '../database/test_key.dart';

// ---------------------------------------------------------------------------
// Local store test suite
// ---------------------------------------------------------------------------

const checking = Account(id: 'acc_1', name: 'Checking', initialBalanceCents: 100000, startDate: 1731700000000);

const dinner = Transaction(
  id: 'tx_1',
  accountId: 'acc_1',
  payee: 'Restaurant',
  amountCents: -4500,
  dateOccurred: 1731700000000,
  budgetMonth: 11,
  budgetYear: 2026,
);

void main() {
  late LocalStore store;

  setUp(() => store = LocalStore.inMemory());

  tearDown(() => store.close());

  List<Block> blocks() => [
    for (final row in store.database.db.select('SELECT content FROM ${Tables.blocks} ORDER BY idx'))
      Block.tryParse(row['content'] as String)!,
  ];

  Map<String, Object?> changesOf(Block block, String rowId) => {
    for (final change in block.changes)
      if (change.rowId == rowId) change.column: change.value,
  };

  group('LocalStore', () {
    test('creates the system envelope once', () {
      final envelope = store.categories.getById(Category.systemEnvelopeId);
      expect(envelope, isNotNull);
      expect(envelope!.isSystem, isTrue);

      store.categories.ensureSystemEnvelope();
      expect(store.categories.getAll().where((c) => c.isSystem), hasLength(1));
      expect(blocks(), hasLength(1));
    });

    test('device id is 32 hex characters', () {
      final store = LocalStore.inMemory();
      expect(store.deviceId, matches(RegExp(r'^[0-9a-f]{32}$')));
      store.close();
    });

    test('different databases get different device ids', () {
      final first = LocalStore.inMemory();
      final second = LocalStore.inMemory();
      expect(second.deviceId, isNot(first.deviceId));
      first.close();
      second.close();
    });

    test('keeps the device id across reopen', () async {
      final dir = await Directory.systemTemp.createTemp('local_store_test_');
      final path = '${dir.path}${Platform.pathSeparator}app.db';

      final first = LocalStore.open(key: testKey, path: path);
      final deviceId = first.deviceId;
      first.close();

      final second = LocalStore.open(key: testKey, path: path);
      expect(second.deviceId, deviceId);
      second.close();

      await dir.delete(recursive: true);
    });
  });

  group('SyncedRepository', () {
    test('insert writes one block with every column', () {
      final before = blocks().last;
      store.accounts.save(checking);

      final block = blocks().last;
      expect(block.index, before.index + 1);
      expect(block.parent, before.hash);
      expect(block.deviceId, store.deviceId);
      expect(block.author, ChangeSource.user);
      expect(changesOf(block, 'acc_1'), containsPair('name', 'Checking'));
      expect(changesOf(block, 'acc_1').keys, containsAll(['on_budget', 'initial_balance_cents', 'deleted']));
    });

    test('update writes only the changed columns', () {
      final inserted = store.accounts.save(checking);
      final updated = store.accounts.save(inserted.copyWith(name: 'Main Checking'));

      expect(updated.name, 'Main Checking');
      expect(changesOf(blocks().last, 'acc_1'), {'name': 'Main Checking'});
    });

    test('saving an unchanged entity writes no block', () {
      final inserted = store.accounts.save(checking);
      final count = blocks().length;
      store.accounts.save(inserted);

      expect(blocks(), hasLength(count));
    });

    test('saves in one transaction share one block and keep the last value', () {
      final count = blocks().length;
      store.database.transaction(() {
        store.accounts.save(checking);
        store.accounts.save(checking.copyWith(name: 'Renamed'));
        store.transactions.save(dinner);
      });

      expect(blocks(), hasLength(count + 1));
      final block = blocks().last;
      expect(changesOf(block, 'acc_1')['name'], 'Renamed');
      expect(block.changes.where((change) => change.rowId == 'acc_1' && change.column == 'name'), hasLength(1));
      expect(changesOf(block, 'tx_1'), containsPair('payee', 'Restaurant'));
    });

    test('a block is later than the newest block even if the wall clock is behind', () {
      final futureMs = DateTime.now().add(const Duration(days: 1)).millisecondsSinceEpoch;
      store.blocks.insert(
        Block.create(
          deviceId: 'other_device',
          index: Block.firstIndex,
          parent: null,
          ts: futureMs,
          author: ChangeSource.user,
          changes: const [],
        ),
        uploaded: true,
      );
      store.accounts.save(checking);

      final block = blocks().where((block) => block.deviceId == store.deviceId).last;
      expect(block.ts, greaterThan(futureMs));
    });

    test('an agent store writes agent blocks', () {
      final agent = LocalStore.inMemory(source: ChangeSource.agent);
      addTearDown(agent.close);
      agent.accounts.save(checking);

      final row = agent.database.db.select('SELECT content FROM ${Tables.blocks} ORDER BY idx DESC LIMIT 1').first;
      expect(Block.tryParse(row['content'] as String)!.author, ChangeSource.agent);
    });

    test('the stored content parses back to the same block and hash', () {
      store.accounts.save(checking);
      final row = store.database.db.select('SELECT hash, content FROM ${Tables.blocks} ORDER BY idx DESC LIMIT 1').first;
      final block = Block.tryParse(row['content'] as String)!;

      expect(block.hash, row['hash']);
      expect(block.hash, Block.hashOf(row['content'] as String));
    });

    test('soft delete hides the row and writes the deleted flag', () {
      store.transactions.save(dinner);

      expect(store.transactions.softDelete('tx_1'), isTrue);
      expect(store.transactions.getAll(), isEmpty);
      expect(store.transactions.getById('tx_1')!.deleted, isTrue);
      expect(changesOf(blocks().last, 'tx_1'), {'deleted': 1});
    });

    test('soft delete of a missing row returns false', () {
      expect(store.transactions.softDelete('missing'), isFalse);
    });

    test('failed write inside a transaction rolls back row and block', () {
      final count = blocks().length;
      expect(
        () => store.database.transaction(() {
          store.accounts.save(checking);
          throw StateError('abort');
        }),
        throwsStateError,
      );

      expect(store.accounts.getById('acc_1'), isNull);
      expect(blocks(), hasLength(count));
    });

    test('a failed inner transaction leaves its changes out of the block', () {
      store.database.transaction(() {
        try {
          store.database.transaction(() {
            store.accounts.save(checking);
            throw StateError('abort');
          });
        } on StateError {
          store.transactions.save(dinner);
        }
      });

      expect(store.accounts.getById('acc_1'), isNull);
      expect(changesOf(blocks().last, 'acc_1'), isEmpty);
      expect(changesOf(blocks().last, 'tx_1'), isNotEmpty);
    });

    test('a failed block write rolls back the row change', () {
      store.accounts.save(checking);
      store.database.db.execute('DROP TABLE ${Tables.blocks}');

      expect(() => store.accounts.save(checking.copyWith(name: 'Renamed')), throwsA(anything));
      expect(() => store.accounts.save(checking.copyWith(id: 'acc_2')), throwsA(anything));

      expect(store.accounts.getById('acc_1')!.name, 'Checking');
      expect(store.accounts.getById('acc_2'), isNull);
    });

    test('query filters rows with parameters', () {
      store.transactions.save(dinner);
      store.transactions.save(dinner.copyWith(id: 'tx_2', budgetMonth: 12));

      final november = store.transactions.query('budget_year = ? AND budget_month = ?', [2026, 11]);
      expect(november.map((t) => t.id), ['tx_1']);
    });

    test('category round-trips through the database', () {
      store.categories.save(
        const Category(id: 'cat_1', name: 'Groceries', isRecurrent: true, type: CategoryType.expense),
      );
      final restored = store.categories.getById('cat_1')!;

      expect(restored.name, 'Groceries');
      expect(restored.isRecurrent, isTrue);
      expect(restored.type, CategoryType.expense);
    });

    test('category period round-trips through the database', () {
      store.categoryPeriods.save(
        const CategoryPeriod(id: 'per_1', categoryId: 'cat_1', month: 12, year: 2026, plannedCents: 45000),
      );
      final restored = store.categoryPeriods.getById('per_1')!;

      expect(restored.categoryId, 'cat_1');
      expect(restored.month, 12);
      expect(restored.plannedCents, 45000);
    });

    test('transaction round-trips through the database', () {
      store.transactions.save(dinner.copyWith(isReconciled: true, transferTransactionId: 'tx_2'));
      final restored = store.transactions.getById('tx_1')!;

      expect(restored.amountCents, -4500);
      expect(restored.isReconciled, isTrue);
      expect(restored.transferTransactionId, 'tx_2');
      expect(restored.budgetMonth, 11);
    });
  });
}
