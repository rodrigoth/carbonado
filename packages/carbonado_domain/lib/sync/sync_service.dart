import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:carbonado_domain/api/op_helpers.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/dto/row_ref.dart';
import 'package:carbonado_domain/dto/storage_report.dart';
import 'package:carbonado_domain/dto/sync_progress.dart';
import 'package:carbonado_domain/dto/sync_report.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/sync/block.dart';
import 'package:carbonado_domain/sync/block_pack.dart';
import 'package:carbonado_domain/sync/sync_cancel.dart';
import 'package:carbonado_domain/sync/webdav_client.dart';
import 'package:carbonado_domain/vault/sync_cipher.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Manual sync through WebDAV
// ---------------------------------------------------------------------------

class SyncService {
  static const String headsFolder = 'heads';
  static const String blocksFolder = 'blocks';
  static const String blockExtension = '.blk';
  static const String packExtension = '.pack';
  static const int blocksPerFolder = 1000;
  static const int parallelRequests = 8;

  final LocalStore _store;
  final VaultService _vault;
  final WebDavAccountService _accounts;
  final LogService _log;

  SyncService(this._store, this._vault, this._accounts, this._log);

  String get deviceId => _store.deviceId;

  OpResult<int> pendingChanges() {
    final keyFiles = _vault.keyFileMacs.difference(_store.sentKeyFiles).length;
    return OpResult.okData(_store.blocks.pendingRows(_store.deviceId) + keyFiles);
  }

  Future<OpResult<int>> devicesWithChanges() => _withClient('Sync status', (client) async {
    final heads = await _readHeads(client);
    return OpResult.okData(
      heads.newest.values
          .where(
            (head) => head.deviceId != _store.deviceId && head.index > (_store.blocks.last(head.deviceId)?.index ?? 0),
          )
          .length,
    );
  });

  Future<OpResult<SyncReport>> run({SyncProgressListener? onProgress, SyncCancel? cancel}) =>
      _withRun('Sync', onProgress, cancel, (run) => run.sync());

  Future<OpResult<StorageReport>> repairStorage({SyncProgressListener? onProgress, SyncCancel? cancel}) =>
      _withRun('Repair storage', onProgress, cancel, (run) => run.repair());

  Future<OpResult<StorageReport>> fullCheck({SyncProgressListener? onProgress, SyncCancel? cancel}) =>
      _withRun('Full check', onProgress, cancel, (run) => run.fullCheck());

  static String devicePath(String deviceId) => '$blocksFolder/$deviceId';

  static String folderPath(String deviceId, int folder) => '${devicePath(deviceId)}/$folder';

  static String blockPath(String deviceId, int index) =>
      '${folderPath(deviceId, index ~/ blocksPerFolder)}/$index$blockExtension';

  static String packPath(String deviceId, int folder) => '${devicePath(deviceId)}/$folder$packExtension';

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<OpResult<T>> _withClient<T>(String action, Future<OpResult<T>> Function(WebDavClient client) body) async {
    final account = await _accounts.load();
    if (account == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notFound,
        message: SyncStrings.noAccount,
        detail: '$action refused: no WebDAV account',
      );
    }
    final client = WebDavClient(account);
    try {
      return await body(client);
    } on WebDavException catch (error) {
      return failWithLog(
        _log,
        code: error.isUnauthorized ? OpErrorCode.unauthorized : OpErrorCode.serviceFailure,
        message: error.userMessage,
        detail: '$action stopped: ${error.detail}',
      );
    } finally {
      client.close();
    }
  }

  Future<OpResult<T>> _withRun<T>(
    String action,
    SyncProgressListener? onProgress,
    SyncCancel? cancel,
    Future<T> Function(_SyncRun run) body,
  ) => _withClient(action, (client) async {
    final cipher = _vault.syncCipher;
    if (cipher == null) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: VaultStrings.locked,
        detail: '$action refused: vault is locked',
      );
    }
    onProgress?.call(const SyncProgress(step: SyncStep.keys));
    final exchanged = await _vault.exchangeKeys(client);
    final keys = exchanged.data;
    if (keys == null) {
      return OpResult.fail(
        code: exchanged.code ?? OpErrorCode.serviceFailure,
        message: exchanged.message ?? VaultStrings.fileUnreadable,
      );
    }
    _store.setSentKeyFiles(keys.serverMacs);
    final run = _SyncRun(this, client, cipher, keys.sentCount, onProgress, cancel);
    try {
      return OpResult.okData(await body(run)).withWarning(run.warning);
    } on _CancelledException catch (error) {
      return failWithLog(
        _log,
        code: OpErrorCode.cancelled,
        message: SyncStrings.cancelled,
        detail: '$action cancelled during the ${error.step.name} step',
      );
    } on _ForkedException catch (error) {
      return failWithLog(
        _log,
        code: OpErrorCode.notAllowed,
        message: SyncStrings.forked,
        detail: '$action stopped: ${error.detail}',
      );
    }
  });

  static Future<_Heads> _readHeads(WebDavClient client) async {
    final all = <_Head>[];
    final unknown = <String>[];
    for (final name in await client.list(headsFolder)) {
      final head = _Head.tryParse(name);
      if (head == null) {
        unknown.add(name);
      } else {
        all.add(head);
      }
    }
    final newest = <String, _Head>{};
    for (final head in all) {
      if (head.index > (newest[head.deviceId]?.index ?? 0)) newest[head.deviceId] = head;
    }
    return _Heads(all: all, newest: newest, unknown: unknown);
  }
}

