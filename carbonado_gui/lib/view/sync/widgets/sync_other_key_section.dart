import 'package:material_ui/material_ui.dart';
import 'package:carbonado_gui/view/sync/sync_controller.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_account_section.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';
import 'package:carbonado_ui/widgets/settings_section_widget.dart';

// ---------------------------------------------------------------------------
// Data of another password
// ---------------------------------------------------------------------------

class SyncOtherKeySection extends StatelessWidget {
  final SyncController controller;

  const SyncOtherKeySection(this.controller, {super.key});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return SettingsSectionWidget(
      title: loc.sync_otherKey,
      children: [
        SettingRow(
          title: loc.sync_otherKeyPassword,
          subtitle: loc.sync_otherKeyWarning,
          trailing: SizedBox(
            width: SyncAccountSection.controlWidth,
            child: Row(
              spacing: ViewSettings.toolbarSpacing,
              children: [
                Expanded(
                  child: FormTextField(
                    controller: controller.sharedPasswordController,
                    enabled: !controller.busy,
                    obscure: true,
                  ),
                ),
                ButtonWidget(
                  icon: Icons.key_outlined,
                  label: loc.login_join_button,
                  buttonWidth: SyncAccountSection.buttonWidth,
                  onPressed: controller.busy ? null : () => _onJoinPressed(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onJoinPressed(BuildContext context) async {
    final result = await controller.joinOtherKey();
    if (!context.mounted) return;

    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.sync_otherKeyDone);
  }
}
