import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/dto/asset_split.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';
import 'package:carbonado_domain/util/money.dart';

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
  static String get archived => DomainStrings.current.categoryArchived;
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
  static String get archived => DomainStrings.current.accountArchived;
  static String get archiveBalanceNotZero => DomainStrings.current.accountArchiveBalanceNotZero;
  static String get archiveStagedRows => DomainStrings.current.accountArchiveStagedRows;
  static String get archivedBalanceLocked => DomainStrings.current.accountArchivedBalanceLocked;
  static String get nameDuplicate => DomainStrings.current.accountNameDuplicate;
  static String get performanceInvestmentsOnly => DomainStrings.current.accountPerformanceInvestmentsOnly;
  static String closingDayInvalid(int min, int max) => DomainStrings.current.accountClosingDayInvalid(min, max);
  static String nameTooLong(int maxLength) => DomainStrings.current.accountNameTooLong(maxLength);
  static String noteTooLong(int maxLength) => DomainStrings.current.accountNoteTooLong(maxLength);
}

// ---------------------------------------------------------------------------
// Asset class strings
// ---------------------------------------------------------------------------

class AssetStrings {
  static const String _listSeparator = ', ';

  static String get unclassified => DomainStrings.current.assetUnclassified;
  static String get investmentsOnly => DomainStrings.current.assetInvestmentsOnly;
  static String get amountNegative => DomainStrings.current.assetAmountNegative;
  static String get totalZero => DomainStrings.current.assetTotalZero;
  static String nameOf(AssetClass? assetClass) =>
      assetClass == null ? unclassified : DomainStrings.current.assetClassName(assetClass);
  static String unknownClass(String value, List<String> validValues) =>
      DomainStrings.current.assetUnknownClass(value, validValues);
  static String duplicateClass(AssetClass assetClass) =>
      DomainStrings.current.assetDuplicateClass(nameOf(assetClass));
  static String totalMismatch(String total, String balance) =>
      DomainStrings.current.assetTotalMismatch(total, balance);
  static String describe(List<AssetAmount> amounts) => switch (amounts) {
    [final amount] => nameOf(amount.assetClass),
    _ => [
      for (final amount in amounts) '${nameOf(amount.assetClass)} ${Money.formatCurrency(amount.cents)}',
    ].join(_listSeparator),
  };
}

// ---------------------------------------------------------------------------
// Transaction strings
// ---------------------------------------------------------------------------

class TransactionStrings {
  static String get notFound => DomainStrings.current.transactionNotFound;
  static String get amountZero => DomainStrings.current.transactionAmountZero;
  static String get transferAmountNotPositive => DomainStrings.current.transactionTransferAmountNotPositive;
  static String get sameAccount => DomainStrings.current.transactionSameAccount;
  static String get categoryRequired => DomainStrings.current.transactionCategoryRequired;
  static String get categoryNotAllowed => DomainStrings.current.transactionCategoryNotAllowed;
  static String get locked => DomainStrings.current.transactionLocked;
  static String backdated(String account, String date) => DomainStrings.current.transactionBackdated(account, date);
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
  static String unknownSource(String value, List<String> validValues) =>
      DomainStrings.current.historyUnknownSource(value, validValues);
  static String unknownTable(String value, List<String> validValues) =>
      DomainStrings.current.historyUnknownTable(value, validValues);
  static String limitInvalid(int min) => DomainStrings.current.historyLimitInvalid(min);
  static String itemNotFound(String id) => DomainStrings.current.historyItemNotFound(id);
  static String itemAmbiguous(String id) => DomainStrings.current.historyItemAmbiguous(id);
  static String get nothingToDiscard => DomainStrings.current.historyNothingToDiscard;
  static String notDiscardable(int change) => DomainStrings.current.historyNotDiscardable(change);
  static Map<String, String> get fieldLabels => DomainStrings.current.historyFieldLabels;
  static Map<String, String> get categoryTypes => DomainStrings.current.historyCategoryTypes;
  static Map<String, String> get settingNames => DomainStrings.current.historySettingNames;
}

// ---------------------------------------------------------------------------
// Storage strings
// ---------------------------------------------------------------------------

class StorageStrings {
  static String get writeFailed => DomainStrings.current.storageWriteFailed;
}

// ---------------------------------------------------------------------------
// Backup strings
// ---------------------------------------------------------------------------

class BackupStrings {
  static String get saveFailed => DomainStrings.current.backupSaveFailed;
  static String get dataExists => DomainStrings.current.backupDataExists;
  static String get readFailed => DomainStrings.current.backupReadFailed;
  static String get fileInvalid => DomainStrings.current.backupFileInvalid;
  static String get secretWrong => DomainStrings.current.backupSecretWrong;
  static String get fileMissing => DomainStrings.current.backupFileMissing;
  static String get verifyFailed => DomainStrings.current.backupVerifyFailed;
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
  static String get notInDemo => DomainStrings.current.notInDemo;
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
  static String get amountColumnRequired => DomainStrings.current.importAmountColumnRequired;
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
  static String currencyUnknown(String value, List<String> validValues) =>
      DomainStrings.current.settingsCurrencyUnknown(value, validValues);
  static String languageUnknown(String value, List<String> validValues) =>
      DomainStrings.current.settingsLanguageUnknown(value, validValues);
  static String autoLogoffRange(String value, int min, int max) =>
      DomainStrings.current.settingsAutoLogoffRange(value, min, max);
}

// ---------------------------------------------------------------------------
// AI strings
// ---------------------------------------------------------------------------

class AiStrings {
  static String get answerLanguage => DomainStrings.current.aiAnswerLanguage;
  static String get modelsDownloadFailed => DomainStrings.current.aiModelsDownloadFailed;
  static String apiKeyRequired(String provider) => DomainStrings.current.aiApiKeyRequired(provider);
  static String get modelRequired => DomainStrings.current.aiModelRequired;
  static String modelNotInList(String id) => DomainStrings.current.aiModelNotInList(id);
  static String modelWithoutLookups(String id) => DomainStrings.current.aiModelWithoutLookups(id);
  static String get questionRequired => DomainStrings.current.aiQuestionRequired;
  static String apiKeyMissing(String provider) => DomainStrings.current.aiApiKeyMissing(provider);
  static String get modelMissing => DomainStrings.current.aiModelMissing;
  static String apiKeyRefused(String provider) => DomainStrings.current.aiApiKeyRefused(provider);
  static String get chatFailed => DomainStrings.current.aiChatFailed;
  static String get tooManyLookups => DomainStrings.current.aiTooManyLookups;
  static String get chatTimeout => DomainStrings.current.aiChatTimeout;
  static String get chatCancelled => DomainStrings.current.aiChatCancelled;
  static String get providerMissing => DomainStrings.current.aiProviderMissing;
  static String providerUnknown(String name) => DomainStrings.current.aiProviderUnknown(name);
  static String providerNameInvalid(int maxLength) => DomainStrings.current.aiProviderNameInvalid(maxLength);
  static String providerNameUsed(String name) => DomainStrings.current.aiProviderNameUsed(name);
  static String get providerUrlInvalid => DomainStrings.current.aiProviderUrlInvalid;
  static String privacy(AiProvider provider) => [
    DomainStrings.current.aiPrivacy(provider.name, provider.url),
    if (provider.isExposed) DomainStrings.current.aiPrivacyExposed,
  ].join('\n');
  static String limitUnknown(String value, List<String> validValues) =>
      DomainStrings.current.aiLimitUnknown(value, validValues);
  static String limitRange(String value, int min, int max) => DomainStrings.current.aiLimitRange(value, min, max);
}