// ---------------------------------------------------------------------------
// One sync run
// ---------------------------------------------------------------------------

class _SyncRun {
  final SyncService _service;
  final WebDavClient _client;
  final SyncCipher _cipher;
  final Set<String> _warnings = {};
  final Set<RowRef> _received = {};
  final Set<String> _folders = {};
  final int _sentKeyFiles;
  final SyncProgressListener? _onProgress;
  final SyncCancel? _cancel;
  SyncStep _step = SyncStep.keys;
  int _done = 0;
  int _total = 0;

  _SyncRun(this._service, this._client, this._cipher, this._sentKeyFiles, this._onProgress, this._cancel);

  LocalStore get _store => _service._store;

  LogService get _log => _service._log;

  String get _deviceId => _store.deviceId;

  String? get warning => _warnings.isEmpty ? null : _warnings.join('\n');

  Future<SyncReport> sync() async {
    try {
      return await _syncOnce();
    } on _ForkedException catch (error) {
      if (_store.blocks.waiting(_deviceId).isEmpty) rethrow;
      final from = _deviceId;
      final moved = _store.moveToNewDevice();
      _warn(SyncStrings.movedDevice, 'Sync moved $moved blocks of $from to the new device $_deviceId: ${error.detail}');
      return _syncOnce();
    }
  }

  Future<SyncReport> _syncOnce() async {
    final heads = await _readHeads();
    if (heads.unknown.isNotEmpty) {
      _warn(SyncStrings.updateNeeded, 'Sync ignored unknown head names: ${heads.unknown.join(', ')}');
    }
    final packs = await _packsOn(_deviceId);
    _start(SyncStep.download, _missingBlocks(heads));
    final lastSent = _store.blocks.lastUploadedIndex(_deviceId);
    await _syncOwnHead(heads.newest[_deviceId]);
    await _checkOwnFolder(packs);
    for (final head in heads.newest.values) {
      if (head.deviceId != _deviceId) await _receive(head);
    }
    final sent = _store.blocks.pendingRows(_deviceId) + _sentKeyFiles;
    await _upload(heads.all, packs, lastSent);
    await _packOwnFolders();
    _log.info('Sync done: ${_received.length} rows received, $sent changes sent, ${_warnings.length} warnings');
    return SyncReport(receivedChanges: _received.length, sentChanges: sent);
  }

  // ---------------------------------------------------------------------------
  // Own head
  // ---------------------------------------------------------------------------

  Future<void> _syncOwnHead(_Head? head) async {
    final uploaded = _store.blocks.lastUploadedIndex(_deviceId);
    final headIndex = head?.index ?? 0;
    if (headIndex < uploaded) {
      _log.warn('Own head $headIndex is behind the last uploaded block $uploaded, uploading again');
      _store.blocks.markWaitingAfter(_deviceId, headIndex);
    }
    if (head != null && head.index > uploaded) {
      if (_store.blocks.waiting(_deviceId).isNotEmpty) {
        throw _ForkedException('own head ${head.index} is ahead of the last uploaded block $uploaded');
      }
      if (await _receive(head)) _warn(SyncStrings.restored, 'Own blocks after $uploaded were downloaded');
    }
  }

