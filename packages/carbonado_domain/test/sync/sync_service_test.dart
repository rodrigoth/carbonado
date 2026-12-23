import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/investment/investment_amount_input.dart';
import 'package:carbonado_domain/dto/sync_progress.dart';
import 'package:carbonado_domain/dto/sync_report.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/sync/block.dart';
import 'package:carbonado_domain/sync/block_pack.dart';
import 'package:carbonado_domain/sync/sync_cancel.dart';
import 'package:carbonado_domain/sync/sync_service.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

import '../database/test_key.dart';
import '../vault/test_vault.dart';
import 'fake_webdav_server.dart';

// ---------------------------------------------------------------------------
// Sync service test suite
// ---------------------------------------------------------------------------

const checking = Account(id: 'acc_1', name: 'Checking', initialBalanceCents: 100000, startDate: 1731700000000);
const savings = Account(id: 'acc_2', name: 'Savings', initialBalanceCents: 500000, startDate: 1731700000000);
const otherDevice = 'ffffffffffffffffffffffffffffffff';

class Device {
  final LocalStore store;
  final SyncService sync;

  Device(this.store, this.sync);

  Future<OpResult<SyncReport>> run() => sync.run();

  String get id => store.deviceId;
}

List<Map<String, Object?>> rowsOf(LocalStore store) => [
  for (final table in Tables.synced)
    for (final row in store.database.db.select('SELECT * FROM $table ORDER BY id')) {'table': table, ...row},
];

