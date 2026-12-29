import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:file_selector/file_selector.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Save a backup in the given file, or where the user chooses
// ---------------------------------------------------------------------------

Future<bool> saveBackup(BuildContext context, BackupService backups, {String? path}) async {
  final loc = AppLocalizations.of(context)!;
  final target = path ?? (await getSaveLocation(suggestedName: backups.suggestedName))?.path;
  if (target == null || !context.mounted) return false;

  final result = backups.save(target);
  showOpResult(context, result, successMessage: loc.settings_backupSaved);
  return result.ok;
}