  // ---------------------------------------------------------------------------
  // Receive path
  // ---------------------------------------------------------------------------

  Future<bool> _receive(_Head head) async {
    final last = _store.blocks.last(head.deviceId);
    final from = (last?.index ?? 0) + 1;
    if (head.index < from) return false;

    var index = from;
    var parent = last?.hash;
    try {
      await for (final contents in _download(head.deviceId, from, head.index, await _packsOn(head.deviceId))) {
        final blocks = <Block>[];
        for (final content in contents) {
          final block = content == null ? null : Block.tryParse(content);
          if (block == null) {
            return content != null && Block.isNewerFormat(content)
                ? _skip(head, SyncStrings.updateNeeded, 'block $index has a newer format')
                : _skip(head, SyncStrings.damaged, 'block $index is missing or unreadable');
          }
          if (!_store.blocks.isKnown(block)) {
            return _skip(head, SyncStrings.updateNeeded, 'block $index has a newer format, table or column');
          }
          if (block.deviceId != head.deviceId || block.index != index || block.parent != parent) {
            return _skip(head, SyncStrings.damaged, 'block $index does not continue the chain');
          }
          blocks.add(block);
          parent = block.hash;
          index++;
        }
        if (index > head.index && parent != head.hash) {
          return _skip(head, SyncStrings.damaged, 'the last block does not match the head');
        }
        _received.addAll(_store.blocks.receive(blocks));
        _advance(blocks.length);
      }
    } on _NewerPackException catch (error) {
      return _skip(head, SyncStrings.updateNeeded, error.detail);
    }

    _log.info('Sync applied blocks $from to ${head.index} of ${head.deviceId}');
    return true;
  }

  Stream<List<String?>> _download(String deviceId, int from, int to, Set<int> packs) async* {
    var start = from;
    while (start <= to) {
      final folder = start ~/ SyncService.blocksPerFolder;
      final folderEnd = min(to, _lastIndexOf(folder));
      if (packs.contains(folder)) {
        final pack = await _downloadPack(deviceId, folder);
        yield [for (var index = start; index <= folderEnd; index++) pack?.contents[index - _firstIndexOf(folder)]];
        start = folderEnd + 1;
      } else {
        final end = min(folderEnd, start + SyncService.parallelRequests - 1);
        yield await Future.wait([for (var index = start; index <= end; index++) _downloadOne(deviceId, index)]);
        start = end + 1;
      }
    }
  }

  Future<BlockPack?> _downloadPack(String deviceId, int folder) async {
    final bytes = await _client.get(SyncService.packPath(deviceId, folder));
    final content = bytes == null ? null : await _decode(bytes);
    if (content == null) return null;
    if (BlockPack.isNewerFormat(content)) throw _NewerPackException('pack $folder has a newer format');

    final pack = BlockPack.tryParse(content);
    return pack != null &&
            pack.deviceId == deviceId &&
            pack.folder == folder &&
            pack.contents.length == _countOf(folder)
        ? pack
        : null;
  }

  Future<String?> _downloadOne(String deviceId, int index) async {
    final bytes = await _client.get(SyncService.blockPath(deviceId, index));
    return bytes == null ? null : _decode(bytes);
  }

  bool _skip(_Head head, String warning, String detail) {
    _warn(warning, 'Sync skipped device ${head.deviceId}: $detail');
    return false;
  }

  void _warn(String warning, String detail) {
    _warnings.add(warning);
    _log.warn(detail);
  }

  // ---------------------------------------------------------------------------
  // Send path
  // ---------------------------------------------------------------------------

