import 'dart:async';

import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/dto/backup/backup_status.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_gui/shell/save_backup.dart';
import 'package:carbonado_gui/shell/status_chip.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/theme/status_colors.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Backup status chip
// ---------------------------------------------------------------------------

class BackupStatusChip extends StatefulWidget {
  static const refreshInterval = Duration(seconds: 30);

  final PageNavController navController;

  const BackupStatusChip({super.key, required this.navController});

  @override
  State<BackupStatusChip> createState() => _BackupStatusChipState();
}

class _BackupStatusChipState extends State<BackupStatusChip> {
  final BackupService _backups = GetIt.instance<BackupService>();
  late final Timer _timer;
  BackupStatus? _status;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _backups.addListener(_refresh);
    widget.navController.pageId.addListener(_refresh);
    _timer = Timer.periodic(BackupStatusChip.refreshInterval, (_) => _refresh());
    _refresh();
  }

  @override
  void dispose() {
    _timer.cancel();
    widget.navController.pageId.removeListener(_refresh);
    _backups.removeListener(_refresh);
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final status = _status;
    if (status == null) return const SizedBox.shrink();

    return StatusChip(
      color: status.isBackedUp ? StatusColors.positive : StatusColors.negative,
      label: status.isBackedUp ? loc.backup_statusSaved : loc.backup_statusUnsaved,
      tooltip: _tooltip(status, loc),
      onTap: () => unawaited(saveBackup(context, _backups, path: status.fileExists ? status.path : null)),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _refresh() => unawaited(_loadStatus());

  Future<void> _loadStatus() async {
    final status = await _backups.status();
    if (mounted) setState(() => _status = status);
  }

  String _tooltip(BackupStatus status, AppLocalizations loc) {
    final savedMs = status.savedMs;
    if (savedMs == null) return loc.backup_statusNone;
    if (!status.fileExists) return loc.backup_statusMissing(status.path);
    return loc.backup_statusDate(DayDate.format(HistoryService.dayOf(savedMs)));
  }
}
