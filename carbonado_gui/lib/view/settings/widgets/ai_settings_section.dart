import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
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
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/counter_field.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';
import 'package:carbonado_ui/widgets/icon_button_widget.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';
import 'package:carbonado_ui/widgets/settings_section_widget.dart';

// ---------------------------------------------------------------------------
// AI chat settings
// ---------------------------------------------------------------------------

class AiSettingsSection extends StatefulWidget {
  static const double controlWidth = 400;

  const AiSettingsSection({super.key});

  @override
  State<AiSettingsSection> createState() => _AiSettingsSectionState();
}

class _AiSettingsSectionState extends State<AiSettingsSection> {
  final AiSettingsService _settings = GetIt.instance<AiSettingsService>();
  final AiModelService _models = GetIt.instance<AiModelService>();
  final TextEditingController _keyController = TextEditingController();
  late final TextEditingController _modelController;
  late AiModelList? _list = _savedList();
  Key _modelFieldKey = UniqueKey();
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
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final provider = _settings.provider;

    return SettingsSectionWidget(
      title: loc.settings_ai,
      children: [
        if (provider == null) _noProvider(loc) else ..._providerFields(loc, provider),
        for (final limit in AiLimit.values) _limitRow(loc, limit),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Provider
  // ---------------------------------------------------------------------------

  Widget _noProvider(AppLocalizations loc) => SettingRow(
    title: loc.settings_aiProvider,
    subtitle: loc.settings_aiHint,
    trailing: ButtonWidget(icon: Icons.add, label: loc.settings_aiProviderAdd, onPressed: _onAddPressed),
  );

  List<Widget> _providerFields(AppLocalizations loc, AiProvider provider) => [
    SettingRow(
      title: loc.settings_aiProvider,
      subtitle: loc.settings_aiHint,
      warningTooltip: provider.isExposed ? AiStrings.privacy(provider) : null,
      titleTrailing: provider.isExposed ? null : _privacyInfo(provider),
      trailing: SizedBox(
        width: AiSettingsSection.controlWidth,
        child: _FieldWithButtons(
          field: DropdownWidget<AiProvider>(
            value: provider,
            items: _settings.providers,
            labelOf: (item) => item.name,
            onChanged: _onProviderChosen,
            borderRadius: ViewSettings.fieldRadius,
          ),
          buttons: [
            _SettingIconButton(icon: Icons.add, tooltip: loc.settings_aiProviderAdd, onPressed: _onAddPressed),
            _SettingIconButton(
              icon: Icons.edit_outlined,
              tooltip: loc.common_edit,
              onPressed: () => _onEditPressed(provider),
            ),
            _SettingIconButton(
              icon: Icons.delete_outline,
              tooltip: loc.common_delete,
              onPressed: () => _onRemovePressed(provider),
            ),
          ],
        ),
      ),
    ),
    if (_settings.apiKey == null) _keyForm(loc) else _savedKey(loc, provider),
    _modelField(loc, provider),
  ];

  Widget _privacyInfo(AiProvider provider) => Tooltip(
    message: AiStrings.privacy(provider),
    child: Icon(
      Icons.info_outline,
      size: ViewSettings.pillIconSize,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    ),
  );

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
    _showModel();
    _list = _savedList();
  });

  // ---------------------------------------------------------------------------
  // API key
  // ---------------------------------------------------------------------------

  Widget _keyForm(AppLocalizations loc) => SettingRow(
    title: loc.settings_aiKey,
    subtitle: loc.settings_aiKeyHint,
    trailing: SizedBox(
      width: AiSettingsSection.controlWidth,
      child: _FieldWithButtons(
        field: FormTextField(controller: _keyController, obscure: true),
        buttons: [ButtonWidget(icon: Icons.save_outlined, label: loc.common_save, onPressed: _onKeySaved)],
      ),
    ),
  );