  Future<void> _upload(List<_Head> heads, Set<int> packs, int lastSent) async {
    final waiting = _store.blocks.waiting(_deviceId);
    if (waiting.isEmpty) return;

    _start(SyncStep.upload, waiting.length);
    final folders = {for (final block in waiting) block.index ~/ SyncService.blocksPerFolder}.difference(packs);
    final onServer = {for (final folder in folders) ...await _indexesOn(_deviceId, folder)};
    await _checkSame([
      for (final block in waiting)
        if (block.index > lastSent && onServer.contains(block.index)) block,
    ]);
    for (var start = 0; start < waiting.length; start += SyncService.parallelRequests) {
      final batch = waiting.sublist(start, min(start + SyncService.parallelRequests, waiting.length));
      final missing = [
        for (final block in batch)
          if (!packs.contains(block.index ~/ SyncService.blocksPerFolder) && !onServer.contains(block.index)) block,
      ];
      for (final block in missing) {
        await _createFolders(SyncService.blockPath(block.deviceId, block.index));
      }
      await Future.wait(missing.map(_uploadBlock));
      batch.forEach(_store.blocks.markUploaded);
      _advance(batch.length);
    }
    final last = _store.blocks.last(_deviceId) ?? waiting.last;
    await _writeHead(last, heads);
    for (final old in heads) {
      if (old.deviceId == _deviceId && old.index < last.index) {
        await _client.delete('${SyncService.headsFolder}/${old.name}');
      }
    }
    _log.info('Sync uploaded ${waiting.length} blocks, last ${last.index}');
  }

  Future<void> _checkSame(List<Block> blocks) async {
    for (var start = 0; start < blocks.length; start += SyncService.parallelRequests) {
      _stopIfCancelled();
      final batch = blocks.sublist(start, min(start + SyncService.parallelRequests, blocks.length));
      await Future.wait([
        for (final block in batch) _expectSameBlock(SyncService.blockPath(block.deviceId, block.index), block),
      ]);
    }
  }

  Future<void> _expectSameBlock(String path, Block block) async =>
      _expectSame(await _client.get(path), path, block.content);

  Future<void> _uploadBlock(Block block) async {
    final path = SyncService.blockPath(block.deviceId, block.index);
    await _createFolders(path);
    if (!await _client.put(path, await _encode(block.content), onlyNew: true)) {
      await _expectSameBlock(path, block);
    }
  }

  Future<bool> _writeHead(Block last, List<_Head> heads) async {
    final head = _Head(deviceId: last.deviceId, index: last.index, hash: last.hash);
    if (heads.any((old) => old.name == head.name)) return false;
    if (_folders.add(SyncService.headsFolder)) await _client.createFolder(SyncService.headsFolder);
    await _client.put('${SyncService.headsFolder}/${head.name}', const []);
    return true;
  }

  // ---------------------------------------------------------------------------
  // Own blocks check
  // ---------------------------------------------------------------------------

  Future<void> _checkOwnFolder(Set<int> packs) async {
    final uploaded = _store.blocks.lastUploadedIndex(_deviceId);
    if (uploaded < Block.firstIndex) return;
    final folder = uploaded ~/ SyncService.blocksPerFolder;
    if (packs.contains(folder)) return;
    final onServer = await _indexesOn(_deviceId, folder);
    for (final block in _store.blocks.range(_deviceId, _firstIndexOf(folder), uploaded)) {
      if (onServer.contains(block.index)) continue;
      _log.warn('Own block ${block.index} is missing on the server, uploading again');
      _store.blocks.markWaiting(block);
    }
  }

  // ---------------------------------------------------------------------------
  // Packs
  // ---------------------------------------------------------------------------

  Future<void> _packOwnFolders() async {
    final uploaded = _store.blocks.lastUploadedIndex(_deviceId);
    final names = await _client.list(SyncService.devicePath(_deviceId));
    final packs = _packsIn(names);
    final full = [
      for (final name in names)
        if (int.tryParse(name) case final folder? when _lastIndexOf(folder) <= uploaded) folder,
    ]..sort();
    for (final folder in full) {
      if (!packs.contains(folder)) await _uploadPack(_deviceId, folder);
      final path = SyncService.folderPath(_deviceId, folder);
      await _client.deleteFolder(path);
      _folders.remove(path);
      _log.info('Sync packed own blocks folder $folder');
    }
  }

  Future<void> _uploadPack(String deviceId, int folder) async {
    final path = SyncService.packPath(deviceId, folder);
    final content = _packOf(deviceId, folder).content;
    await _createFolders(path);
    if (!await _client.put(path, await _encode(content), onlyNew: true)) {
      await _expectSame(await _client.get(path), path, content);
    }
  }

  BlockPack _packOf(String deviceId, int folder) => BlockPack(
    deviceId: deviceId,
    folder: folder,
    contents: [
      for (final block in _store.blocks.range(deviceId, _firstIndexOf(folder), _lastIndexOf(folder))) block.content,
    ],
  );

