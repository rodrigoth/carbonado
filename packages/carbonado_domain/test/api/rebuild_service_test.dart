import 'package:test/test.dart';
import 'package:carbonado_domain/api/rebuild_service.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/sync/block.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Rebuild service test suite
// ---------------------------------------------------------------------------

const checking = Account(id: 'acc_1', name: 'Checking', initialBalanceCents: 100000, startDate: 1731700000000);

int blockCount(LocalStore store) =>
    store.database.db.select('SELECT COUNT(*) AS n FROM ${Tables.blocks}').first['n'] as int;

List<Block> blocksOf(LocalStore store) => [
  for (final row in store.database.db.select('SELECT content FROM ${Tables.blocks} ORDER BY device_id, idx'))
    Block.tryParse(row['content'] as String)!,
];

void main() {
  late LocalStore store;
  late RebuildService rebuild;

  setUp(() {
    store = LocalStore.inMemory();
    rebuild = RebuildService(store, const NullLogService());
    store.accounts.save(checking);
    store.accounts.save(checking.copyWith(name: 'Main', note: 'Joint'));
  });

  tearDown(() => store.close());

  test('a normal database has no differences', () {
    expect(rebuild.preview().data, isEmpty);
  });

  test('blocks received from another device rebuild to the same rows', () {
    final laptop = LocalStore.inMemory();
    addTearDown(laptop.close);
    laptop.accounts.save(checking.copyWith(id: 'acc_2', name: 'Savings'));
    store.blocks.receive(blocksOf(laptop));
    laptop.blocks.receive(blocksOf(store));

    expect(rebuild.preview().data, isEmpty);
    expect(RebuildService(laptop, const NullLogService()).preview().data, isEmpty);
  });

  test('a field changed without a block shows and comes back', () {
    store.database.db.execute("UPDATE ${Tables.accounts} SET name = 'Wrong' WHERE id = 'acc_1'");

    final difference = rebuild.preview().data!.single;
    final rows = rebuild.rebuild();

    expect(difference.table, Tables.accounts);
    expect(difference.rowId, 'acc_1');
    expect(difference.column, 'name');
    expect(difference.current, 'Wrong');
    expect(difference.rebuilt, 'Main');
    expect(rows.data, greaterThan(0));
    expect(store.accounts.getById('acc_1')!.name, 'Main');
    expect(rebuild.preview().data, isEmpty);
  });

  test('a row deleted without a block comes back', () {
    store.database.db.execute("DELETE FROM ${Tables.accounts} WHERE id = 'acc_1'");

    expect(rebuild.preview().data!.map((difference) => difference.rowId).toSet(), {'acc_1'});
    rebuild.rebuild();

    expect(store.accounts.getById('acc_1')!.note, 'Joint');
  });

  test('a row without a block is removed', () {
    store.database.db.execute(
      'INSERT INTO ${Tables.accounts} (id, name, note, initial_balance_cents, start_date, deleted, icon_code, '
      "color_value, on_budget) VALUES ('acc_x', 'Ghost', '', 0, 0, 0, 0, 0, 1)",
    );

    expect(rebuild.preview().data!.where((difference) => difference.rowId == 'acc_x'), isNotEmpty);
    rebuild.rebuild();

    expect(store.accounts.getById('acc_x'), isNull);
  });

  test('the rebuild writes no block', () {
    final before = blockCount(store);
    store.database.db.execute("UPDATE ${Tables.accounts} SET name = 'Wrong' WHERE id = 'acc_1'");

    rebuild.rebuild();

    expect(blockCount(store), before);
  });
}
