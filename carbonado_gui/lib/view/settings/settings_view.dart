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
import 'package:carbonado_gui/view/settings/widgets/setting_field.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/confirm_dialog.dart';
import 'package:carbonado_ui/view/common/disclaimer_dialog.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';
import 'package:carbonado_ui/widgets/counter_field.dart';
import 'package:carbonado_ui/widgets/dropdown_widget.dart';
import 'package:carbonado_ui/widgets/outlined_button.dart';
import 'package:carbonado_ui/widgets/settings_section_widget.dart';
import 'package:carbonado_ui/widgets/toggle_button_widget.dart';

// ---------------------------------------------------------------------------
// Settings page
// ---------------------------------------------------------------------------

class SettingsView extends StatefulWidget {
  const SettingsView({super.key});

  @override
  State<SettingsView> createState() => _SettingsViewState();
}

class _SettingsViewState extends State<SettingsView> {
  final SettingsService _settings = GetIt.instance<SettingsService>();
  final LanguageService _languageService = GetIt.instance<LanguageService>();
  final LoginService _loginService = GetIt.instance<LoginService>();
  final ScrollController _scrollController = ScrollController();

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
    _scrollController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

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
                    spacing: ViewSettings.categorySectionPadding,
                    children: [
                      _general(loc),
                      _security(loc),
                      if (!_loginService.isDemo) const AiSettingsSection(),
                      _about(loc),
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
  // Groups
  // ---------------------------------------------------------------------------

  Widget _general(AppLocalizations loc) => SettingsGroup(
    title: loc.settings_general,
    children: [
      SettingRow(
        title: loc.settings_language,
        subtitle: loc.settings_languageHint,
        trailing: SizedBox(
          width: ViewSettings.selectorWidth,
          child: DropdownWidget<AppLanguage>(
            value: _languageService.language,
            items: AppLanguage.values,
            labelOf: (language) => language.label,
            onChanged: _onLanguageChosen,
            borderRadius: ViewSettings.fieldRadius,
          ),
        ),
      ),
      SettingRow(
        title: loc.settings_currency,
        subtitle: loc.settings_currencyHint,
        trailing: SizedBox(
          width: ViewSettings.selectorWidth,
          child: DropdownWidget<AppCurrency>(
            value: _settings.currency,
            items: AppCurrency.values,
            labelOf: (currency) => currency.label,
            onChanged: _onCurrencyChosen,
            borderRadius: ViewSettings.fieldRadius,
          ),
        ),
      ),
      SettingRow(
        title: loc.settings_importSuggestions,
        subtitle: loc.settings_importSuggestionsHint,
        trailing: ToggleButton(
          selected: _settings.importSuggestions,
          onChanged: _onImportSuggestionsChanged,
          selectedLabel: loc.common_yes,
          unselectedLabel: loc.common_no,
          fontSize: ViewSettings.labelFontSize,
        ),
      ),
    ],
  );

  Widget _security(AppLocalizations loc) => SettingsGroup(
    title: loc.settings_security,
    children: [
      SettingRow(
        title: loc.settings_autoLogoff,
        subtitle: loc.settings_autoLogoffHint(SettingsService.autoLogoffMin, SettingsService.autoLogoffMax),
        trailing: SizedBox(
          width: ViewSettings.shortFieldWidth,
          child: CounterField(
            value: _settings.autoLogoffMinutes,
            min: SettingsService.autoLogoffMin,
            max: SettingsService.autoLogoffMax,
            onChanged: _onAutoLogoffChanged,
          ),
        ),
      ),
      if (!_loginService.isDemo) const BackupSettingsSection(),
    ],
  );

  Widget _about(AppLocalizations loc) => SettingsGroup(
    title: loc.settings_about,
    children: [
      SettingRow(
        title: loc.disclaimer_title,
        trailing: ButtonWidget(
          icon: Icons.description_outlined,
          label: loc.disclaimer_open,
          onPressed: () => unawaited(showDisclaimerDialog(context)),
        ),
      ),
    ],
  );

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

  void _onAutoLogoffChanged(int minutes) => showOpResult(context, _settings.setAutoLogoff('$minutes'));
}
