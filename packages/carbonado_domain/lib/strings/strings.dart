import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';

// ---------------------------------------------------------------------------
// Command contract strings
// ---------------------------------------------------------------------------

class CommandStrings {
  static const commandFailed = 'The command failed. See the log for details.';
  static String missingArgument(String name) => 'Missing argument "$name".';
  static String unknownParameter(String name) => 'Unknown parameter "$name".';
  static String duplicateParameter(String name) => 'Parameter "$name" is given more than once.';
  static String tooManyArguments(int maxCount) => 'Too many arguments, at most $maxCount expected.';
  static String wrongType(String name, String expected) => 'Parameter "$name" expects $expected.';
  static String unknownChoice(String name, String value, List<String> validValues) =>
      'Parameter "$name": "$value" is not one of ${validValues.join(', ')}.';
  static String emptyPath(String name) => 'Parameter "$name" needs a file path.';
  static String invalidCommandName(String name, String groupId) => 'Invalid name "$name" in "$groupId".';
  static String duplicateCommandName(String name, String groupId) => 'Duplicate name "$name" in "$groupId".';
  static String cannotMergeGroup(String otherId, String targetId) => 'Cannot merge group "$otherId" into "$targetId".';
  static String paramTypeLabel(CommandParamType type) => switch (type) {
    CommandParamType.integer => 'an integer',
    CommandParamType.text => 'text',
    CommandParamType.boolean => 'true or false',
    CommandParamType.choice => 'one of the listed values',
    CommandParamType.choiceList => 'a comma-separated list of the listed values',
    CommandParamType.integerList => 'a comma-separated list of integers',
    CommandParamType.textList => 'a comma-separated list of text',
    CommandParamType.inputFile || CommandParamType.outputFile => 'a file path',
  };
}

// ---------------------------------------------------------------------------
// Category strings
// ---------------------------------------------------------------------------

class CategoryStrings {
  static const systemEnvelope = 'System Envelope';
  static String get nameEmpty => DomainStrings.current.categoryNameEmpty;
  static String get notFound => DomainStrings.current.categoryNotFound;
  static String get inUse => DomainStrings.current.categoryInUse;
  static String get systemLocked => DomainStrings.current.categorySystemLocked;
  static String nameTooLong(int maxLength) => DomainStrings.current.categoryNameTooLong(maxLength);
  static String noteTooLong(int maxLength) => DomainStrings.current.categoryNoteTooLong(maxLength);
  static String unknownType(String value, List<String> validValues) =>
      DomainStrings.current.categoryUnknownType(value, validValues);
}

// ---------------------------------------------------------------------------
// Account strings
// ---------------------------------------------------------------------------

class AccountStrings {
  static String get nameEmpty => DomainStrings.current.accountNameEmpty;
  static String get notFound => DomainStrings.current.accountNotFound;
  static String get inUse => DomainStrings.current.accountInUse;
  static String get nameDuplicate => DomainStrings.current.accountNameDuplicate;
  static String closingDayInvalid(int min, int max) => DomainStrings.current.accountClosingDayInvalid(min, max);
  static String nameTooLong(int maxLength) => DomainStrings.current.accountNameTooLong(maxLength);
  static String noteTooLong(int maxLength) => DomainStrings.current.accountNoteTooLong(maxLength);
  static String detailTooLong(int maxLength) => DomainStrings.current.accountDetailTooLong(maxLength);
  static String get priorDepositsNegative => DomainStrings.current.accountPriorDepositsNegative;
  static String unknownType(String value, List<String> validValues) =>
      DomainStrings.current.accountUnknownType(value, validValues);
}

// ---------------------------------------------------------------------------
// Transaction strings
// ---------------------------------------------------------------------------

