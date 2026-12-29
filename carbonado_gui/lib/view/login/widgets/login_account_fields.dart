import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:carbonado_domain/dto/webdav_preset.dart';
import 'package:carbonado_gui/view/sync/webdav_account_form.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';

// ---------------------------------------------------------------------------
// Fields of the place that keeps the data
// ---------------------------------------------------------------------------

class LoginAccountFields extends StatelessWidget {
  final WebDavAccountForm form;
  final bool enabled;

  const LoginAccountFields({super.key, required this.form, required this.enabled});

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return ListenableBuilder(
      listenable: form,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: ViewSettings.fieldGap,
        children: [
          FormDropdownField<WebDavPreset>(
            label: loc.sync_preset,
            value: form.preset,
            items: WebDavPreset.values,
            labelOf: (preset) => webDavPresetLabel(loc, preset),
            onChanged: form.choosePreset,
          ),
          ...switch (form.preset) {
            WebDavPreset.koofr => _koofrFields(loc),
            WebDavPreset.synology => _synologyFields(loc),
            WebDavPreset.other => _otherFields(loc),
          },
        ],
      ),
    );
  }

  List<Widget> _koofrFields(AppLocalizations loc) => [
    Text(loc.sync_koofrPasswordText, style: const TextStyle(fontSize: ViewSettings.tableFontSize)),
    ButtonWidget(
      icon: Icons.open_in_new,
      label: loc.sync_koofrPasswordButton,
      onPressed: () => launchUrl(WebDavAccountForm.koofrPasswordUrl),
    ),
    _textField(loc.sync_koofrEmail, form.userController),
    _passwordField(loc.sync_koofrPassword),
  ];

  List<Widget> _synologyFields(AppLocalizations loc) => [
    Text(loc.sync_synologyHint, style: const TextStyle(fontSize: ViewSettings.tableFontSize)),
    _FieldPair(
      _textField(loc.sync_nasAddress, form.hostController, hint: loc.sync_nasAddressHint),
      _textField(loc.sync_sharedFolder, form.folderController),
    ),
    _FieldPair(_textField(loc.sync_user, form.userController), _passwordField(loc.sync_password)),
  ];

  List<Widget> _otherFields(AppLocalizations loc) => [
    Text(loc.sync_otherHint, style: const TextStyle(fontSize: ViewSettings.tableFontSize)),
    _textField(loc.sync_address, form.addressController),
    _FieldPair(_textField(loc.sync_user, form.userController), _passwordField(loc.sync_password)),
  ];

  Widget _textField(String label, TextEditingController controller, {String? hint}) =>
      FormTextField(label: label, controller: controller, hint: hint, enabled: enabled);

  Widget _passwordField(String label) =>
      FormTextField(label: label, controller: form.passwordController, enabled: enabled, obscure: true);
}

// ---------------------------------------------------------------------------
// Two fields side by side
// ---------------------------------------------------------------------------

class _FieldPair extends StatelessWidget {
  final Widget first;
  final Widget second;

  const _FieldPair(this.first, this.second);

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: ViewSettings.titleGap,
      children: [
        Expanded(child: first),
        Expanded(child: second),
      ],
    );
  }
}
