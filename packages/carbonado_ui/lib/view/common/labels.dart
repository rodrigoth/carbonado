import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/schema.dart';
import 'package:carbonado_domain/dto/webdav_preset.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

// ---------------------------------------------------------------------------
// Domain value labels
// ---------------------------------------------------------------------------

String categoryTypeLabel(AppLocalizations loc, CategoryType type) => switch (type) {
  CategoryType.income => loc.categoryType_income,
  CategoryType.debt => loc.categoryType_debt,
  CategoryType.expense => loc.categoryType_expense,
  CategoryType.saving => loc.categoryType_saving,
};

String monthLabel(BudgetMonth month) => DateFormat.yMMMM().format(DateTime(month.year, month.month));

String shortMonthLabel(BudgetMonth month) => DateFormat.yMMM().format(DateTime(month.year, month.month));

String accountPlace(Account account) =>
    [?account.institution, ?account.owner].where((detail) => detail.isNotEmpty).join(' · ');

String accountTypeLabel(AccountType type) => toBeginningOfSentenceCase(HistoryStrings.accountTypes[type.name]!);

String? accountTypeExplanation(AppLocalizations loc, AccountType type) => switch (type) {
  AccountType.pea => loc.accountType_peaExplanation,
  AccountType.peaPme => loc.accountType_peaPmeExplanation,
  AccountType.cto => loc.accountType_ctoExplanation,
  AccountType.assuranceVie => loc.accountType_assuranceVieExplanation,
  AccountType.livret => loc.accountType_livretExplanation,
  AccountType.scpi => loc.accountType_scpiExplanation,
  AccountType.other => null,
};

String assetClassLabel(AssetClass assetClass) =>
    toBeginningOfSentenceCase(HistoryStrings.assetClasses[assetClass.name]!);

String changeSourceLabel(AppLocalizations loc, String source) =>
    source == ChangeSource.agent.name ? loc.history_sourceAgent : loc.history_sourceUser;

String historyWhenLabel(AppLocalizations loc, int ms) {
  final day = HistoryService.dayOf(ms);
  final dayLabel = switch (DayDate.daysSince(day)) {
    0 => loc.history_today,
    1 => loc.history_yesterday,
    _ => DayDate.formatFr(day),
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