class TransactionStrings {
  static String get notFound => DomainStrings.current.transactionNotFound;
  static String get amountZero => DomainStrings.current.transactionAmountZero;
  static String get transferAmountNotPositive => DomainStrings.current.transactionTransferAmountNotPositive;
  static String get sameAccount => DomainStrings.current.transactionSameAccount;
  static String balanceTooLow(String account, String balance, String date) =>
      DomainStrings.current.transactionBalanceTooLow(account, balance, date);
  static String sellFirst(String account, String cash) => DomainStrings.current.transactionSellFirst(account, cash);
  static String amountsOutdated(String account) => DomainStrings.current.transactionAmountsOutdated(account);
  static String laterAmounts(String account) => DomainStrings.current.transactionLaterAmounts(account);
  static String get categoryRequired => DomainStrings.current.transactionCategoryRequired;
  static String get categoryNotAllowed => DomainStrings.current.transactionCategoryNotAllowed;
  static String get locked => DomainStrings.current.transactionLocked;
  static String backdated(String account, String date) => DomainStrings.current.transactionBackdated(account, date);
}

// ---------------------------------------------------------------------------
// Investment strings
// ---------------------------------------------------------------------------

class InvestmentStrings {
  static String get nameEmpty => DomainStrings.current.investmentNameEmpty;
  static String nameTooLong(int maxLength) => DomainStrings.current.investmentNameTooLong(maxLength);
  static String get nameDuplicate => DomainStrings.current.investmentNameDuplicate;
  static String get notFound => DomainStrings.current.investmentNotFound;
  static String get accountOnBudget => DomainStrings.current.investmentAccountOnBudget;
  static String unknownAssetClass(String value, List<String> validValues) =>
      DomainStrings.current.investmentUnknownAssetClass(value, validValues);
  static String isinInvalid(String value) => DomainStrings.current.investmentIsinInvalid(value);
  static String get amountNegative => DomainStrings.current.investmentAmountNegative;
  static String amountMissing(String name) => DomainStrings.current.investmentAmountMissing(name);
  static String get amountsEmpty => DomainStrings.current.investmentAmountsEmpty;
  static String get amountsDuplicate => DomainStrings.current.investmentAmountsDuplicate;
  static String monthInFuture(String month) => DomainStrings.current.investmentMonthInFuture(month);
  static String monthBeforeStart(String month, String start) =>
      DomainStrings.current.investmentMonthBeforeStart(month, start);
  static String get monthLocked => DomainStrings.current.investmentMonthLocked;
  static String get sellNotAvailable => DomainStrings.current.investmentSellNotAvailable;
  static String get sellAmountNotPositive => DomainStrings.current.investmentSellAmountNotPositive;
  static String get sellNothingOwned => DomainStrings.current.investmentSellNothingOwned;
  static String get sellTooMuch => DomainStrings.current.investmentSellTooMuch;
  static String get sellLaterAmounts => DomainStrings.current.investmentSellLaterAmounts;
  static String get cashName => DomainStrings.current.investmentCashName;
  static String cashNameOf(String account) => DomainStrings.current.investmentCashNameOf(account);
  static String get adjustmentPayee => DomainStrings.current.investmentAdjustmentPayee;
  static String get balancesOutdated => DomainStrings.current.investmentBalancesOutdated;
  static String get adjustmentCalculated => DomainStrings.current.investmentAdjustmentCalculated;
  static String get targetDuplicate => DomainStrings.current.investmentTargetDuplicate;
  static String get targetOutOfRange => DomainStrings.current.investmentTargetOutOfRange;
  static String targetTotal(int total) => DomainStrings.current.investmentTargetTotal(total);
  static String get targetMissing => DomainStrings.current.investmentTargetMissing;
  static String get splitAmountNotPositive => DomainStrings.current.investmentSplitAmountNotPositive;
  static String riskSummary(int low, int medium, int high) =>
      DomainStrings.current.investmentRiskSummary(low, medium, high);
  static String safetyCushion(int months, int tenths) => DomainStrings.current.investmentSafetyCushion(months, tenths);
  static String cushionBasis(int months) => DomainStrings.current.investmentCushionBasis(months);
  static String monthlyReminder(String month, int updated, int total) =>
      DomainStrings.current.investmentMonthlyReminder(month, updated, total);
  static String lockedMonth(String account, String month, String balance, String holdings) =>
      DomainStrings.current.investmentLockedMonth(account, month, balance, holdings);
  static String depositLeft(String amount) => DomainStrings.current.investmentDepositLeft(amount);
  static String depositOver(String amount) => DomainStrings.current.investmentDepositOver(amount);
  static String get depositOwnerNeeded => DomainStrings.current.investmentDepositOwnerNeeded;
  static String get priorDepositsNeeded => DomainStrings.current.investmentPriorDepositsNeeded;
  static String get fiveYearsReached => DomainStrings.current.investmentFiveYearsReached;
  static String fiveYearsIn(int months) => DomainStrings.current.investmentFiveYearsIn(months);
  static Map<String, String> get riskLevels => DomainStrings.current.investmentRiskLevels;
  static Map<String, String> get riskExplanations => DomainStrings.current.investmentRiskExplanations;
}