void main() {
  late FakeWebDavServer server;
  late Directory root;
  late VaultService source;
  final opened = <LocalStore>[];

  Future<VaultService> vaultCopy() async {
    final dir = await root.createTemp('device_');
    final keys = Directory('${dir.path}/${VaultService.folderName}')..createSync();
    for (final file in Directory('${root.path}/source/${VaultService.folderName}').listSync().whereType<File>()) {
      file.copySync('${keys.path}/${file.uri.pathSegments.last}');
    }
    final vault = testVaultIn(dir);
    await vault.unlock(testPassword);
    return vault;
  }

  Future<Device> device({
    LocalStore? store,
    VaultService? vault,
    String password = FakeWebDavServer.password,
    bool safeCreate = true,
  }) async {
    final local = store ?? LocalStore.inMemory();
    opened.add(local);
    final deviceVault = vault ?? await vaultCopy();
    final dir = await root.createTemp('account_');
    final accounts = WebDavAccountService(
      deviceVault,
      const NullLogService(),
      path: '${dir.path}/${WebDavAccountService.fileName}',
    );
    await accounts.store(server.account(password: password, safeCreate: safeCreate));
    return Device(local, SyncService(local, deviceVault, accounts, const NullLogService()));
  }

  Future<List<int>> encode(Block block) => source.syncCipher!.encrypt(gzip.encode(utf8.encode(block.content)));

  setUp(() async {
    server = await FakeWebDavServer.start();
    server.folders.add('');
    root = await Directory.systemTemp.createTemp('sync_service_test_');
    source = await createTestVault(Directory('${root.path}/source')..createSync());
  });

  tearDown(() async {
    for (final store in opened) {
      store.close();
    }
    opened.clear();
    await server.close();
    await root.delete(recursive: true);
  });

  group('two devices', () {
    test('a change reaches the other device', () async {
      final pc = await device();
      final laptop = await device();
      await pc.run();
      await laptop.run();
      pc.store.accounts.save(checking);

      final sent = await pc.run();
      final received = await laptop.run();

      expect(sent.data!.sentChanges, 1);
      expect(received.data!.receivedChanges, 1);
      expect(laptop.store.accounts.getById('acc_1')!.name, 'Checking');
    });

    test('syncing again sends and receives nothing', () async {
      final pc = await device();
      final laptop = await device();
      pc.store.accounts.save(checking);
      await pc.run();
      await laptop.run();

      final again = await laptop.run();

      expect(again.ok, isTrue);
      expect(again.warning, isNull);
      expect(again.data!.receivedChanges, 0);
      expect(again.data!.sentChanges, 0);
    });

    test('edits on both devices meet on both devices', () async {
      final pc = await device();
      final laptop = await device();
      pc.store.accounts.save(checking);
      await pc.run();
      await laptop.run();
      pc.store.accounts.save(checking.copyWith(name: 'Main'));
      laptop.store.accounts.save(checking.copyWith(note: 'Joint'));

      await pc.run();
      await laptop.run();
      await pc.run();

      for (final store in [pc.store, laptop.store]) {
        expect(store.accounts.getById('acc_1')!.name, 'Main');
        expect(store.accounts.getById('acc_1')!.note, 'Joint');
      }
    });
  });

  test('three devices end with the same rows', () async {
    final devices = [await device(), await device(), await device()];
    devices[0].store.accounts.save(checking);
    devices[1].store.accounts.save(savings);
    devices[2].store.accounts.save(checking.copyWith(id: 'acc_3', name: 'Card'));

    for (var round = 0; round < 2; round++) {
      for (final device in devices) {
        await device.run();
      }
    }

    expect(rowsOf(devices[1].store), rowsOf(devices[0].store));
    expect(rowsOf(devices[2].store), rowsOf(devices[0].store));
    expect(devices[0].store.accounts.getAll(), hasLength(3));
  });

  group('holdings', () {
    const month = '2026-10';
    late Device pc;
    late Device laptop;

    InvestmentService investments(Device device) => InvestmentService(device.store, const NullLogService());

    void enter(Device device, String holding, int cents) => expect(
      investments(device)
          .save(
            accountId: 'pea',
            month: month,
            amounts: [InvestmentAmountInput(investmentId: holding, amountCents: cents)],
          )
          .ok,
      isTrue,
    );

    int balance(Device device) => AccountService(
      device.store,
      const NullLogService(),
    ).balanceCents(device.store.accounts.getById('pea')!);

    setUp(() async {
      pc = await device();
      laptop = await device();
      pc.store.accounts.save(
        const Account(id: 'pea', name: 'PEA', onBudget: false, initialBalanceCents: 0, startDate: 1731700000000),
      );
      for (final id in ['world', 'europe']) {
        pc.store.investments.save(
          Investment(id: id, accountId: 'pea', name: id, assetClass: AssetClass.equities),
        );
      }
      await pc.run();
      await laptop.run();
    });

    test('different holdings entered on two devices give the total on both', () async {
      enter(pc, 'world', 600000);
      enter(laptop, 'europe', 200000);

      await pc.run();
      await laptop.run();
      await pc.run();

      expect([balance(pc), balance(laptop)], [800000, 800000]);
      expect(rowsOf(laptop.store), rowsOf(pc.store));
      for (final device in [laptop, pc]) {
        final again = await device.run();
        expect([again.data!.receivedChanges, again.data!.sentChanges], [0, 0]);
      }
    });

    test('a transfer and an amount entered on two devices give the total on both', () async {
      pc.store.accounts.save(checking);
      await pc.run();
      await laptop.run();
      enter(pc, 'world', 600000);
      TransactionService(laptop.store, const NullLogService()).createTransfer(
        fromAccountId: checking.id,
        toAccountId: 'pea',
        amountCents: 50000,
        date: '2026-10-05',
      );

      await pc.run();
      await laptop.run();
      await pc.run();

      expect([balance(pc), balance(laptop)], [600000, 600000]);
    });

    test('a reconciled month keeps the date and the visibility of its adjustment', () async {
      enter(pc, 'world', 600000);
      await pc.run();
      await laptop.run();
      final before = pc.store.transactions.getAll().single;
      ReconciliationService(pc.store, const NullLogService()).reconcile(
        accountId: 'pea',
        statementBalanceCents: 600000,
        statementDate: '2026-10-31',
      );
      laptop.store.transactions.save(
        before.copyWith(
          amountCents: 0,
          dateOccurred: before.dateOccurred - Duration.millisecondsPerDay,
          deleted: true,
        ),
      );

      await laptop.run();
      await pc.run();
      await laptop.run();

      for (final device in [pc, laptop]) {
        final after = device.store.transactions.getById(before.id)!;
        expect([after.amountCents, after.dateOccurred, after.deleted], [600000, before.dateOccurred, false]);
      }
    });

    test('devices that cannot read all the changes stop sending', () async {
      final phone = await device();
      await phone.run();
      phone.store.accounts.save(checking);
      await phone.run();
      server.files[SyncService.blockPath(phone.id, 1)] = [1, 2, 3];
      enter(pc, 'world', 600000);
      enter(laptop, 'europe', 200000);
      await pc.run();
      await laptop.run();
      await pc.run();

      for (final device in [laptop, pc, laptop]) {
        final again = await device.run();
        expect(again.warning, '${SyncStrings.damaged}\n${InvestmentStrings.balancesOutdated}');
        expect(again.data!.sentChanges, 0);
      }
    });

    for (final pcFirst in [true, false]) {
      test('a reconciled month keeps its balance and gives a warning (locked device first: $pcFirst)', () async {
        enter(pc, 'world', 600000);
        await pc.run();
        await laptop.run();
        ReconciliationService(pc.store, const NullLogService()).reconcile(
          accountId: 'pea',
          statementBalanceCents: 600000,
          statementDate: '2026-10-31',
        );
        enter(laptop, 'world', 650000);

        final order = pcFirst ? [pc, laptop] : [laptop, pc];
        for (final device in [...order, ...order]) {
          await device.run();
        }

        final expected = InvestmentStrings.lockedMonth(
          'PEA',
          month,
          Money.formatCurrency(600000),
          Money.formatCurrency(650000),
        );
        expect([balance(pc), balance(laptop)], [600000, 600000]);
        expect(rowsOf(laptop.store), rowsOf(pc.store));
        for (final device in order) {
          final again = await device.run();
          expect(again.data!.sentChanges, 0);
          expect(again.warning, expected);
        }
      });
    }
  });

  group('cancel', () {
    test('a sync cancelled during the upload stops and the next sync sends the rest', () async {
      final pc = await device();
      final laptop = await device();
      for (var index = 0; index < 20; index++) {
        pc.store.accounts.save(checking.copyWith(id: 'acc_$index', name: 'Account $index'));
      }
      final cancel = SyncCancel();

      final cancelled = await pc.sync.run(
        cancel: cancel,
        onProgress: (progress) {
          if (progress.step == SyncStep.upload && progress.done == 5) cancel.request();
        },
      );
      final pending = pc.sync.pendingChanges().data;
      final next = await pc.run();
      await laptop.run();

      expect(cancelled.code, OpErrorCode.cancelled);
      expect(cancelled.message, SyncStrings.cancelled);
      expect(pending, greaterThan(0));
      expect(next.ok, isTrue);
      expect(pc.sync.pendingChanges().data, 0);
      expect(laptop.store.accounts.getById('acc_19')!.name, 'Account 19');
    });

    test('a sync cancelled before it starts changes nothing', () async {
      final pc = await device();
      pc.store.accounts.save(checking);
      final pending = pc.sync.pendingChanges().data;

      final cancelled = await pc.sync.run(cancel: SyncCancel()..request());

      expect(cancelled.code, OpErrorCode.cancelled);
      expect(pc.sync.pendingChanges().data, pending);
    });
  });

  group('server files', () {
    test('blocks are encrypted files and each device keeps one head', () async {
      final pc = await device();
      pc.store.accounts.save(checking);
      await pc.run();
      pc.store.accounts.save(checking.copyWith(name: 'Main'));
      await pc.run();

      final last = pc.store.blocks.last(pc.id)!;
      expect(server.files.keys.where((path) => path.startsWith('heads/')), [
        'heads/${pc.id}.${last.index}.${last.hash}',
      ]);
      for (var index = 1; index <= last.index; index++) {
        final bytes = server.files[SyncService.blockPath(pc.id, index)]!;
        expect(utf8.decode(bytes, allowMalformed: true), isNot(contains('Checking')));
      }
    });

    test('a lost own head is written again', () async {
      final pc = await device();
      pc.store.accounts.save(checking);
      await pc.run();
      server.files.removeWhere((path, _) => path.startsWith('heads/'));

      final result = await pc.run();

      expect(result.ok, isTrue);
      expect(server.files.keys.where((path) => path.startsWith('heads/')), hasLength(1));
      final laptop = await device();
      await laptop.run();
      expect(laptop.store.accounts.getById('acc_1'), isNotNull);
    });
  });

  group('counts', () {
    test('pending changes count the rows not sent yet', () async {
      final pc = await device();
      await pc.run();
      pc.store.accounts.save(checking);
      pc.store.accounts.save(checking.copyWith(name: 'Main'));

      expect(pc.sync.pendingChanges().data, 1);
      await pc.run();
      expect(pc.sync.pendingChanges().data, 0);
    });

    test('devices with changes counts the heads ahead of this device', () async {
      final pc = await device();
      final laptop = await device();
      pc.store.accounts.save(checking);
      await pc.run();

      expect((await laptop.sync.devicesWithChanges()).data, 1);
      await laptop.run();
      expect((await laptop.sync.devicesWithChanges()).data, 0);
    });
  });

  group('errors', () {
    test('a damaged block skips that device and keeps the others', () async {
      final pc = await device();
      final phone = await device();
      final laptop = await device();
      pc.store.accounts.save(checking);
      phone.store.accounts.save(savings);
      await pc.run();
      await phone.run();
      final path = SyncService.blockPath(pc.id, 1);
      final good = server.files[path]!;
      server.files[path] = [...good]..[good.length ~/ 2] ^= 1;

      final result = await laptop.run();

      expect(result.ok, isTrue);
      expect(result.warning, SyncStrings.damaged);
      expect(laptop.store.accounts.getById('acc_1'), isNull);
      expect(laptop.store.accounts.getById('acc_2'), isNotNull);

      server.files[path] = good;
      await laptop.run();
      expect(laptop.store.accounts.getById('acc_1'), isNotNull);
    });

    test('a missing block skips that device', () async {
      final pc = await device();
      pc.store.accounts.save(checking);
      await pc.run();
      server.files.remove(SyncService.blockPath(pc.id, 1));

      final result = await (await device()).run();

      expect(result.warning, SyncStrings.damaged);
    });

    test('a block with an unknown column is not saved', () async {
      final laptop = await device();
      final block = Block.create(
        deviceId: otherDevice,
        index: 1,
        parent: null,
        ts: 1,
        author: ChangeSource.user,
        changes: const [BlockChange(table: Tables.accounts, rowId: 'acc_9', column: 'colour', value: 1)],
      );
      server.folders.addAll(['heads', 'blocks', 'blocks/$otherDevice', 'blocks/$otherDevice/0']);
      server.files[SyncService.blockPath(otherDevice, 1)] = await encode(block);
      server.files['heads/$otherDevice.1.${block.hash}'] = const [];

      final result = await laptop.run();

      expect(result.warning, SyncStrings.updateNeeded);
      expect(laptop.store.blocks.last(otherDevice), isNull);
    });

    test('an unknown head name shows the update warning', () async {
      server.folders.add('heads');
      server.files['heads/readme.txt'] = const [];

      final result = await (await device()).run();

      expect(result.ok, isTrue);
      expect(result.warning, SyncStrings.updateNeeded);
    });

    test('a wrong login stops the sync', () async {
      final result = await (await device(password: 'wrong')).run();

      expect(result.ok, isFalse);
      expect(result.message, WebDavStrings.loginFailed);
    });

    test('a device without an account cannot sync', () async {
      final store = LocalStore.inMemory();
      opened.add(store);
      final vault = await vaultCopy();
      final sync = SyncService(
        store,
        vault,
        WebDavAccountService(vault, const NullLogService(), path: '${root.path}/${WebDavAccountService.fileName}'),
        const NullLogService(),
      );

      expect((await sync.run()).message, SyncStrings.noAccount);
    });
  });

  group('repair', () {
    test('a missing own block is uploaded again on the next sync', () async {
      final pc = await device();
      pc.store.accounts.save(checking);
      await pc.run();
      pc.store.accounts.save(checking.copyWith(name: 'Main'));
      await pc.run();
      final path = SyncService.blockPath(pc.id, 1);
      server.files.remove(path);

      await pc.run();

      final last = pc.store.blocks.last(pc.id)!;
      expect(server.files, contains(path));
      expect(server.files.keys.where((path) => path.startsWith('heads/')), [
        'heads/${pc.id}.${last.index}.${last.hash}',
      ]);
    });

    test('repair fills an empty server and a new device gets all the data', () async {
      final pc = await device();
      final laptop = await device();
      pc.store.accounts.save(checking);
      laptop.store.accounts.save(savings);
      await pc.run();
      await laptop.run();
      await pc.run();
      server.files.clear();
      server.folders
        ..clear()
        ..add('');

      final report = await pc.sync.repairStorage();
      final phone = await device();
      await phone.run();

      expect(report.data!.uploadedBlocks, report.data!.checkedBlocks);
      expect(report.data!.writtenHeads, 2);
      expect(rowsOf(phone.store), rowsOf(pc.store));
    });

    test('repair on a complete server uploads nothing', () async {
      final pc = await device();
      pc.store.accounts.save(checking);
      await pc.run();

      final report = await pc.sync.repairStorage();

      expect(report.data!.uploadedBlocks, 0);
      expect(report.data!.writtenHeads, 0);
    });

    test('full check uploads a damaged block again', () async {
      final pc = await device();
      final laptop = await device();
      pc.store.accounts.save(checking);
      await pc.run();
      await laptop.run();
      final path = SyncService.blockPath(pc.id, 1);
      server.files[path] = [...server.files[path]!]..[10] ^= 1;

      final report = await laptop.sync.fullCheck();
      final phone = await device();
      final received = await phone.run();

      expect(report.data!.uploadedBlocks, 1);
      expect(report.data!.notRepairedBlocks, 0);
      expect(received.warning, isNull);
      expect(phone.store.accounts.getById('acc_1'), isNotNull);
    });

    test('full check counts a damaged block this device does not have', () async {
      final pc = await device();
      pc.store.accounts.save(checking);
      await pc.run();
      server.files.remove(SyncService.blockPath(pc.id, 1));

      final report = await (await device()).sync.fullCheck();

      expect(report.data!.notRepairedBlocks, 1);
      expect(report.data!.uploadedBlocks, 0);
    });
  });

  group('packs', () {
    const fullFolder = SyncService.blocksPerFolder - 1;

    Future<Device> filled() async {
      final pc = await device();
      var count = 0;
      while ((pc.store.blocks.last(pc.id)?.index ?? 0) < fullFolder) {
        pc.store.accounts.save(checking.copyWith(name: 'Checking ${count++}'));
      }
      await pc.run();
      return pc;
    }

    Iterable<String> singlesOf(String deviceId) =>
        server.files.keys.where((path) => path.startsWith('${SyncService.folderPath(deviceId, 0)}/'));

    test('a full folder becomes one pack that a new device reads', () async {
      final pc = await filled();
      pc.store.accounts.save(savings);
      final sent = await pc.run();
      final laptop = await device();
      final received = await laptop.run();

      expect(sent.data!.sentChanges, 1);
      expect(server.files, contains(SyncService.packPath(pc.id, 0)));
      expect(server.folders, isNot(contains(SyncService.folderPath(pc.id, 0))));
      expect(singlesOf(pc.id), isEmpty);
      expect(server.files, contains(SyncService.blockPath(pc.id, fullFolder + 1)));
      expect(received.warning, isNull);
      expect(rowsOf(laptop.store), rowsOf(pc.store));
    });

    test('a folder left next to its pack is deleted on the next sync', () async {
      final pc = await filled();
      final pack = server.files[SyncService.packPath(pc.id, 0)];
      server.folders.add(SyncService.folderPath(pc.id, 0));
      server.files[SyncService.blockPath(pc.id, 1)] = const [1];

      await pc.run();

      expect(server.folders, isNot(contains(SyncService.folderPath(pc.id, 0))));
      expect(singlesOf(pc.id), isEmpty);
      expect(server.files[SyncService.packPath(pc.id, 0)], pack);
    });

    test('a lost own head does not upload packed blocks again', () async {
      final pc = await filled();
      server.files.removeWhere((path, _) => path.startsWith('heads/'));

      final result = await pc.run();

      expect(result.ok, isTrue);
      expect(server.files.keys.where((path) => path.startsWith('heads/')), hasLength(1));
      expect(singlesOf(pc.id), isEmpty);
    });

    test('repair counts packed blocks as present', () async {
      final pc = await filled();

      final report = await pc.sync.repairStorage();

      expect(report.data!.checkedBlocks, fullFolder);
      expect(report.data!.uploadedBlocks, 0);
    });

    test('a damaged pack skips that device', () async {
      final pc = await filled();
      final path = SyncService.packPath(pc.id, 0);
      server.files[path] = [...server.files[path]!]..[10] ^= 1;

      final result = await (await device()).run();

      expect(result.warning, SyncStrings.damaged);
    });

    test('full check writes a damaged pack again', () async {
      final pc = await filled();
      final laptop = await device();
      await laptop.run();
      final path = SyncService.packPath(pc.id, 0);
      server.files[path] = [...server.files[path]!]..[10] ^= 1;

      final report = await laptop.sync.fullCheck();
      final phone = await device();
      final received = await phone.run();

      expect(report.data!.uploadedBlocks, fullFolder);
      expect(report.data!.notRepairedBlocks, 0);
      expect(received.warning, isNull);
      expect(rowsOf(phone.store), rowsOf(pc.store));
    });

    test('a pack with a newer format shows the update warning', () async {
      final pc = await filled();
      server.files[SyncService.packPath(pc.id, 0)] = await source.syncCipher!.encrypt(
        gzip.encode(utf8.encode(jsonEncode({BlockPack.formatField: BlockPack.formatVersion + 1}))),
      );
      final laptop = await device();

      final result = await laptop.run();

      expect(result.warning, SyncStrings.updateNeeded);
      expect(laptop.store.blocks.last(pc.id), isNull);
    });
  });

  group('copies of one database', () {
    late Directory dir;

    setUp(() async => dir = await Directory.systemTemp.createTemp('sync_service_test_'));

    tearDown(() async {
      for (final store in opened) {
        store.close();
      }
      opened.clear();
      await dir.delete(recursive: true);
    });

    LocalStore open(String name) => LocalStore.open(key: testKey, path: '${dir.path}/$name');

    Future<Device> backUp({bool safeCreate = true}) async {
      final pc = await device(store: open('app.db'), safeCreate: safeCreate);
      pc.store.accounts.save(checking);
      await pc.run();
      pc.store.close();
      opened.remove(pc.store);
      File('${dir.path}/app.db').copySync('${dir.path}/backup.db');

      final later = await device(store: open('app.db'), safeCreate: safeCreate);
      later.store.accounts.save(checking.copyWith(name: 'Main'));
      await later.run();
      return later;
    }

    test('a database restored from a backup downloads its own blocks', () async {
      await backUp();
      final restored = await device(store: open('backup.db'));

      final result = await restored.run();

      expect(result.ok, isTrue);
      expect(result.warning, SyncStrings.restored);
      expect(restored.store.accounts.getById('acc_1')!.name, 'Main');
    });

    test('a copy that wrote the same index moves to a new device and keeps both edits', () async {
      final original = await backUp();
      final copy = await device(store: open('backup.db'));
      final oldId = copy.id;
      copy.store.accounts.save(savings);

      final result = await copy.run();

      expect(result.ok, isTrue);
      expect(result.warning, SyncStrings.movedDevice);
      expect(copy.id, isNot(oldId));
      expect(copy.store.accounts.getById('acc_1')!.name, 'Main');
      expect(copy.store.accounts.getById('acc_2'), isNotNull);

      expect((await original.run()).ok, isTrue);
      expect(original.id, oldId);
      expect(original.store.accounts.getById('acc_2'), isNotNull);

      final third = await device();
      expect((await third.run()).ok, isTrue);
      expect(third.store.accounts.getById('acc_1')!.name, 'Main');
      expect(third.store.accounts.getById('acc_2'), isNotNull);
      expect(rowsOf(third.store), rowsOf(copy.store));
      expect(rowsOf(original.store), rowsOf(copy.store));
    });

    test('a copy moves to a new device only once', () async {
      await backUp();
      final copy = await device(store: open('backup.db'));
      copy.store.accounts.save(savings);
      await copy.run();
      final movedId = copy.id;
      copy.store.accounts.save(savings.copyWith(name: 'Spare'));

      final result = await copy.run();

      expect(result.ok, isTrue);
      expect(result.warning, isNull);
      expect(copy.id, movedId);
      expect(copy.store.blocks.last(movedId)!.index, 2);
      expect(server.files.keys.where((path) => path.startsWith('heads/$movedId.2.')), hasLength(1));
    });

    test('the newest edit of one row wins after a copy moves to a new device', () async {
      final original = await backUp();
      final copy = await device(store: open('backup.db'));
      copy.store.accounts.save(checking.copyWith(name: 'Copy'));

      expect((await copy.run()).ok, isTrue);
      expect((await original.run()).ok, isTrue);

      expect(copy.store.accounts.getById('acc_1')!.name, 'Copy');
      expect(original.store.accounts.getById('acc_1')!.name, 'Copy');
    });

    for (final safeCreate in [true, false]) {
      test('a copy that writes a block the server has keeps the server files (safe create: $safeCreate)', () async {
        server.ignoreIfNoneMatch = !safeCreate;
        await backUp(safeCreate: safeCreate);
        server.files.removeWhere((path, _) => path.startsWith('heads/'));
        final stored = {...server.files};
        final copy = await device(store: open('backup.db'), safeCreate: safeCreate);
        copy.store.accounts.save(checking.copyWith(name: 'Copy'));

        final result = await copy.run();

        expect(result.ok, isTrue);
        expect(result.warning, SyncStrings.movedDevice);
        for (final MapEntry(key: path, value: bytes) in stored.entries) {
          expect(server.files[path], bytes, reason: path);
        }
        expect(server.files.keys.where((path) => path.contains(copy.id)), isNotEmpty);
      });
    }
  });
}
