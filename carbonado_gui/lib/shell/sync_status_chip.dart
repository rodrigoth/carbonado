import 'dart:async';

import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/navigation/shell_page_factory.dart';
import 'package:carbonado_gui/shell/sync_status_controller.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_progress_dialog.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';
import 'package:carbonado_ui/theme/status_colors.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Sync status chip
// ---------------------------------------------------------------------------

class SyncStatusChip extends StatefulWidget {
  static const refreshInterval = Duration(seconds: 30);
  static const double _dotSize = 8;
  static const double _dotGap = 6;
  static const double _fontSize = 12;
  static const double _radius = 12;
  static const EdgeInsets _padding = EdgeInsets.symmetric(horizontal: 8, vertical: 2);

  final PageNavController navController;

  const SyncStatusChip({super.key, required this.navController});

  @override
  State<SyncStatusChip> createState() => _SyncStatusChipState();
}

class _SyncStatusChipState extends State<SyncStatusChip> {
  final SyncStatusController _controller = GetIt.instance<SyncStatusController>();
  late final Timer _timer;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    widget.navController.pageId.addListener(_refresh);
    _timer = Timer.periodic(SyncStatusChip.refreshInterval, (_) => _refresh());
    _refresh();
  }

  @override
  void dispose() {
    _timer.cancel();
    widget.navController.pageId.removeListener(_refresh);
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;

    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final status = _controller.status;
        final chip = InkWell(
          onTap: _controller.running ? null : () => _onTap(status),
          borderRadius: BorderRadius.circular(SyncStatusChip._radius),
          child: Padding(
            padding: SyncStatusChip._padding,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: SyncStatusChip._dotSize,
                  height: SyncStatusChip._dotSize,
                  decoration: BoxDecoration(color: _color(status, cs), shape: BoxShape.circle),
                ),
                const SizedBox(width: SyncStatusChip._dotGap),
                Text(
                  _controller.running ? loc.sync_running : _label(status, loc),
                  style: TextStyle(fontSize: SyncStatusChip._fontSize, color: cs.onSurface),
                ),
              ],
            ),
          ),
        );

        final tooltip = switch (status) {
          SyncStatus.unsynced => loc.sync_statusDetails(_controller.pendingChanges, _controller.devicesWithChanges),
          SyncStatus.rejected => loc.sync_statusRejectedDetails,
          SyncStatus.unreachable => loc.sync_statusUnreachableDetails,
          _ => null,
        };
        if (tooltip == null) return chip;

        return Tooltip(message: tooltip, child: chip);
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _refresh() => unawaited(_controller.refresh());

  Future<void> _onTap(SyncStatus status) async {
    if (status == SyncStatus.off || status == SyncStatus.rejected) {
      widget.navController.goTo(ShellPageFactory.syncPageId);
      return;
    }

    final loc = AppLocalizations.of(context)!;
    final result = await runWithSyncProgress(context, title: loc.sync_now, action: _controller.run);
    if (!mounted) return;

    final report = result.data;
    showOpResult(
      context,
      result,
      successMessage: report == null ? null : loc.sync_finished(report.receivedChanges, report.sentChanges),
    );
  }

  Color _color(SyncStatus status, ColorScheme cs) => switch (status) {
    SyncStatus.off => cs.outline,
    SyncStatus.synced => StatusColors.positive,
    SyncStatus.unsynced => StatusColors.negative,
    SyncStatus.rejected => cs.error,
    SyncStatus.unreachable => StatusColors.warning,
  };

  String _label(SyncStatus status, AppLocalizations loc) => switch (status) {
    SyncStatus.off => loc.sync_statusOff,
    SyncStatus.synced => loc.sync_statusSynced,
    SyncStatus.unsynced => loc.sync_statusUnsynced,
    SyncStatus.rejected => loc.sync_statusRejected,
    SyncStatus.unreachable => loc.sync_statusUnreachable,
  };
}
