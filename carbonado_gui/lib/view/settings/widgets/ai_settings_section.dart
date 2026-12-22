import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_gui/view/ai_chat/ai_provider_label.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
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

  const AiSettingsSection({super.key});

  @override
  State<AiSettingsSection> createState() => _AiSettingsSectionState();
}

class _AiSettingsSectionState extends State<AiSettingsSection> {
  final AiSettingsService _settings = GetIt.instance<AiSettingsService>();
  final AiModelService _models = GetIt.instance<AiModelService>();
  final TextEditingController _keyController = TextEditingController();
  late final Map<AiLimit, TextEditingController> _limitControllers = {
    for (final limit in AiLimit.values) limit: TextEditingController(text: '${_settings.limit(limit)}'),
  };
  late AiModelList? _list = _models.saved(_settings.provider);
  bool _refreshing = false;

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void dispose() {
    _keyController.dispose();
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
    final list = _list;
    final models = list?.models ?? const <String>[];

    return SectionCard(
      icon: PageIcons.aiChat,
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      title: loc.settings_ai,
      trailing: '',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: ViewSettings.fieldGap,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AiSettingsSection.fieldWidth),
            child: FormDropdownField<AiProvider>(
              label: loc.settings_aiProvider,
              value: provider,
              items: AiProvider.values,
              labelOf: (item) => aiProviderLabel(loc, item),
              onChanged: _onProviderChosen,
            ),
          ),
          _HintText(
            loc.settings_aiPolicy(
              DayDate.formatFr(DayDate.parseToMs(provider.policyCheckedOn)!),
              provider.policyUrl,
            ),
          ),
          if (provider.retention == AiRetention.zeroOnRequest)
            Text(
              loc.settings_aiRetentionWarning(provider.label),
              style: TextStyle(fontSize: ViewSettings.tableFontSize, color: Theme.of(context).colorScheme.error),
            ),
          Text(
            loc.settings_aiHint(provider.label),
            style: const TextStyle(fontSize: ViewSettings.tableFontSize),
          ),
          if (_settings.apiKey == null) _keyForm(loc) else _savedKey(loc),
          _FieldWithButton(
            field: FormDropdownField<String>(
              label: loc.settings_aiModel,
              value: models.where((model) => model == _settings.modelId).firstOrNull,
              items: models,
              labelOf: (model) => model,
              onChanged: _onModelChosen,
            ),
            button: ButtonWidget(
              icon: Icons.refresh,
              label: loc.settings_aiModelsRefresh,
              onPressed: _refreshing ? null : _onRefreshPressed,
            ),
          ),
          _HintText(
            list == null
                ? loc.settings_aiModelsEmpty
                : loc.settings_aiModelsDate(DayDate.formatFr(HistoryService.dayOf(list.downloadedMs))),
          ),
          _HintText(loc.settings_aiPrices(provider.pricesUrl)),
          Wrap(
            spacing: ViewSettings.fieldGap,
            runSpacing: ViewSettings.fieldGap,
            crossAxisAlignment: WrapCrossAlignment.end,
            children: [
              for (final MapEntry(key: limit, value: controller) in _limitControllers.entries)
                FormIntegerField(
                  label: _limitLabel(loc, limit),
                  controller: controller,
                  maxDigits: '${limit.max}'.length,
                ),
              ButtonWidget(icon: Icons.save_outlined, label: loc.common_save, onPressed: _onLimitsSaved),
            ],
          ),
          _HintText(loc.settings_aiLimitsHint),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Provider
  // ---------------------------------------------------------------------------

  void _onProviderChosen(AiProvider provider) {
    final result = _settings.setProvider(provider.name);
    setState(() {
      _keyController.clear();
      _list = _models.saved(_settings.provider);
    });
    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.settings_aiProviderSaved);
  }

  // ---------------------------------------------------------------------------
  // API key
  // ---------------------------------------------------------------------------

  Widget _keyForm(AppLocalizations loc) => _FieldWithButton(
    field: FormTextField(label: loc.settings_aiKey(_settings.provider.label), controller: _keyController, obscure: true),
    button: ButtonWidget(icon: Icons.save_outlined, label: loc.common_save, onPressed: _onKeySaved),
  );

  Widget _savedKey(AppLocalizations loc) => LabeledField(
    label: loc.settings_aiKey(_settings.provider.label),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: ViewSettings.fieldGap,
      children: [
        Text(loc.settings_aiKeyPresent, style: const TextStyle(fontSize: ViewSettings.fieldFontSize)),
        ButtonWidget(icon: Icons.delete_outline, label: loc.settings_aiKeyRemove, onPressed: _onKeyRemoved),
      ],
    ),
  );

  void _onKeySaved() {
    final result = _settings.setApiKey(_keyController.text);
    if (result.ok) setState(_keyController.clear);
    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.settings_aiKeySaved);
  }

  Future<void> _onKeyRemoved() async {
    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.settings_aiKeyRemoveTitle,
      message: loc.settings_aiKeyRemoveMessage(_settings.provider.label),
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

  Future<void> _onModelChosen(String model) async {
    final result = await _settings.setModel(model);
    if (!mounted) return;

    setState(() {});
    showOpResult(context, result, successMessage: AppLocalizations.of(context)!.settings_aiModelSaved);
  }

  Future<void> _onRefreshPressed() async {
    setState(() => _refreshing = true);
    final result = await _models.refresh(_settings.provider, _settings.apiKey);
    if (!mounted) return;

    setState(() {
      _refreshing = false;
      _list = _models.saved(_settings.provider);
    });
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
// Field followed by a button
// ---------------------------------------------------------------------------

class _FieldWithButton extends StatelessWidget {
  final Widget field;
  final Widget button;

  const _FieldWithButton({required this.field, required this.button});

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
        button,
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
