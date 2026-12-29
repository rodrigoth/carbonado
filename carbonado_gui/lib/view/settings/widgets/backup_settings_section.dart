import 'dart:async';

import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_gui/shell/save_backup.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';
import 'package:carbonado_ui/widgets/settings_section_widget.dart';

// ---------------------------------------------------------------------------
// Backup settings
// ---------------------------------------------------------------------------

class BackupSettingsSection extends StatelessWidget {
  static const int buttonWidth = 140;

  const BackupSettingsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final backups = GetIt.instance<BackupService>();

    return Column(
      children: [
        SettingRow(
          title: loc.settings_backup,
          subtitle: loc.settings_backupHint,
          trailing: ButtonWidget(
            icon: Icons.save_alt,
            label: loc.common_save,
            buttonWidth: buttonWidth,
            onPressed: () => unawaited(saveBackup(context, backups)),
          ),
        ),
        const Divider(height: 1),
        SettingRow(
          title: loc.settings_backupCheck,
          subtitle: loc.settings_backupCheckHint,
          trailing: ButtonWidget(
            icon: Icons.verified_outlined,
            label: loc.settings_backupVerify,
            buttonWidth: buttonWidth,
            onPressed: () => showOpResult(context, backups.verify(), successMessage: loc.settings_backupVerified),
          ),
        ),
      ],
    );
  }
}
