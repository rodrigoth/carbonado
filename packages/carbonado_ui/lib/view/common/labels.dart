import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/webdav_preset.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';

// ---------------------------------------------------------------------------
// Domain value labels
// ---------------------------------------------------------------------------

String categoryTypeLabel(AppLocalizations loc, CategoryType type) => switch (type) {
  CategoryType.income => loc.categoryType_income,
  CategoryType.debt => loc.categoryType_debt,
  CategoryType.expense => loc.categoryType_expense,
  CategoryType.saving => loc.categoryType_saving,
};

String changeSourceLabel(AppLocalizations loc, String source) =>
    source == ChangeSource.agent.name ? loc.history_sourceAgent : loc.history_sourceUser;

String historyWhenLabel(AppLocalizations loc, int ms) {
  final day = HistoryService.dayOf(ms);
  final dayLabel = switch (DayDate.daysSince(day)) {
    0 => loc.history_today,
    1 => loc.history_yesterday,
    _ => DayDate.format(day),
  };
  return loc.history_when(dayLabel, HistoryService.formatClock(ms));
}

String historyTableLabel(AppLocalizations loc, String table) => switch (table) {
  Tables.accounts => loc.history_tableAccounts,
  Tables.categories => loc.history_tableCategories,
  Tables.importProfiles => loc.history_tableImportProfiles,
  Tables.categoryPeriods => loc.history_tablePlans,
  Tables.budgetSettings => loc.history_tableBudgetSettings,
  Tables.investments => loc.history_tableInvestments,
  Tables.investmentAmounts => loc.history_tableInvestmentAmounts,
  _ => loc.history_tableTransactions,
};

String webDavPresetLabel(AppLocalizations loc, WebDavPreset preset) => switch (preset) {
  WebDavPreset.nextcloud => loc.sync_preset_nextcloud,
  WebDavPreset.koofr => loc.sync_preset_koofr,
  WebDavPreset.kdrive => loc.sync_preset_kdrive,
  WebDavPreset.pcloudEu => loc.sync_preset_pcloudEu,
  WebDavPreset.pcloudUs => loc.sync_preset_pcloudUs,
  WebDavPreset.synology => loc.sync_preset_synology,
};
