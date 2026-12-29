import 'dart:async';

import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_gui/navigation/shell_page_factory.dart';
import 'package:carbonado_gui/shell/save_backup.dart';
import 'package:carbonado_ui/controller/page_nav_controller.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';
import 'package:carbonado_ui/widgets/settings_section_widget.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Where a new user keeps the data
// ---------------------------------------------------------------------------

class FirstLaunchDialog extends StatelessWidget {
  static const double _width = 640;
  static const int _buttonWidth = 160;

  final PageNavController navController;

  const FirstLaunchDialog({super.key, required this.navController});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return AlertDialog(
      title: Text(loc.firstLaunch_title),
      content: SizedBox(
        width: _width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ViewSettings.fieldGap,
          children: [
            Text(loc.firstLaunch_hint),
            SettingsSectionWidget(
              title: loc.firstLaunch_choices,
              children: [
                SettingRow(
                  title: loc.firstLaunch_oneDevice,
                  subtitle: loc.firstLaunch_oneDeviceHint,
                  trailing: ButtonWidget(
                    icon: Icons.save_alt,
                    label: loc.firstLaunch_backup,
                    buttonWidth: _buttonWidth,
                    onPressed: () => unawaited(_onBackupPressed(context)),
                  ),
                ),
                SettingRow(
                  title: loc.firstLaunch_severalDevices,
                  subtitle: loc.firstLaunch_severalDevicesHint,
                  trailing: ButtonWidget(
                    icon: Icons.sync,
                    label: loc.firstLaunch_sync,
                    buttonWidth: _buttonWidth,
                    onPressed: () => _onSyncPressed(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(loc.firstLaunch_later))],
    );
  }

  Future<void> _onBackupPressed(BuildContext context) async {
    final saved = await saveBackup(context, GetIt.instance<BackupService>());
    if (saved && context.mounted) Navigator.pop(context);
  }

  void _onSyncPressed(BuildContext context) {
    Navigator.pop(context);
    navController.goTo(ShellPageFactory.syncPageId);
  }
}
