import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/dto/storage_report.dart';
import 'package:carbonado_domain/dto/sync_progress.dart';
import 'package:carbonado_domain/dto/sync_report.dart';
import 'package:carbonado_domain/sync/sync_cancel.dart';
import 'package:carbonado_domain/sync/sync_service.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Sync status
// ---------------------------------------------------------------------------

enum SyncStatus { off, synced, unsynced, rejected, unreachable }

class SyncStatusController extends ChangeNotifier {
  SyncStatusController(this._sync, this._accounts, this._settings);

  final SyncService _sync;
  final WebDavAccountService _accounts;
  final SettingsService _settings;

  bool _hasAccount = false;
  OpErrorCode? _failure;
  int _pendingChanges = 0;
  int _devicesWithChanges = 0;
  bool _running = false;
  bool _refreshing = false;
  bool _firstSyncRequested = false;
  SyncProgress? _progress;
  SyncCancel? _cancel;

  String get deviceId => _sync.deviceId;

  int get pendingChanges => _pendingChanges;

  int get devicesWithChanges => _devicesWithChanges;

  bool get running => _running;

  bool get cancelling => _cancel?.requested ?? false;

  SyncProgress? get progress => _progress;

  SyncStatus get status {
    if (!_hasAccount) return SyncStatus.off;
    if (_failure == OpErrorCode.unauthorized) return SyncStatus.rejected;
    if (_failure != null) return SyncStatus.unreachable;
    if (_pendingChanges > 0 || _devicesWithChanges > 0) return SyncStatus.unsynced;
    return SyncStatus.synced;
  }

  Future<void> refresh() async {
    _settings
      ..refreshCurrency()
      ..refreshImportSuggestions();
    if (_refreshing) return;
    _refreshing = true;
    _hasAccount = await _accounts.load() != null;
    _pendingChanges = _sync.pendingChanges().data ?? _pendingChanges;
    if (!_hasAccount) {
      _devicesWithChanges = 0;
      _failure = null;
    } else if (_failure == null) {
      final devices = await _sync.devicesWithChanges();
      _devicesWithChanges = devices.data ?? _devicesWithChanges;
      _failure = devices.code;
    }
    _refreshing = false;
    notifyListeners();
  }

  void accountChanged() => _failure = null;

  void requestFirstSync() {
    _firstSyncRequested = true;
    notifyListeners();
  }

  bool takeFirstSyncRequest() {
    final requested = _firstSyncRequested;
    _firstSyncRequested = false;
    return requested;
  }

  Future<OpResult<SyncReport>> run() =>
      _whileRunning((onProgress, cancel) => _sync.run(onProgress: onProgress, cancel: cancel));

  Future<OpResult<StorageReport>> repairStorage() =>
      _whileRunning((onProgress, cancel) => _sync.repairStorage(onProgress: onProgress, cancel: cancel));

  Future<OpResult<StorageReport>> fullCheck() =>
      _whileRunning((onProgress, cancel) => _sync.fullCheck(onProgress: onProgress, cancel: cancel));

  void cancel() {
    _cancel?.request();
    notifyListeners();
  }

  Future<OpResult<T>> _whileRunning<T>(
    Future<OpResult<T>> Function(SyncProgressListener onProgress, SyncCancel cancel) action,
  ) async {
    final cancel = SyncCancel();
    _cancel = cancel;
    _running = true;
    notifyListeners();

    try {
      final result = await action(_onProgress, cancel);
      if (result.ok) _failure = null;
      if (result.code == OpErrorCode.unauthorized) _failure = result.code;
      await refresh();
      return result;
    } finally {
      _running = false;
      _progress = null;
      _cancel = null;
      notifyListeners();
    }
  }

  void _onProgress(SyncProgress progress) {
    _progress = progress;
    notifyListeners();
  }
}
