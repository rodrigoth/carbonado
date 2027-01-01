import 'package:test/test.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/asset_split.dart';
import 'package:carbonado_domain/dto/row_ref.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/sync/block.dart';

// ---------------------------------------------------------------------------
// Block repository test suite
// ---------------------------------------------------------------------------

const checking = Account(id: 'acc_1', name: 'Checking', initialBalanceCents: 100000, startDate: 1731700000000);

List<Block> blocksOf(LocalStore store, {String? deviceId}) => [
  for (final row in store.database.db.select(
    'SELECT content FROM ${Tables.blocks} ${deviceId == null ? '' : 'WHERE device_id = ?'} ORDER BY device_id, idx',
    [?deviceId],
  ))
    Block.tryParse(row['content'] as String)!,
];

Future<void> later() => Future<void>.delayed(const Duration(milliseconds: 20));

Set<RowRef> send(LocalStore from, LocalStore to) => to.blocks.receive(blocksOf(from));

List<Map<String, Object?>> rowsOf(LocalStore store) => [
  for (final table in Tables.synced)
    for (final row in store.database.db.select('SELECT * FROM $table ORDER BY id')) {'table': table, ...row},
];

Block foreignBlock({
  required String deviceId,
  required int index,
  String? parent,
  required int ts,
  required List<BlockChange> changes,
}) =>
    Block.create(deviceId: deviceId, index: index, parent: parent, ts: ts, author: ChangeSource.user, changes: changes);

List<BlockChange> accountInsert(String name) => [
  for (final MapEntry(key: column, value: value) in (checking.copyWith(name: name).toJson()..remove('id')).entries)
    BlockChange(table: Tables.accounts, rowId: checking.id, column: column, value: value),
];