// ---------------------------------------------------------------------------
// Reconciliation strings
// ---------------------------------------------------------------------------

class ReconciliationStrings {
  static String get adjustmentPayee => DomainStrings.current.reconciliationAdjustmentPayee;
}

// ---------------------------------------------------------------------------
// Plan strings
// ---------------------------------------------------------------------------

class PlanStrings {
  static String get amountNegative => DomainStrings.current.planAmountNegative;
  static String get systemEnvelope => DomainStrings.current.planSystemEnvelope;
  static String get lineNotFound => DomainStrings.current.planLineNotFound;
}

// ---------------------------------------------------------------------------
// Date strings
// ---------------------------------------------------------------------------

class DateStrings {
  static String dateOf(int ms) => DomainStrings.current.dateOf(ms);
  static String monthOf(BudgetMonth month) => DomainStrings.current.dateMonthOf(month);
  static String invalidDate(String value) => DomainStrings.current.dateInvalid(value);
  static String invalidBudgetMonth(String value) => DomainStrings.current.dateInvalidBudgetMonth(value);
  static String invalidYear(String value) => DomainStrings.current.dateInvalidYear(value);
}

// ---------------------------------------------------------------------------
// Money strings
// ---------------------------------------------------------------------------

class MoneyStrings {
  static String invalidAmount(String value) => DomainStrings.current.moneyInvalidAmount(value);
}

// ---------------------------------------------------------------------------
// History strings
// ---------------------------------------------------------------------------

class HistoryStrings {
  static const empty = '—';
  static String get yes => DomainStrings.current.historyYes;
  static String get no => DomainStrings.current.historyNo;
  static String get unknownItem => DomainStrings.current.historyUnknownItem;
  static String added(String item) => DomainStrings.current.historyAdded(item);
  static String changed(String item) => DomainStrings.current.historyChanged(item);
  static String deleted(String item) => DomainStrings.current.historyDeleted(item);
  static String restored(String item) => DomainStrings.current.historyRestored(item);
  static String withDetails(String sentence, String details) =>
      DomainStrings.current.historyWithDetails(sentence, details);
  static String field(String label, String value) => DomainStrings.current.historyField(label, value);
  static String fieldChange(String label, String before, String after) =>
      DomainStrings.current.historyFieldChange(label, before, after);
  static String account(String name) => DomainStrings.current.historyAccount(name);
  static String category(String name) => DomainStrings.current.historyCategory(name);
  static String transactionOf(String payee, String date) => DomainStrings.current.historyTransactionOf(payee, date);
  static String transactionOn(String date) => DomainStrings.current.historyTransactionOn(date);
  static String plan(String category, String month) => DomainStrings.current.historyPlan(category, month);
  static String importProfile(String account) => DomainStrings.current.historyImportProfile(account);
  static String setting(String name) => DomainStrings.current.historySetting(name);
  static String investment(String name) => DomainStrings.current.historyInvestment(name);
  static String investmentAmount(String name, String month) =>
      DomainStrings.current.historyInvestmentAmount(name, month);
  static String unknownSource(String value, List<String> validValues) =>
      DomainStrings.current.historyUnknownSource(value, validValues);
  static String unknownTable(String value, List<String> validValues) =>
      DomainStrings.current.historyUnknownTable(value, validValues);
  static String limitInvalid(int min) => DomainStrings.current.historyLimitInvalid(min);
  static String itemNotFound(String id) => DomainStrings.current.historyItemNotFound(id);
  static String itemAmbiguous(String id) => DomainStrings.current.historyItemAmbiguous(id);
  static Map<String, String> get fieldLabels => DomainStrings.current.historyFieldLabels;
  static Map<String, String> get categoryTypes => DomainStrings.current.historyCategoryTypes;
  static Map<String, String> get settingNames => DomainStrings.current.historySettingNames;
  static Map<String, String> get assetClasses => DomainStrings.current.historyAssetClasses;
  static String targetPercent(String assetClass, int percent) =>
      DomainStrings.current.historyTargetPercent(assetClass, percent);
  static Map<String, String> get accountTypes => DomainStrings.current.historyAccountTypes;
}