  Future<Set<int>> _packsOn(String deviceId) async => _packsIn(await _client.list(SyncService.devicePath(deviceId)));

  static Set<int> _packsIn(List<String> names) => {
    for (final name in names)
      if (name.endsWith(SyncService.packExtension))
        ?int.tryParse(name.substring(0, name.length - SyncService.packExtension.length)),
  };

  // ---------------------------------------------------------------------------
  // Repair storage
  // ---------------------------------------------------------------------------

  Future<StorageReport> repair() async {
    final heads = await _readHeads();
    var checked = 0;
    var uploaded = 0;
    var written = 0;
    final lasts = [for (final deviceId in _store.blocks.deviceIds()) ?_store.blocks.last(deviceId)];
    _start(SyncStep.repair, lasts.fold(0, (sum, last) => sum + last.index));
    for (final last in lasts) {
      final deviceId = last.deviceId;
      final packs = await _packsOn(deviceId);
      for (var folder = 0; folder <= last.index ~/ SyncService.blocksPerFolder; folder++) {
        final blocks = _store.blocks.range(deviceId, _firstIndexOf(folder), _lastIndexOf(folder));
        if (packs.contains(folder)) {
          checked += blocks.length;
          _advance(blocks.length);
          continue;
        }
        final onServer = await _indexesOn(deviceId, folder);
        for (final block in blocks) {
          checked++;
          if (onServer.contains(block.index)) continue;
          await _uploadBlock(block);
          if (deviceId == _deviceId) _store.blocks.markUploaded(block);
          uploaded++;
        }
        _advance(blocks.length);
      }
      if ((heads.newest[deviceId]?.index ?? 0) < last.index && await _writeHead(last, heads.all)) written++;
    }
    _log.info('Repair storage: $checked blocks checked, $uploaded uploaded, $written heads written');
    return StorageReport(checkedBlocks: checked, uploadedBlocks: uploaded, writtenHeads: written, notRepairedBlocks: 0);
  }

  // ---------------------------------------------------------------------------
  // Full check
  // ---------------------------------------------------------------------------

  Future<StorageReport> fullCheck() async {
    final heads = await _readHeads();
    _start(SyncStep.check, heads.newest.values.fold(0, (sum, head) => sum + head.index));
    var checked = 0;
    var uploaded = 0;
    var notRepaired = 0;
    for (final head in heads.newest.values) {
      final packs = await _packsOn(head.deviceId);
      final contents = <String?>[];
      try {
        await for (final group in _download(head.deviceId, Block.firstIndex, head.index, packs)) {
          contents.addAll(group);
          _advance(group.length);
        }
      } on _NewerPackException catch (error) {
        _warn(SyncStrings.updateNeeded, 'Full check skipped device ${head.deviceId}: ${error.detail}');
        continue;
      }
      final repack = <int>{};
      String? parent;
      var parentKnown = true;
      for (var offset = 0; offset < contents.length; offset++) {
        final index = Block.firstIndex + offset;
        final content = contents[offset];
        final block = content == null ? null : Block.tryParse(content);
        checked++;
        if (block != null &&
            block.deviceId == head.deviceId &&
            block.index == index &&
            (!parentKnown || block.parent == parent)) {
          parent = block.hash;
          parentKnown = true;
          continue;
        }
        final local = _store.blocks.at(head.deviceId, index);
        if (local == null) {
          _log.warn('Full check: block $index of ${head.deviceId} is damaged and this device does not have it');
          notRepaired++;
          parentKnown = false;
          continue;
        }
        final folder = index ~/ SyncService.blocksPerFolder;
        if (packs.contains(folder)) {
          if ((_store.blocks.last(head.deviceId)?.index ?? 0) < _lastIndexOf(folder)) {
            _log.warn('Full check: pack $folder of ${head.deviceId} is damaged and this device does not have it');
            notRepaired++;
            parentKnown = false;
            continue;
          }
          repack.add(folder);
        } else {
          final path = SyncService.blockPath(head.deviceId, index);
          await _createFolders(path);
          await _client.put(path, await _encode(local.content));
          _log.info('Full check: block $index of ${head.deviceId} uploaded again');
        }
        uploaded++;
        parent = local.hash;
        parentKnown = true;
      }
      for (final folder in repack) {
        final path = SyncService.packPath(head.deviceId, folder);
        await _client.put(path, await _encode(_packOf(head.deviceId, folder).content));
        _log.info('Full check: pack $folder of ${head.deviceId} uploaded again');
      }
    }
    _log.info('Full check: $checked blocks checked, $uploaded uploaded again, $notRepaired not repaired');
    return StorageReport(
      checkedBlocks: checked,
      uploadedBlocks: uploaded,
      writtenHeads: 0,
      notRepairedBlocks: notRepaired,
    );
  }