void main() {
  late LocalStore pc;
  late LocalStore laptop;

  setUp(() {
    pc = LocalStore.inMemory();
    laptop = LocalStore.inMemory();
  });

  tearDown(() {
    pc.close();
    laptop.close();
  });

  group('receive', () {
    test('a new row arrives with the same values', () {
      pc.accounts.save(checking);

      final received = send(pc, laptop);

      expect(received, contains(const RowRef(table: Tables.accounts, rowId: 'acc_1')));
      expect(laptop.accounts.getById('acc_1')!.name, 'Checking');
      expect(laptop.accounts.getById('acc_1')!.initialBalanceCents, 100000);
    });

    test('the asset classes and their amounts arrive', () {
      const split = 'guaranteed-funds:600000,stocks:400000';
      pc.accounts.save(checking.copyWith(assetSplit: AssetSplit.decode(split)));

      send(pc, laptop);

      expect(laptop.accounts.getById(checking.id)!.assetSplit.encode(), split);
    });

    test('the newest asset split wins whole on both devices', () async {
      const newest = 'stocks:300000,cash:700000';
      pc.accounts.save(checking.copyWith(assetSplit: AssetSplit.decode('stocks:1')));
      send(pc, laptop);
      pc.accounts.save(checking.copyWith(assetSplit: AssetSplit.decode('stocks:500000,bonds:500000')));
      await later();
      laptop.accounts.save(checking.copyWith(assetSplit: AssetSplit.decode(newest)));

      send(pc, laptop);
      send(laptop, pc);

      expect(pc.accounts.getById(checking.id)!.assetSplit.encode(), newest);
      expect(laptop.accounts.getById(checking.id)!.assetSplit.encode(), newest);
    });

    test('an account from version 3 of the database arrives unclassified and survives a rebuild', () {
      final block = foreignBlock(
        deviceId: 'old_device',
        index: 1,
        ts: 1,
        changes: [
          for (final change in accountInsert('PEA'))
            if (change.column != 'asset_split') change,
        ],
      );

      laptop.blocks.receive([block]);
      expect(laptop.accounts.getById(checking.id)!.assetSplit.isUnclassified, isTrue);

      final before = rowsOf(laptop);
      laptop.blocks.rebuild();
      expect(rowsOf(laptop), before);
    });

    test('an account from version 1.0.0 arrives shown in the budget and survives a rebuild', () {
      final block = foreignBlock(
        deviceId: 'old_device',
        index: 1,
        ts: 1,
        changes: [
          for (final change in accountInsert('PEA'))
            if (change.column != 'show_in_budget') change,
        ],
      );

      laptop.blocks.receive([block]);

      expect(laptop.accounts.getById(checking.id)?.name, 'PEA');
      expect(laptop.accounts.getById(checking.id)?.showInBudget, isTrue);
      final rows = rowsOf(laptop);
      expect(laptop.blocks.rebuildDifferences(), isEmpty);
      laptop.blocks.rebuild();
      expect(rowsOf(laptop), rows);
    });

    test('an upgraded account without show in budget in its blocks survives a rebuild', () {
      final values = checking.toJson();
      final columns = values.keys.join(', ');
      final marks = List.filled(values.length, '?').join(', ');
      laptop.database.db.execute('INSERT INTO ${Tables.accounts} ($columns) VALUES ($marks)', [...values.values]);
      laptop.blocks.insert(
        foreignBlock(
          deviceId: laptop.deviceId,
          index: blocksOf(laptop, deviceId: laptop.deviceId).length + 1,
          ts: 1,
          changes: [
            for (final change in accountInsert(checking.name))
              if (change.column != 'show_in_budget') change,
          ],
        ),
        uploaded: false,
      );
      final rows = rowsOf(laptop);

      expect(laptop.blocks.rebuildDifferences(), isEmpty);
      laptop.blocks.rebuild();
      expect(rowsOf(laptop), rows);
    });

    test('the archived state arrives, and so does the restore', () {
      const rent = Category(id: 'cat_1', name: 'Rent', type: CategoryType.expense);
      pc.categories
        ..save(rent)
        ..save(rent.copyWith(archived: true));
      send(pc, laptop);
      expect(laptop.categories.getById(rent.id)!.archived, isTrue);

      pc.categories.save(rent);
      send(pc, laptop);
      expect(laptop.categories.getById(rent.id)!.archived, isFalse);
    });

    test('the archived state of an account arrives, and so does the restore', () {
      pc.accounts
        ..save(checking)
        ..save(checking.copyWith(archived: true));
      send(pc, laptop);
      expect(laptop.accounts.getById(checking.id)!.archived, isTrue);

      pc.accounts.save(checking);
      send(pc, laptop);
      expect(laptop.accounts.getById(checking.id)!.archived, isFalse);
    });

    test('a category from an older version arrives not archived and survives a rebuild', () {
      const rent = Category(id: 'cat_1', name: 'Rent', type: CategoryType.expense);
      final values = rent.toJson()
        ..remove('id')
        ..remove('archived');

      laptop.blocks.receive([
        foreignBlock(
          deviceId: 'old_device',
          index: 1,
          ts: 1,
          changes: [
            for (final MapEntry(key: column, value: value) in values.entries)
              BlockChange(table: Tables.categories, rowId: rent.id, column: column, value: value),
          ],
        ),
      ]);

      expect(laptop.categories.getById(rent.id)!.archived, isFalse);
      expect(laptop.blocks.rebuildDifferences(), isEmpty);
    });

    test('receiving writes no block of this device', () {
      pc.accounts.save(checking);
      final own = blocksOf(laptop, deviceId: laptop.deviceId).length;

      send(pc, laptop);

      expect(blocksOf(laptop, deviceId: laptop.deviceId), hasLength(own));
    });

    test('receiving a block twice changes nothing', () {
      pc.accounts.save(checking);
      send(pc, laptop);
      final rows = rowsOf(laptop);

      expect(send(pc, laptop), isEmpty);
      expect(rowsOf(laptop), rows);
    });

    test('edits to different fields of one row are both kept', () {
      pc.accounts.save(checking);
      send(pc, laptop);
      pc.accounts.save(checking.copyWith(name: 'Main'));
      laptop.accounts.save(checking.copyWith(note: 'Joint'));

      send(pc, laptop);
      send(laptop, pc);

      for (final store in [pc, laptop]) {
        expect(store.accounts.getById('acc_1')!.name, 'Main');
        expect(store.accounts.getById('acc_1')!.note, 'Joint');
      }
    });

    test('the newest edit of a field wins on both devices', () async {
      pc.accounts.save(checking);
      send(pc, laptop);
      pc.accounts.save(checking.copyWith(name: 'Older'));
      await later();
      laptop.accounts.save(checking.copyWith(name: 'Newer'));

      send(pc, laptop);
      send(laptop, pc);

      expect(pc.accounts.getById('acc_1')!.name, 'Newer');
      expect(laptop.accounts.getById('acc_1')!.name, 'Newer');
    });

    test('blocks with the same timestamp are ordered by device id', () {
      const ts = 1000;
      final first = foreignBlock(deviceId: 'aaa', index: 1, ts: ts, changes: accountInsert('From aaa'));
      final second = foreignBlock(deviceId: 'bbb', index: 1, ts: ts, changes: accountInsert('From bbb'));

      pc.blocks.receive([first, second]);
      laptop.blocks.receive([second]);
      laptop.blocks.receive([first]);

      expect(pc.accounts.getById('acc_1')!.name, 'From bbb');
      expect(laptop.accounts.getById('acc_1')!.name, 'From bbb');
    });

    test('a delete reaches the other device', () {
      pc.accounts.save(checking);
      send(pc, laptop);
      pc.accounts.softDelete('acc_1');

      send(pc, laptop);

      expect(laptop.accounts.getById('acc_1')!.deleted, isTrue);
      expect(laptop.accounts.getAll().where((account) => account.id == 'acc_1'), isEmpty);
    });

    test('an edit without its insert waits for the insert', () {
      pc.accounts.save(checking);
      pc.accounts.save(checking.copyWith(name: 'Renamed'));
      final [_, insert, rename] = blocksOf(pc);

      laptop.blocks.receive([rename]);
      expect(laptop.accounts.getById('acc_1'), isNull);

      laptop.blocks.receive([insert]);
      expect(laptop.accounts.getById('acc_1')!.name, 'Renamed');
    });

    test('three devices end with the same rows in any order', () async {
      final phone = LocalStore.inMemory();
      addTearDown(phone.close);
      pc.accounts.save(checking);
      send(pc, laptop);
      send(pc, phone);
      pc.accounts.save(checking.copyWith(name: 'PC'));
      laptop.accounts.save(checking.copyWith(note: 'Laptop'));
      await later();
      phone.accounts.save(checking.copyWith(name: 'Phone', initialBalanceCents: 5));

      send(pc, laptop);
      send(phone, laptop);
      send(phone, pc);
      send(laptop, pc);
      send(laptop, phone);
      send(pc, phone);

      expect(rowsOf(laptop), rowsOf(pc));
      expect(rowsOf(phone), rowsOf(pc));
      expect(pc.accounts.getById('acc_1')!.name, 'Phone');
      expect(pc.accounts.getById('acc_1')!.note, 'Laptop');
    });

    test('a block with an unknown table, an unknown column or a newer format is not known', () {
      Block withChange(String table, String column) => foreignBlock(
        deviceId: 'aaa',
        index: 1,
        ts: 1,
        changes: [BlockChange(table: table, rowId: 'x', column: column, value: 1)],
      );
      final newer = Block.tryParse(
        withChange(Tables.accounts, 'name').content.replaceFirst('"format":1', '"format":2'),
      )!;

      expect(pc.blocks.isKnown(withChange(Tables.accounts, 'name')), isTrue);
      expect(pc.blocks.isKnown(withChange('budgets', 'name')), isFalse);
      expect(pc.blocks.isKnown(withChange(Tables.accounts, 'colour')), isFalse);
      expect(pc.blocks.isKnown(newer), isFalse);
    });
  });

  group('block content', () {
    test('a damaged content does not parse', () {
      pc.accounts.save(checking);
      final content = blocksOf(pc).last.content;

      expect(Block.tryParse(content.substring(1)), isNull);
      expect(Block.tryParse(content.replaceFirst('"author":"user"', '"author":"robot"')), isNull);
      expect(Block.tryParse(content.replaceFirst('"index":2', '"index":0')), isNull);
    });

    test('the hash changes with any change of the content', () {
      pc.accounts.save(checking);
      final block = blocksOf(pc).last;
      final changed = Block.tryParse(block.content.replaceFirst('Checking', 'Checkin9'))!;

      expect(changed.hash, isNot(block.hash));
    });
  });

  group('history', () {
    test('an agent edit shows as agent with the value before on the other device', () {
      final agent = LocalStore.inMemory(source: ChangeSource.agent);
      addTearDown(agent.close);
      send(pc, agent);
      pc.accounts.save(checking);
      send(pc, agent);
      agent.accounts.save(checking.copyWith(name: 'By agent'));
      send(agent, pc);

      final edit = pc.history.query(rowId: 'acc_1').last;
      expect(edit.source, ChangeSource.agent);
      expect(edit.isInsert, isFalse);
      expect(edit.column, 'name');
      expect(edit.oldValue, 'Checking');
      expect(edit.newValue, 'By agent');
    });

    test('the system envelope of a second device adds no history line', () {
      send(laptop, pc);

      expect(pc.history.query(table: Tables.categories).where((entry) => !entry.isInsert), isEmpty);
    });
  });
}