// ---------------------------------------------------------------------------
// Storage strings
// ---------------------------------------------------------------------------

class StorageStrings {
  static String get writeFailed => DomainStrings.current.storageWriteFailed;
}

// ---------------------------------------------------------------------------
// Login strings
// ---------------------------------------------------------------------------

class LoginStrings {
  static String get passwordWrong => DomainStrings.current.loginPasswordWrong;
  static String get recoveryCodeWrong => DomainStrings.current.loginRecoveryCodeWrong;
  static String get tokenInvalid => DomainStrings.current.loginTokenInvalid;
}

// ---------------------------------------------------------------------------
// Key file strings
// ---------------------------------------------------------------------------

class VaultStrings {
  static String get nameRequired => DomainStrings.current.vaultNameRequired;
  static String passwordTooShort(int minLength) => DomainStrings.current.vaultPasswordTooShort(minLength);
  static String passwordTooLong(int maxLength) => DomainStrings.current.vaultPasswordTooLong(maxLength);
  static String get passwordMismatch => DomainStrings.current.vaultPasswordMismatch;
  static String get exists => DomainStrings.current.vaultExists;
  static String get missing => DomainStrings.current.vaultMissing;
  static String get fileUnreadable => DomainStrings.current.vaultFileUnreadable;
  static String get fileWriteFailed => DomainStrings.current.vaultFileWriteFailed;
  static String get locked => DomainStrings.current.vaultLocked;
  static String get databaseOpenFailed => DomainStrings.current.databaseOpenFailed;
  static String get databaseInUse => DomainStrings.current.databaseInUse;
  static String get dataExists => DomainStrings.current.vaultDataExists;
  static String get recoveryOtherData => DomainStrings.current.vaultRecoveryOtherData;
  static String get databaseNewer => DomainStrings.current.databaseNewer;
  static String get databaseOld => DomainStrings.current.databaseOld;
  static String get noSharedKeys => DomainStrings.current.vaultNoSharedKeys;
  static String get dataOtherKey => DomainStrings.current.vaultDataOtherKey;
  static String get databaseEncryptFailed => DomainStrings.current.databaseEncryptFailed;
}

// ---------------------------------------------------------------------------
// Agent token strings
// ---------------------------------------------------------------------------

class AgentTokenStrings {
  static String get nameRequired => DomainStrings.current.agentTokenNameRequired;
  static String get notFound => DomainStrings.current.agentTokenNotFound;
}

// ---------------------------------------------------------------------------
// WebDAV account strings
// ---------------------------------------------------------------------------

class WebDavStrings {
  static String get urlInvalid => DomainStrings.current.webDavUrlInvalid;
  static String get loginFailed => DomainStrings.current.webDavLoginFailed;
  static String get requestFailed => DomainStrings.current.webDavRequestFailed;
  static String get unreachable => DomainStrings.current.webDavUnreachable;
  static String get checkBeforeWrite => DomainStrings.current.webDavCheckBeforeWrite;
  static String get certificateUntrusted => DomainStrings.current.webDavCertificateUntrusted;
}

// ---------------------------------------------------------------------------
// Sync strings
// ---------------------------------------------------------------------------