  // ---------------------------------------------------------------------------
  // Progress
  // ---------------------------------------------------------------------------

  Future<_Heads> _readHeads() {
    _start(SyncStep.heads);
    return SyncService._readHeads(_client);
  }

  int _missingBlocks(_Heads heads) => heads.newest.values.fold(
    0,
    (sum, head) => sum + max(0, head.index - (_store.blocks.last(head.deviceId)?.index ?? 0)),
  );

  void _start(SyncStep step, [int total = 0]) {
    _step = step;
    _stopIfCancelled();
    _done = 0;
    _total = total;
    _report();
  }

  void _advance([int count = 1]) {
    _done += count;
    _report();
    _stopIfCancelled();
  }

  void _stopIfCancelled() {
    if (_cancel?.requested ?? false) throw _CancelledException(_step);
  }

  void _report() => _onProgress?.call(SyncProgress(step: _step, done: _done, total: _total));

  // ---------------------------------------------------------------------------
  // Server folders
  // ---------------------------------------------------------------------------

  Future<Set<int>> _indexesOn(String deviceId, int folder) async => {
    for (final name in await _client.list('${SyncService.blocksFolder}/$deviceId/$folder'))
      if (name.endsWith(SyncService.blockExtension))
        ?int.tryParse(name.substring(0, name.length - SyncService.blockExtension.length)),
  };

  Future<void> _createFolders(String path) async {
    for (final folder in _foldersOf(path)) {
      if (_folders.add(folder)) await _client.createFolder(folder);
    }
  }

  static int _firstIndexOf(int folder) => max(Block.firstIndex, folder * SyncService.blocksPerFolder);

  static int _lastIndexOf(int folder) => (folder + 1) * SyncService.blocksPerFolder - 1;

  static int _countOf(int folder) => _lastIndexOf(folder) - _firstIndexOf(folder) + 1;

  Future<void> _expectSame(List<int>? stored, String path, String content) async {
    if (stored == null || await _decode(stored) != content) {
      throw _ForkedException('$path already holds other content');
    }
  }

  Future<List<int>> _encode(String content) => _cipher.encrypt(gzip.encode(utf8.encode(content)));

  Future<String?> _decode(List<int> bytes) async {
    final plain = await _cipher.decrypt(bytes);
    if (plain == null) return null;
    try {
      return utf8.decode(gzip.decode(plain));
    } on FormatException {
      return null;
    }
  }

  static List<String> _foldersOf(String path) {
    final segments = path.split('/')..removeLast();
    return [for (var length = 1; length <= segments.length; length++) segments.take(length).join('/')];
  }
}

// ---------------------------------------------------------------------------
// Heads
// ---------------------------------------------------------------------------

class _Head {
  static final RegExp _pattern = RegExp(r'^([0-9a-f]{32})\.([1-9][0-9]{0,15})\.([0-9a-f]{64})$');

  final String deviceId;
  final int index;
  final String hash;

  const _Head({required this.deviceId, required this.index, required this.hash});

  static _Head? tryParse(String name) {
    final match = _pattern.firstMatch(name);
    if (match == null) return null;
    return _Head(deviceId: match[1]!, index: int.parse(match[2]!), hash: match[3]!);
  }

  String get name => '$deviceId.$index.$hash';
}

class _Heads {
  final List<_Head> all;
  final Map<String, _Head> newest;
  final List<String> unknown;

  const _Heads({required this.all, required this.newest, required this.unknown});
}

// ---------------------------------------------------------------------------
// Errors
// ---------------------------------------------------------------------------

class _ForkedException implements Exception {
  final String detail;

  const _ForkedException(this.detail);
}

class _CancelledException implements Exception {
  final SyncStep step;

  const _CancelledException(this.step);
}

class _NewerPackException implements Exception {
  final String detail;

  const _NewerPackException(this.detail);
}
