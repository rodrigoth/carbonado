import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/history_line.dart';
import 'package:carbonado_gui/shell/sync_status_controller.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';

class HistoryController extends ChangeNotifier {
  HistoryController({required this.pageId, required this.pageNavController});

  static const String allFilter = '';

  // ---------------------------------------------------------------------------
  // Dependencies
  // ---------------------------------------------------------------------------

  final String pageId;
  final PageNavController pageNavController;
  final HistoryService _historyService = GetIt.instance<HistoryService>();
  final SyncStatusController _syncStatus = GetIt.instance<SyncStatusController>();

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  List<HistoryLine> _lines = const [];
  String _source = allFilter;
  String _table = allFilter;
  bool _disposed = false;

  // ---------------------------------------------------------------------------
  // Basic getters
  // ---------------------------------------------------------------------------

  List<HistoryLine> get lines => _lines;

  String get source => _source;

  String get table => _table;

  List<String> get sourceFilters => [allFilter, ...HistoryService.sources];

  List<String> get tableFilters => [allFilter, ...HistoryService.tables];

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  void init() {
    reload();
    pageNavController.pageId.addListener(_onPageShow);
    _syncStatus.addListener(_onSyncStatusChanged);
  }

  @override
  void dispose() {
    _disposed = true;
    pageNavController.pageId.removeListener(_onPageShow);
    _syncStatus.removeListener(_onSyncStatusChanged);
    super.dispose();
  }

  void reload() {
    if (_disposed) return;

    final result = _historyService.list(
      source: _source == allFilter ? null : _source,
      table: _table == allFilter ? null : _table,
    );
    _lines = result.data ?? const [];
    notifyListeners();
  }

  void _onPageShow() {
    if (pageNavController.pageId.value != pageId) return;

    WidgetsBinding.instance.addPostFrameCallback((_) => reload());
  }

  void _onSyncStatusChanged() {
    if (!_syncStatus.running) reload();
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void selectSource(String source) {
    _source = source;
    reload();
  }

  void selectTable(String table) {
    _table = table;
    reload();
  }

  OpResult<List<HistoryLine>> itemLines(String rowId) => _historyService.item(rowId);

  int discardCount(HistoryLine line) => _historyService.unsent().data?.countFrom(line.blockIndex) ?? 0;

  int shownDiscardCount(HistoryLine line) =>
      _lines.where((other) => other.canDiscard && other.blockIndex >= line.blockIndex).length;

  Future<OpResult<int>> discard(HistoryLine line) async {
    final result = _historyService.discard(from: line.blockIndex);
    reload();
    await _syncStatus.refresh();
    return result;
  }
}
