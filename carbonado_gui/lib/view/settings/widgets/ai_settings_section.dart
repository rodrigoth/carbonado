import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_gui/view/settings/widgets/ai_provider_dialog.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';
import 'package:carbonado_ui/widgets/snack_widget.dart';

// ---------------------------------------------------------------------------
// AI chat settings
// ---------------------------------------------------------------------------

class AiSettingsSection extends StatefulWidget {
  static const double fieldWidth = 560;
  static const double limitWidth = (fieldWidth - ViewSettings.fieldGap) / 2;

  const AiSettingsSection({super.key});

  @override
  State<AiSettingsSection> createState() => _AiSettingsSectionState();
}

class _AiSettingsSectionState extends State<AiSettingsSection> {
  final AiSettingsService _settings = GetIt.instance<AiSettingsService>();
  final AiModelService _models = GetIt.instance<AiModelService>();
  final TextEditingController _keyController = TextEditingController();
  late final TextEditingController _modelController;
  late final Map<AiLimit, TextEditingController> _limitControllers = {
    for (final limit in AiLimit.values) limit: TextEditingController(text: '${_settings.limit(limit)}'),
  };
  late AiModelList? _list = _savedList();
  bool _refreshing = false;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _modelController = TextEditingController(text: _settings.modelId);
  }

  @override
  void dispose() {
    _keyController.dispose();
    _modelController.dispose();
    for (final controller in _limitControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final provider = _settings.provider;

    return SectionCard(
      icon: PageIcons.aiChat,
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      title: loc.settings_ai,
      trailing: '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ViewSettings.fieldGap,
        children: [
          Text(loc.settings_aiHint, style: const TextStyle(fontSize: ViewSettings.tableFontSize)),
          if (provider == null) ..._noProvider(loc) else ..._providerFields(loc, provider),
          _FieldWithButtons(
            field: SizedBox(
              width: double.infinity,
              child: Wrap(
                spacing: ViewSettings.fieldGap,
                runSpacing: ViewSettings.fieldGap,
                crossAxisAlignment: WrapCrossAlignment.end,
                children: [
                  for (final MapEntry(key: limit, value: controller) in _limitControllers.entries)
                    SizedBox(
                      width: AiSettingsSection.limitWidth,
                      child: FormIntegerField(
                        label: _limitLabel(loc, limit),
                        controller: controller,
                        maxDigits: '${limit.max}'.length,
                        width: AiSettingsSection.limitWidth,
                      ),
                    ),
                ],
              ),
            ),
            buttons: [ButtonWidget(icon: Icons.save_outlined, label: loc.common_save, onPressed: _onLimitsSaved)],
          ),
          _HintText(loc.settings_aiLimitsHint),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Provider
  // ---------------------------------------------------------------------------

  List<Widget> _noProvider(AppLocalizations loc) => [
    _HintText(loc.settings_aiProvidersEmpty),
    _addButton(loc),
  ];

  List<Widget> _providerFields(AppLocalizations loc, AiProvider provider) => [
    _FieldWithButtons(
      field: FormDropdownField<AiProvider>(
        label: loc.settings_aiProvider,
        value: provider,
        items: _settings.providers,
        labelOf: (item) => item.name,
        onChanged: _onProviderChosen,
      ),
      buttons: [
        _addButton(loc),
        ButtonWidget(icon: Icons.edit_outlined, label: loc.common_edit, onPressed: () => _onEditPressed(provider)),
        ButtonWidget(icon: Icons.delete_outline, label: loc.common_delete, onPressed: () => _onRemovePressed(provider)),
      ],
    ),
    Text(AiStrings.privacy(provider), style: const TextStyle(fontSize: ViewSettings.tableFontSize)),
    if (_settings.apiKey == null) _keyForm(loc, provider) else _savedKey(loc, provider),
    ..._modelFields(loc, provider),
  ];

  Widget _addButton(AppLocalizations loc) =>
      ButtonWidget(icon: Icons.add, label: loc.settings_aiProviderAdd, onPressed: _onAddPressed);

  void _onProviderChosen(AiProvider provider) {
    final result = _settings.setProvider(provider.name);
    _showProvider();
    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.settings_aiProviderSaved);
  }

  Future<void> _onAddPressed() => _openDialog(const AiProviderDialog());

  Future<void> _onEditPressed(AiProvider provider) => _openDialog(AiProviderDialog(provider: provider));

  Future<void> _openDialog(AiProviderDialog dialog) async {
    final before = _settings.provider;
    await showFormDialog(
      context,
      dialog: dialog,
      successMessage: AppLocalizations.of(context)!.settings_aiProviderSaved,
    );
    if (!mounted) return;

    _settings.provider == before ? setState(() {}) : _showProvider();
  }

  Future<void> _onRemovePressed(AiProvider provider) async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.settings_aiProviderRemoveTitle,
      message: loc.settings_aiProviderRemoveMessage(provider.name),
      confirmLabel: loc.common_delete,
    );
    if (!confirmed || !mounted) return;

    final result = _settings.removeProvider(provider.name);
    _showProvider();
    showOpResult(context, result, successMessage: loc.settings_aiProviderRemoved);
  }

  void _showProvider() => setState(() {
    _keyController.clear();
    _modelController.text = _settings.modelId ?? '';
    _list = _savedList();
  });

  // ---------------------------------------------------------------------------
  // API key
  // ---------------------------------------------------------------------------

  Widget _keyForm(AppLocalizations loc, AiProvider provider) => _FieldWithButtons(
    field: FormTextField(label: loc.settings_aiKey(provider.name), controller: _keyController, obscure: true),
    buttons: [ButtonWidget(icon: Icons.save_outlined, label: loc.common_save, onPressed: _onKeySaved)],
  );

  Widget _savedKey(AppLocalizations loc, AiProvider provider) => LabeledField(
    label: loc.settings_aiKey(provider.name),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ViewSettings.fieldGap,
      children: [
        Text(loc.settings_aiKeyPresent, style: const TextStyle(fontSize: ViewSettings.fieldFontSize)),
        ButtonWidget(icon: Icons.delete_outline, label: loc.settings_aiKeyRemove, onPressed: () => _onKeyRemoved(provider)),
      ],
    ),
  );

  void _onKeySaved() {
    final result = _settings.setApiKey(_keyController.text);
    if (result.ok) setState(_keyController.clear);
    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.settings_aiKeySaved);
  }

  Future<void> _onKeyRemoved(AiProvider provider) async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.settings_aiKeyRemoveTitle,
      message: loc.settings_aiKeyRemoveMessage(provider.name),
      confirmLabel: loc.settings_aiKeyRemove,
    );
    if (!confirmed || !mounted) return;

    final result = _settings.removeApiKey();
    setState(() {});
    showOpResult(context, result, successMessage: loc.settings_aiKeyRemoved);
  }

  // ---------------------------------------------------------------------------
  // Model
  // ---------------------------------------------------------------------------

  List<Widget> _modelFields(AppLocalizations loc, AiProvider provider) {
    final list = _list;
    final models = list?.models ?? const <String>[];

    return [
      _FieldWithButtons(
        field: FormDropdownField<String>(
          label: loc.settings_aiModel,
          value: models.where((model) => model == _settings.modelId).firstOrNull,
          items: models,
          labelOf: (model) => model,
          onChanged: _onModelChosen,
        ),
        buttons: [
          ButtonWidget(
            icon: Icons.refresh,
            label: loc.settings_aiModelsRefresh,
            onPressed: _refreshing ? null : () => _onRefreshPressed(provider),
          ),
        ],
      ),
      _HintText(
        list == null
            ? loc.settings_aiModelsEmpty
            : loc.settings_aiModelsDate(DayDate.format(HistoryService.dayOf(list.downloadedMs))),
      ),
      _FieldWithButtons(
        field: FormTextField(label: loc.settings_aiModelName, controller: _modelController),
        buttons: [
          ButtonWidget(
            icon: Icons.save_outlined,
            label: loc.common_save,
            onPressed: () => _onModelChosen(_modelController.text),
          ),
        ],
      ),
    ];
  }

  AiModelList? _savedList() {
    final provider = _settings.provider;

    return provider == null ? null : _models.saved(provider);
  }

  void _onModelChosen(String model) {
    final result = _settings.setModel(model);
    if (result.ok) setState(() => _modelController.text = _settings.modelId ?? '');
    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.settings_aiModelSaved);
  }

  Future<void> _onRefreshPressed(AiProvider provider) async {
    setState(() => _refreshing = true);
    final result = await _models.refresh(provider, _settings.apiKey);
    if (!mounted) return;

    setState(() {
      _refreshing = false;
      _list = _savedList();
    });
    if (_settings.provider != provider) return;

    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.settings_aiModelsRefreshed);
  }

  // ---------------------------------------------------------------------------
  // Limits
  // ---------------------------------------------------------------------------

  void _onLimitsSaved() {
    final loc = AppLocalizations.of(context)!;
    for (final MapEntry(key: limit, value: controller) in _limitControllers.entries) {
      if (!_settings.checkLimit(limit.name, controller.text).ok) {
        SnackWidget.show(context, loc.settings_aiLimitInvalid(_limitLabel(loc, limit)), isError: true);
        return;
      }
    }

    final results = [
      for (final MapEntry(key: limit, value: controller) in _limitControllers.entries)
        _settings.setLimit(limit.name, controller.text),
    ];
    showOpResult(
      context,
      results.where((result) => !result.ok).firstOrNull ?? const OpResult<void>.ok(),
      successMessage: loc.settings_aiLimitsSaved,
    );
  }

  String _limitLabel(AppLocalizations loc, AiLimit limit) => loc.settings_aiLimitRange(
    switch (limit) {
      AiLimit.transactions => loc.settings_aiLimitTransactions,
      AiLimit.lookups => loc.settings_aiLimitLookups,
      AiLimit.rounds => loc.settings_aiLimitRounds,
      AiLimit.seconds => loc.settings_aiLimitSeconds,
    },
    limit.min,
    limit.max,
  );
}

// ---------------------------------------------------------------------------
// Field followed by buttons
// ---------------------------------------------------------------------------

class _FieldWithButtons extends StatelessWidget {
  final Widget field;
  final List<Widget> buttons;

  const _FieldWithButtons({required this.field, required this.buttons});

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: ViewSettings.toolbarSpacing,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Flexible(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AiSettingsSection.fieldWidth),
            child: field,
          ),
        ),
        ...buttons,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Hint
// ---------------------------------------------------------------------------

class _HintText extends StatelessWidget {
  final String text;

  const _HintText(this.text);

  @override
  Widget build(BuildContext context) {
    return SelectableText(
      text,
      style: TextStyle(
        fontSize: ViewSettings.labelFontSize,
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      ),
    );
  }
}