  Widget _savedKey(AppLocalizations loc, AiProvider provider) => SettingRow(
    title: loc.settings_aiKey,
    subtitle: loc.settings_aiKeyPresent,
    trailing: ButtonWidget(
      icon: Icons.delete_outline,
      label: loc.settings_aiKeyRemove,
      onPressed: () => _onKeyRemoved(provider),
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

  Widget _modelField(AppLocalizations loc, AiProvider provider) {
    final list = _list;

    return SettingRow(
      title: loc.settings_aiModel,
      subtitle: list == null
          ? loc.settings_aiModelsEmpty
          : loc.settings_aiModelsDate(DayDate.format(HistoryService.dayOf(list.downloadedMs))),
      trailing: SizedBox(
        width: AiSettingsSection.controlWidth,
        child: _FieldWithButtons(
          field: FormSuggestionField(
            key: _modelFieldKey,
            controller: _modelController,
            savedText: _settings.modelId,
            suggestions: list?.models ?? const [],
            onSelected: _onModelChosen,
          ),
          buttons: [
            _SettingIconButton(
              icon: Icons.refresh,
              tooltip: loc.settings_aiModelsRefresh,
              onPressed: _refreshing ? null : () => _onRefreshPressed(provider),
            ),
            ButtonWidget(
              icon: Icons.save_outlined,
              label: loc.common_save,
              onPressed: () => _onModelChosen(_modelController.text),
            ),
          ],
        ),
      ),
    );
  }

  AiModelList? _savedList() {
    final provider = _settings.provider;

    return provider == null ? null : _models.saved(provider);
  }

  void _showModel() {
    _modelController.text = _settings.modelId ?? '';
    _modelFieldKey = UniqueKey();
  }

  void _onModelChosen(String model) {
    final result = _settings.setModel(model);
    if (result.ok) setState(_showModel);
    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.settings_aiModelSaved);
  }

  Future<void> _onRefreshPressed(AiProvider provider) async {
    setState(() => _refreshing = true);
    final result = await _models.refresh(provider, _settings.apiKey);
    if (!mounted) return;

    setState(() {
      _refreshing = false;
      _list = _savedList();
      _modelFieldKey = UniqueKey();
    });
    if (_settings.provider != provider) return;

    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.settings_aiModelsRefreshed);
  }

  // ---------------------------------------------------------------------------
  // Limits
  // ---------------------------------------------------------------------------

  Widget _limitRow(AppLocalizations loc, AiLimit limit) => SettingRow(
    title: switch (limit) {
      AiLimit.transactions => loc.settings_aiLimitTransactions,
      AiLimit.lookups => loc.settings_aiLimitLookups,
      AiLimit.rounds => loc.settings_aiLimitRounds,
      AiLimit.seconds => loc.settings_aiLimitSeconds,
    },
    subtitle: '${_limitHint(loc, limit)} (${loc.settings_aiLimitRange(limit.min, limit.max)})',
    trailing: SizedBox(
      width: ViewSettings.shortFieldWidth,
      child: CounterField(
        value: _settings.limit(limit),
        min: limit.min,
        max: limit.max,
        onChanged: (value) => _onLimitChanged(limit, value),
      ),
    ),
  );

  String _limitHint(AppLocalizations loc, AiLimit limit) => switch (limit) {
    AiLimit.transactions => loc.settings_aiLimitTransactionsHint,
    AiLimit.lookups => loc.settings_aiLimitLookupsHint,
    AiLimit.rounds => loc.settings_aiLimitRoundsHint,
    AiLimit.seconds => loc.settings_aiLimitSecondsHint,
  };

  void _onLimitChanged(AiLimit limit, int value) {
    final result = _settings.setLimit(limit.name, '$value');
    setState(() {});
    showOpResult(context, result);
  }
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
      children: [
        Expanded(child: field),
        ...buttons,
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Icon button of a setting
// ---------------------------------------------------------------------------

class _SettingIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  const _SettingIconButton({required this.icon, required this.tooltip, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return IconButtonWidget(
      icon: icon,
      tooltip: tooltip,
      buttonWidth: ViewSettings.iconButtonWidth,
      onPressed: onPressed,
    );
  }
}