class SyncStrings {
  static String get noAccount => DomainStrings.current.syncNoAccount;
  static String get forked => DomainStrings.current.syncForked;
  static String get damaged => DomainStrings.current.syncDamaged;
  static String get cancelled => DomainStrings.current.syncCancelled;
  static String get movedDevice => DomainStrings.current.syncMovedDevice;
  static String get updateNeeded => DomainStrings.current.syncUpdateNeeded;
  static String get restored => DomainStrings.current.syncRestored;
  static String get otherKey => DomainStrings.current.syncOtherKey;
}

// ---------------------------------------------------------------------------
// Import strings
// ---------------------------------------------------------------------------

class ImportStrings {
  static String get profileNotFound => DomainStrings.current.importProfileNotFound;
  static String get delimiterInvalid => DomainStrings.current.importDelimiterInvalid;
  static String get skipLinesInvalid => DomainStrings.current.importSkipLinesInvalid;
  static String get columnInvalid => DomainStrings.current.importColumnInvalid;
  static String get fileUnreadable => DomainStrings.current.importFileUnreadable;
  static String get amountZero => DomainStrings.current.importAmountZero;
  static String get noMatch => DomainStrings.current.importNoMatch;
  static String get transactionNotLinkable => DomainStrings.current.importTransactionNotLinkable;
  static String encodingInvalid(String value, List<String> validValues) =>
      DomainStrings.current.importEncodingInvalid(value, validValues);
  static String decimalSeparatorInvalid(String value, List<String> validValues) =>
      DomainStrings.current.importDecimalSeparatorInvalid(value, validValues);
  static String dateFormatInvalid(String value) => DomainStrings.current.importDateFormatInvalid(value);
  static String lineDateInvalid(String value) => DomainStrings.current.importLineDateInvalid(value);
  static String lineAmountInvalid(String value) => DomainStrings.current.importLineAmountInvalid(value);
  static String lineMissingColumn(int column) => DomainStrings.current.importLineMissingColumn(column);
  static String get noLineReadableGeneric => DomainStrings.current.importNoLineReadableGeneric;
  static String noLineDate(String value, String format) => DomainStrings.current.importNoLineDate(value, format);
  static String noLineAmount(String value, String decimalSeparator) =>
      DomainStrings.current.importNoLineAmount(value, decimalSeparator);
  static String noLineColumn(String column) => DomainStrings.current.importNoLineColumn(column);
  static String stagedNotFound(String id) => DomainStrings.current.importStagedNotFound(id);
  static String stagedAmbiguous(String id) => DomainStrings.current.importStagedAmbiguous(id);
}

// ---------------------------------------------------------------------------
// Settings strings
// ---------------------------------------------------------------------------

class SettingsStrings {
  static String autoLogoffRange(String value, int min, int max) =>
      DomainStrings.current.settingsAutoLogoffRange(value, min, max);
}

// ---------------------------------------------------------------------------
// AI strings
// ---------------------------------------------------------------------------

class AiStrings {
  static String get modelsDownloadFailed => DomainStrings.current.aiModelsDownloadFailed;
  static String apiKeyRequired(String provider) => DomainStrings.current.aiApiKeyRequired(provider);
  static String modelNotFound(String id) => DomainStrings.current.aiModelNotFound(id);
  static String get questionRequired => DomainStrings.current.aiQuestionRequired;
  static String apiKeyMissing(String provider) => DomainStrings.current.aiApiKeyMissing(provider);
  static String get modelMissing => DomainStrings.current.aiModelMissing;
  static String apiKeyRefused(String provider) => DomainStrings.current.aiApiKeyRefused(provider);
  static String get chatFailed => DomainStrings.current.aiChatFailed;
  static String get tooManyLookups => DomainStrings.current.aiTooManyLookups;
  static String get chatTimeout => DomainStrings.current.aiChatTimeout;
  static String get chatCancelled => DomainStrings.current.aiChatCancelled;
  static String providerUnknown(String value, List<String> validValues) =>
      DomainStrings.current.aiProviderUnknown(value, validValues);
  static String limitUnknown(String value, List<String> validValues) =>
      DomainStrings.current.aiLimitUnknown(value, validValues);
  static String limitRange(String value, int min, int max) => DomainStrings.current.aiLimitRange(value, min, max);
}
