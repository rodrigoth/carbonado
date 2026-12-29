import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:carbonado_domain/dto/webdav_account.dart';
import 'package:carbonado_domain/dto/webdav_preset.dart';
import 'package:carbonado_gui/view/sync/sync_controller.dart';
import 'package:carbonado_gui/view/sync/webdav_account_form.dart';
import 'package:carbonado_gui/view/sync/widgets/sync_progress_dialog.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/certificate_dialog.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';
import 'package:carbonado_ui/widgets/settings_section_widget.dart';

// ---------------------------------------------------------------------------
// Place that keeps the synced data
// ---------------------------------------------------------------------------

class SyncAccountSection extends StatelessWidget {
  static const double controlWidth = 400;
  static const int buttonWidth = 160;

  final SyncController controller;

  const SyncAccountSection(this.controller, {super.key});

  WebDavAccountForm get _form => controller.form;

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final account = controller.account;

    return ListenableBuilder(
      listenable: _form,
      builder: (_, _) => SettingsSectionWidget(
        title: loc.sync_account,
        children: controller.showForm || account == null
            ? _formRows(context, loc)
            : _summaryRows(context, loc, account),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Form
  // ---------------------------------------------------------------------------

  List<Widget> _formRows(BuildContext context, AppLocalizations loc) => [
    SettingRow(
      title: loc.sync_preset,
      subtitle: loc.sync_accountHint,
      trailing: SizedBox(
        width: controlWidth,
        child: DropdownWidget<WebDavPreset>(
          value: _form.preset,
          items: WebDavPreset.values,
          labelOf: (preset) => webDavPresetLabel(loc, preset),
          onChanged: controller.busy ? null : _form.choosePreset,
          borderRadius: ViewSettings.fieldRadius,
        ),
      ),
    ),
    ...switch (_form.preset) {
      WebDavPreset.koofr => _koofrRows(loc),
      WebDavPreset.synology => [
        _fieldRow(
          loc.sync_nasAddress,
          _form.hostController,
          subtitle: loc.sync_synologyHint,
          hint: loc.sync_nasAddressHint,
        ),
        _fieldRow(loc.sync_sharedFolder, _form.folderController, subtitle: loc.sync_sharedFolderHint),
        _fieldRow(loc.sync_user, _form.userController, subtitle: loc.sync_userHint),
        _fieldRow(loc.sync_password, _form.passwordController, subtitle: loc.sync_passwordHint, obscure: true),
      ],
      WebDavPreset.other => [
        _fieldRow(loc.sync_address, _form.addressController, subtitle: loc.sync_otherHint),
        _fieldRow(loc.sync_user, _form.userController, subtitle: loc.sync_userHint),
        _fieldRow(loc.sync_password, _form.passwordController, subtitle: loc.sync_passwordHint, obscure: true),
      ],
    },
    SettingRow(
      title: loc.sync_connect,
      subtitle: _form.preset == WebDavPreset.koofr ? loc.sync_koofrConnectHint : loc.sync_connectHint,
      trailing: Wrap(
        alignment: WrapAlignment.end,
        spacing: ViewSettings.toolbarSpacing,
        runSpacing: ViewSettings.toolbarSpacing,
        children: [
          if (controller.editing)
            ButtonWidget(
              label: loc.common_cancel,
              buttonWidth: buttonWidth,
              onPressed: controller.busy ? null : controller.cancelEditing,
            ),
          ButtonWidget(
            icon: Icons.sync,
            label: loc.sync_saveAccount,
            buttonWidth: buttonWidth,
            onPressed: controller.busy ? null : () => _onConnectPressed(context),
          ),
        ],
      ),
    ),
  ];

  List<Widget> _koofrRows(AppLocalizations loc) => [
    SettingRow(
      title: loc.sync_koofrAccountTitle,
      subtitle: loc.sync_koofrAccountText,
      trailing: ButtonWidget(
        icon: Icons.open_in_new,
        label: loc.sync_koofrAccountButton,
        buttonWidth: buttonWidth,
        onPressed: () => launchUrl(WebDavAccountForm.koofrSignUpUrl),
      ),
    ),
    SettingRow(
      title: loc.sync_koofrPasswordTitle,
      subtitle: loc.sync_koofrPasswordText,
      trailing: ButtonWidget(
        icon: Icons.open_in_new,
        label: loc.sync_koofrPasswordButton,
        buttonWidth: buttonWidth,
        onPressed: () => launchUrl(WebDavAccountForm.koofrPasswordUrl),
      ),
    ),
    _fieldRow(loc.sync_koofrEmail, _form.userController, subtitle: loc.sync_koofrEmailHint),
    _fieldRow(loc.sync_koofrPassword, _form.passwordController, subtitle: loc.sync_koofrPasswordHint, obscure: true),
  ];

  Widget _fieldRow(
    String title,
    TextEditingController fieldController, {
    required String subtitle,
    String? hint,
    bool obscure = false,
  }) => SettingRow(
    title: title,
    subtitle: subtitle,
    trailing: SizedBox(
      width: controlWidth,
      child: FormTextField(controller: fieldController, hint: hint, enabled: !controller.busy, obscure: obscure),
    ),
  );

  Future<void> _onConnectPressed(BuildContext context) async {
    final result = await withTrustedCertificate(
      context,
      controller.accounts,
      controller.form.url,
      controller.saveAccount,
    );
    if (result == null || !context.mounted) return;
    if (!result.ok) return showOpResult(context, result);

    await syncNow(context, controller.run);
  }

  // ---------------------------------------------------------------------------
  // Summary
  // ---------------------------------------------------------------------------

  List<Widget> _summaryRows(BuildContext context, AppLocalizations loc, WebDavAccount account) {
    final certificate = account.certificateSha256;

    return [
      _valueRow(loc.sync_address, loc.sync_addressHint, account.url.toString()),
      _valueRow(loc.sync_user, loc.sync_userHint, account.user),
      if (certificate != null) _valueRow(loc.sync_certificate, loc.sync_certificateHint, certificate),
      SettingRow(
        title: loc.sync_manageAccount,
        subtitle: loc.sync_manageAccountHint,
        trailing: Wrap(
          alignment: WrapAlignment.end,
          spacing: ViewSettings.toolbarSpacing,
          runSpacing: ViewSettings.toolbarSpacing,
          children: [
            ButtonWidget(
              icon: Icons.edit_outlined,
              label: loc.sync_changeAccount,
              buttonWidth: buttonWidth,
              onPressed: controller.busy ? null : () => controller.startEditing(account),
            ),
            ButtonWidget(
              icon: Icons.delete_outline,
              label: loc.sync_removeAccount,
              buttonWidth: buttonWidth,
              onPressed: controller.busy ? null : () => _onRemovePressed(context),
            ),
          ],
        ),
      ),
    ];
  }

  Widget _valueRow(String title, String subtitle, String value) => SettingRow(
    title: title,
    subtitle: subtitle,
    trailing: SelectableText(
      value,
      textAlign: TextAlign.end,
      style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
    ),
  );

  Future<void> _onRemovePressed(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.sync_removeAccountTitle,
      message: loc.sync_removeAccountMessage,
      confirmLabel: loc.sync_removeAccount,
    );
    if (!confirmed) return;

    final result = await controller.removeAccount();
    if (!context.mounted) return;
    showOpResult(context, result, successMessage: loc.sync_accountRemoved);
  }
}
