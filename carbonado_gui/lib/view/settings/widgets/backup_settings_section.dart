import 'dart:async';

import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_gui/shell/save_backup.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';

// ---------------------------------------------------------------------------
// Backup settings
// ---------------------------------------------------------------------------

class BackupSettingsSection extends StatelessWidget {
  const BackupSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cs = Theme.of(context).colorScheme;
    final backups = GetIt.instance<BackupService>();

    return SectionCard(
      icon: Icons.backup_outlined,
      color: cs.surfaceContainerLowest,
      title: loc.settings_backup,
      trailing: '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ViewSettings.titleGap,
        children: [
          Wrap(
            spacing: ViewSettings.toolbarSpacing,
            runSpacing: ViewSettings.toolbarSpacing,
            children: [
              ButtonWidget(
                icon: Icons.save_alt,
                label: loc.settings_backupSave,
                onPressed: () => unawaited(saveBackup(context, backups)),
              ),
              ButtonWidget(
                icon: Icons.verified_outlined,
                label: loc.settings_backupVerify,
                onPressed: () => showOpResult(context, backups.verify(), successMessage: loc.settings_backupVerified),
              ),
            ],
          ),
          Text(
            loc.settings_backupHint,
            style: TextStyle(fontSize: ViewSettings.labelFontSize, color: cs.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
