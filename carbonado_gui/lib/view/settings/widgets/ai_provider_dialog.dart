import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_preset.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';

// ---------------------------------------------------------------------------
// Add or edit an AI provider
// ---------------------------------------------------------------------------

class AiProviderDialog extends StatefulWidget {
  final AiProvider? provider;

  const AiProviderDialog({super.key, this.provider});

  @override
  State<AiProviderDialog> createState() => _AiProviderDialogState();
}

class _AiProviderDialogState extends State<AiProviderDialog> {
  final AiSettingsService _settings = GetIt.instance<AiSettingsService>();
  late final TextEditingController _nameController = TextEditingController(text: widget.provider?.name);
  late final TextEditingController _urlController = TextEditingController(text: widget.provider?.url);
  AiPreset? _preset;

  @override
  void dispose() {
    _nameController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final isNew = widget.provider == null;

    return FormDialog(
      title: isNew ? loc.settings_aiProviderAdd : loc.settings_aiProviderEdit,
      submitLabel: loc.common_save,
      onSubmit: _submit,
      children: [
        if (isNew)
          FormDropdownField<AiPreset>(
            label: loc.settings_aiProviderPreset,
            value: _preset,
            items: AiPreset.values,
            labelOf: (preset) => preset.label,
            onChanged: _onPresetChosen,
          ),
        FormTextField(
          label: loc.settings_aiProviderName,
          controller: _nameController,
          maxLength: AiProvider.nameMaxLength,
        ),
        FormTextField(label: loc.settings_aiProviderUrl, controller: _urlController),
        if (!isNew) Text(loc.settings_aiProviderUrlHint),
      ],
    );
  }

  void _onPresetChosen(AiPreset preset) => setState(() {
    _preset = preset;
    _nameController.text = preset.label;
    _urlController.text = preset.url;
  });

  OpResult<Object?> _submit() {
    final provider = widget.provider;
    final name = _nameController.text;
    final url = _urlController.text;

    return provider == null
        ? _settings.addProvider(name: name, url: url)
        : _settings.updateProvider(provider.name, name: name, url: url);
  }
}
