import 'dart:async';

import 'package:carbonado_domain/api/language_service.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/dto/app_currency.dart';
import 'package:carbonado_domain/dto/app_language.dart';
import 'package:get_it/get_it.dart';
import 'package:material_ui/material_ui.dart';
import 'package:carbonado_gui/view/settings/widgets/ai_settings_section.dart';
import 'package:carbonado_gui/view/settings/widgets/backup_settings_section.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/disclaimer_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';

// ---------------------------------------------------------------------------
// Settings page
// ---------------------------------------------------------------------------

class SettingsView extends StatefulWidget {
  static const double fieldWidth = 360;

  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  static const int autoLogoffDigits = 3;

  final SettingsService _settings = GetIt.instance<SettingsService>();
  final LanguageService _languageService = GetIt.instance<LanguageService>();
  final LoginService _loginService = GetIt.instance<LoginService>();
  final ScrollController _scrollController = ScrollController();
  late final TextEditingController _autoLogoffController = TextEditingController(
    text: '${_settings.autoLogoffMinutes}',
  );

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  @override
  void initState() {
    super.initState();
    _settings.addListener(_onSettingsChanged);
  }

  @override
  void dispose() {
    _settings.removeListener(_onSettingsChanged);
    _autoLogoffController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final cardColor = Theme.of(context).colorScheme.surfaceContainerLowest;

    return Padding(
      padding: const EdgeInsets.all(ViewSettings.pagePadding),
      child: Column(
        children: [
          PageHeaderBar(icon: PageIcons.settings, title: loc.nav_settings, actions: (_) => const []),
          const SizedBox(height: ViewSettings.sectionSpacing),
          Expanded(
            child: AppPanelBar(
              child: Scrollbar(
                controller: _scrollController,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: ViewSettings.categorySectionGap,
                    children: [
                      SectionCard(
                        icon: Icons.language,
                        color: cardColor,
                        title: loc.settings_language,
                        trailing: '',
                        child: _SettingField(
                          hint: loc.settings_languageHint,
                          field: FormDropdownField<AppLanguage>(
                            label: loc.settings_language,
                            value: _languageService.language,
                            items: AppLanguage.values,
                            labelOf: (language) => language.label,
                            onChanged: _onLanguageChosen,
                          ),
                        ),
                      ),
                      SectionCard(
                        icon: Icons.payments_outlined,
                        color: cardColor,
                        title: loc.settings_currency,
                        trailing: '',
                        child: _SettingField(
                          hint: loc.settings_currencyHint,
                          field: FormDropdownField<AppCurrency>(
                            label: loc.settings_currency,
                            value: _settings.currency,
                            items: AppCurrency.values,
                            labelOf: (currency) => currency.label,
                            onChanged: _onCurrencyChosen,
                          ),
                        ),
                      ),
                      SectionCard(
                        icon: Icons.auto_awesome_outlined,
                        color: cardColor,
                        title: loc.settings_importSuggestions,
                        trailing: '',
                        child: _SettingField(
                          hint: loc.settings_importSuggestionsHint,
                          field: Material(
                            type: MaterialType.transparency,
                            child: CheckboxListTile(
                              value: _settings.importSuggestions,
                              onChanged: (value) => _onImportSuggestionsChanged(value!),
                              title: Text(
                                loc.settings_importSuggestionsLabel,
                                style: const TextStyle(fontSize: ViewSettings.fieldFontSize),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                              contentPadding: EdgeInsets.zero,
                              dense: true,
                            ),
                          ),
                        ),
                      ),
                      SectionCard(
                        icon: Icons.timer_outlined,
                        color: cardColor,
                        title: loc.settings_autoLogoff,
                        trailing: '',
                        child: _SettingField(
                          hint: loc.settings_autoLogoffHint,
                          field: Row(
                            spacing: ViewSettings.toolbarSpacing,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              FormIntegerField(
                                label: loc.settings_autoLogoffMinutes,
                                controller: _autoLogoffController,
                                maxDigits: autoLogoffDigits,
                              ),
                              ButtonWidget(
                                icon: Icons.save_outlined,
                                label: loc.common_save,
                                onPressed: _onAutoLogoffSaved,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (!_loginService.isDemo) ...const [BackupSettingsSection(), AiSettingsSection()],
                      SectionCard(
                        icon: Icons.info_outline,
                        color: cardColor,
                        title: loc.disclaimer_title,
                        trailing: '',
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: ButtonWidget(
                            icon: Icons.description_outlined,
                            label: loc.disclaimer_open,
                            onPressed: () => unawaited(showDisclaimerDialog(context)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  void _onLanguageChosen(AppLanguage language) =>
      showOpResult(context, _languageService.setLanguage(language.code));

  Future<void> _onCurrencyChosen(AppCurrency currency) async {
    if (currency == _settings.currency) return;

    final loc = AppLocalizations.of(context)!;
    final confirmed = await showConfirmDialog(
      context,
      title: loc.settings_currencyChangeTitle(currency.label),
      message: loc.settings_currencyChangeMessage,
      confirmLabel: loc.settings_currencyChange,
    );
    if (!confirmed || !mounted) return;

    showOpResult(context, _settings.setCurrency(currency.code), successMessage: loc.settings_currencySaved);
  }

  void _onImportSuggestionsChanged(bool enabled) => showOpResult(context, _settings.setImportSuggestions(enabled));

  void _onAutoLogoffSaved() {
    final loc = AppLocalizations.of(context)!;
    showOpResult(
      context,
      _settings.setAutoLogoff(_autoLogoffController.text),
      successMessage: loc.settings_autoLogoffSaved,
    );
  }
}

// ---------------------------------------------------------------------------
// Setting field with its hint
// ---------------------------------------------------------------------------

class _SettingField extends StatelessWidget {
  final String hint;
  final Widget field;

  const _SettingField({required this.hint, required this.field});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ViewSettings.titleGap,
      children: [
        SizedBox(width: SettingsView.fieldWidth, child: field),
        Text(
          hint,
          style: TextStyle(
            fontSize: ViewSettings.labelFontSize,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
