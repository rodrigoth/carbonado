import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/rebuild_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/dto/rebuild_difference.dart';
import 'package:carbonado_domain/dto/storage_report.dart';
import 'package:carbonado_domain/dto/sync_report.dart';
import 'package:carbonado_domain/dto/webdav_account.dart';
import 'package:carbonado_domain/dto/webdav_preset.dart';
import 'package:carbonado_gui/shell/sync_status_controller.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class SyncController extends ChangeNotifier {
  SyncController({required this.pageId, required this.pageNavController});

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final String pageId;
  final PageNavController pageNavController;
  final SyncStatusController _status = GetIt.instance<SyncStatusController>();
  final WebDavAccountService accounts = GetIt.instance<WebDavAccountService>();
  final LoginService _login = GetIt.instance<LoginService>();
  final RebuildService _rebuild = GetIt.instance<RebuildService>();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController userController = TextEditingController();
  final TextEditingController appPasswordController = TextEditingController();
  final TextEditingController sharedPasswordController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  WebDavAccount? _account;
  WebDavPreset? _preset;
  bool _editing = false;
  bool _busy = false;
  bool _otherKey = false;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  String get deviceId => _status.deviceId;

  int get pendingChanges => _status.pendingChanges;

  int get devicesWithChanges => _status.devicesWithChanges;

  WebDavAccount? get account => _account;

  WebDavPreset? get preset => _preset;

  bool get showForm => _account == null || _editing;

  bool get editing => _editing;

  bool get busy => _busy || _status.running;

  bool get otherKey => _otherKey;

  bool get canRun => !busy && _account != null;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void init() {
    _status.addListener(_onStatusChanged);
    pageNavController.pageId.addListener(_onPageShow);
    reload();
  }

  @override
  void dispose() {
    _disposed = true;
    _status.removeListener(_onStatusChanged);
    pageNavController.pageId.removeListener(_onPageShow);
    addressController.dispose();
    userController.dispose();
    appPasswordController.dispose();
    sharedPasswordController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> reload() async {
    final account = await accounts.load();
    if (_disposed) return;
    _account = account;
    notifyListeners();
    await _status.refresh();
  }

  void _onStatusChanged() {
    if (!_disposed) notifyListeners();
  }

  void _onPageShow() {
    if (pageNavController.pageId.value != pageId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  // ---------------------------------------------------------------------------
  // Account
  // ---------------------------------------------------------------------------

  void choosePreset(WebDavPreset preset) {
    _preset = preset;
    addressController.text = preset.address;
    notifyListeners();
  }

  void startEditing() {
    final account = _account;
    addressController.text = account?.url.toString() ?? '';
    userController.text = account?.user ?? '';
    appPasswordController.clear();
    _editing = true;
    notifyListeners();
  }

  void cancelEditing() {
    _editing = false;
    appPasswordController.clear();
    notifyListeners();
  }

  Future<OpResult<void>> saveAccount(String? certificateSha256) => _whileBusy(() async {
    final result = await accounts.save(
      url: addressController.text,
      user: userController.text,
      password: appPasswordController.text,
      certificateSha256: certificateSha256,
    );
    if (result.ok) {
      _editing = false;
      _otherKey = false;
      appPasswordController.clear();
      _status.accountChanged();
      await reload();
    }
    return result;
  });

  Future<OpResult<void>> removeAccount() => _whileBusy(() async {
    final result = await accounts.remove();
    _otherKey = false;
    await reload();
    return result;
  });

  // ---------------------------------------------------------------------------
  // Sync
  // ---------------------------------------------------------------------------

  Future<OpResult<SyncReport>> run() async {
    final result = await _status.run();
    _otherKey = result.code == OpErrorCode.otherKey;
    if (!_disposed) notifyListeners();
    return result;
  }

  Future<OpResult<StorageReport>> repairStorage() => _status.repairStorage();

  Future<OpResult<StorageReport>> fullCheck() => _status.fullCheck();

  OpResult<List<RebuildDifference>> rebuildPreview() => _rebuild.preview();

  Future<OpResult<int>> rebuild() async {
    final result = _rebuild.rebuild();
    await reload();
    return result;
  }

  Future<OpResult<void>> joinOtherKey() => _whileBusy(() async {
    final account = _account;
    if (account == null) return const OpResult.ok();
    final result = await _login.join(
      url: account.url.toString(),
      user: account.user,
      appPassword: account.password,
      secret: sharedPasswordController.text,
      certificateSha256: account.certificateSha256,
    );
    if (result.ok) {
      _otherKey = false;
      sharedPasswordController.clear();
      await _status.refresh();
    }
    return result;
  });

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  Future<OpResult<void>> _whileBusy(Future<OpResult<void>> Function() action) async {
    _busy = true;
    notifyListeners();
    final result = await action();
    _busy = false;
    if (!_disposed) notifyListeners();
    return result;
  }
}
