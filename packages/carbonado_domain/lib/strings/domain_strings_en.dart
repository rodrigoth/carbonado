import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/strings/demo_text.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';

// ---------------------------------------------------------------------------
// English domain strings
// ---------------------------------------------------------------------------

class DomainStringsEn implements DomainStrings {
  const DomainStringsEn();

  // ---------------------------------------------------------------------------
  // Category
  // ---------------------------------------------------------------------------

  @override
  String get categoryNameEmpty => 'The category name cannot be empty.';

  @override
  String get categoryNotFound => 'The category does not exist.';

  @override
  String get categoryInUse => 'The category is used by transactions or plans and cannot be deleted.';

  @override
  String get categoryArchived => 'The category is archived. Restore it to use it again.';

  @override
  String get categorySystemLocked => 'The System Envelope cannot be changed or deleted.';

  @override
  String categoryNameTooLong(int maxLength) => 'The category name can have up to $maxLength characters.';

  @override
  String categoryNoteTooLong(int maxLength) => 'The category note can have up to $maxLength characters.';

  @override
  String categoryUnknownType(String value, List<String> validValues) =>
      'Category type "$value" is not one of ${validValues.join(', ')}.';

  // ---------------------------------------------------------------------------
  // Account
  // ---------------------------------------------------------------------------

  @override
  String get accountNameEmpty => 'The account name cannot be empty.';

  @override
  String get accountNotFound => 'The account does not exist.';

  @override
  String get accountInUse => 'The account has transactions and cannot be deleted.';

  @override
  String get accountArchived => 'The account is archived. Restore it to use it again.';

  @override
  String get accountArchiveBalanceNotZero => 'Only an account with a balance of 0 can be archived.';

  @override
  String get accountArchiveStagedRows => 'The account has imported transactions to review. Post or discard them first.';

  @override
  String get accountArchivedBalanceLocked => 'This changes the balance of an archived account. Restore the account first.';

  @override
  String get accountNameDuplicate => 'An active or archived account with this name already exists in this account type.';

  @override
  String get accountPerformanceInvestmentsOnly => 'Performance is available only for investments.';

  @override
  String accountClosingDayInvalid(int min, int max) => 'The closing day must be between $min and $max.';

  @override
  String accountNameTooLong(int maxLength) => 'The account name can have up to $maxLength characters.';

  @override
  String accountNoteTooLong(int maxLength) => 'The account note can have up to $maxLength characters.';

  // ---------------------------------------------------------------------------
  // Asset class
  // ---------------------------------------------------------------------------

  @override
  String get assetUnclassified => 'Unclassified';

  @override
  String get assetInvestmentsOnly => 'Only investments have asset classes.';

  @override
  String get assetAmountNegative => 'The amount of an asset class cannot be negative.';

  @override
  String get assetTotalZero => 'The total of the asset classes must be above zero.';

  @override
  String assetClassName(AssetClass assetClass) => switch (assetClass) {
    AssetClass.stocks => 'Stocks',
    AssetClass.bonds => 'Bonds',
    AssetClass.realEstate => 'Real estate',
    AssetClass.crypto => 'Crypto',
    AssetClass.guaranteedFunds => 'Guaranteed funds',
    AssetClass.savings => 'Savings accounts',
    AssetClass.cash => 'Cash',
    AssetClass.other => 'Other',
  };

  @override
  String assetUnknownClass(String value, List<String> validValues) =>
      'Asset class "$value" is not one of ${validValues.join(', ')}.';

  @override
  String assetDuplicateClass(String name) => 'The asset class $name is given more than once.';

  @override
  String assetTotalMismatch(String total, String balance) =>
      'The asset classes total $total, but the balance of the account is $balance.';

  // ---------------------------------------------------------------------------
  // Transaction
  // ---------------------------------------------------------------------------

  @override
  String get transactionNotFound => 'The transaction does not exist.';

  @override
  String get transactionAmountZero => 'The amount cannot be zero.';

  @override
  String get transactionTransferAmountNotPositive => 'The transfer amount must be greater than zero.';

  @override
  String get transactionSameAccount => 'A transfer needs two different accounts.';

  @override
  String get transactionCategoryRequired => 'This transaction needs a category.';

  @override
  String get transactionCategoryNotAllowed => 'This transaction cannot have a category.';

  @override
  String get transactionLocked =>
      'The transaction is reconciled. Unlock it before changing the amount or date, or deleting it.';

  @override
  String transactionBackdated(String account, String date) =>
      'Warning: this date is on or before the last reconciliation of $account on $date.';

  // ---------------------------------------------------------------------------
  // Reconciliation
  // ---------------------------------------------------------------------------

  @override
  String get reconciliationAdjustmentPayee => 'Reconciliation Adjustment';

  // ---------------------------------------------------------------------------
  // Plan
  // ---------------------------------------------------------------------------

  @override
  String get planAmountNegative => 'The planned amount cannot be negative.';

  @override
  String get planSystemEnvelope => 'The System Envelope cannot be planned.';

  @override
  String get planLineNotFound => 'The category or off-budget account does not exist.';

  // ---------------------------------------------------------------------------
  // Date
  // ---------------------------------------------------------------------------

  @override
  String dateInvalid(String value) => 'Invalid date "$value". Use YYYY-MM-DD.';

  @override
  String dateInvalidBudgetMonth(String value) => 'Invalid budget month "$value". Use YYYY-MM.';

  @override
  String dateInvalidYear(String value) => 'Invalid year "$value". Use YYYY.';

  // ---------------------------------------------------------------------------
  // Money
  // ---------------------------------------------------------------------------

  @override
  String moneyInvalidAmount(String value) => 'Invalid amount "$value". Use a number like 12.50 or -12.50.';

  // ---------------------------------------------------------------------------
  // History
  // ---------------------------------------------------------------------------

  @override
  String get historyYes => 'yes';

  @override
  String get historyNo => 'no';

  @override
  String get historyUnknownItem => 'item';


  @override
  String historyAdded(String item) => 'Added $item';

  @override
  String historyChanged(String item) => 'Changed $item';

  @override
  String historyDeleted(String item) => 'Deleted $item';

  @override
  String historyRestored(String item) => 'Restored $item';

  @override
  String historyWithDetails(String sentence, String details) => '$sentence: $details';

  @override
  String historyField(String label, String value) => '$label: $value';

  @override
  String historyFieldChange(String label, String before, String after) => '$label: $before → $after';

  @override
  String historyAccount(String name) => 'account "$name"';

  @override
  String historyCategory(String name) => 'category "$name"';

  @override
  String historyTransactionOf(String payee, String date) => 'transaction "$payee" of $date';

  @override
  String historyTransactionOn(String date) => 'transaction of $date';

  @override
  String historyPlan(String category, String month) => 'plan of "$category" for $month';

  @override
  String historyImportProfile(String account) => 'import settings of "$account"';

  @override
  String historySetting(String name) => 'setting "$name"';

  @override
  String historyUnknownSource(String value, List<String> validValues) =>
      'Source "$value" is not one of ${validValues.join(', ')}.';

  @override
  String historyUnknownTable(String value, List<String> validValues) =>
      'Table "$value" is not one of ${validValues.join(', ')}.';

  @override
  String historyLimitInvalid(int min) => 'The limit must be at least $min.';

  @override
  String historyItemNotFound(String id) => 'No change history for "$id".';

  @override
  String historyItemAmbiguous(String id) => '"$id" matches more than one item. Type more characters.';

  @override
  String get historyNothingToDiscard => 'There are no changes since you logged in.';

  @override
  String historyNotDiscardable(int change) =>
      'Change $change is not in the list of changes that are not synced.';

  // ---------------------------------------------------------------------------
  // Storage
  // ---------------------------------------------------------------------------

  @override
  String get storageWriteFailed => 'The change could not be saved. See the log for details.';

  // ---------------------------------------------------------------------------
  // Backup
  // ---------------------------------------------------------------------------

  @override
  String get backupSaveFailed => 'The backup could not be saved. Choose another folder or see the log for details.';

  @override
  String get backupDataExists => 'This device already has data. Restore the backup on a device without data.';

  @override
  String get backupReadFailed => 'The backup file could not be read. See the log for details.';

  @override
  String get backupFileInvalid => 'This file is damaged, is not a backup, or was made by a newer version of Carbonado.';

  @override
  String get backupSecretWrong => 'The password or the recovery code is not correct.';

  @override
  String get backupFileMissing => 'There is no backup yet, or its file is missing. Save a new one.';

  @override
  String get backupVerifyFailed => 'The backup is damaged or belongs to other data. Save a new one.';

  // ---------------------------------------------------------------------------
  // Login
  // ---------------------------------------------------------------------------

  @override
  String get loginPasswordWrong => 'The password is not correct.';

  @override
  String get loginRecoveryCodeWrong => 'The recovery code is not correct.';

  @override
  String get loginTokenInvalid => 'The agent token is not valid.';

  // ---------------------------------------------------------------------------
  // Key file
  // ---------------------------------------------------------------------------

  @override
  String get vaultNameRequired => 'Enter your name.';

  @override
  String vaultPasswordTooShort(int minLength) => 'The password needs at least $minLength characters.';

  @override
  String vaultPasswordTooLong(int maxLength) => 'The password can have at most $maxLength characters.';

  @override
  String get vaultPasswordMismatch => 'The passwords do not match.';

  @override
  String get vaultExists => 'A password is already set.';

  @override
  String get vaultMissing => 'No password is set yet.';

  @override
  String get vaultFileUnreadable => 'The key file cannot be read. See the log for details.';

  @override
  String get vaultFileWriteFailed => 'The key file could not be saved. See the log for details.';

  @override
  String get vaultLocked => 'Log in first.';

  @override
  String get databaseOpenFailed => 'Your data could not be opened. See the log for details.';

  @override
  String get databaseInUse => 'Carbonado is already open on this computer. Close it, then try again.';

  @override
  String get notInDemo => 'This is not available in the demo.';

  @override
  String demoName(DemoText text) => text.english;

  @override
  String get vaultDataExists => 'Your data is already on this computer, but its password file is missing. Use your recovery code, or join your data from WebDAV.';

  @override
  String get vaultRecoveryOtherData => 'This recovery code does not open the data on this computer. Use the recovery code you saved for this data.';

  @override
  String get databaseNewer => 'Your data was created by a newer version of Carbonado. Update the app to open it.';

  @override
  String get databaseOld => 'Your data is from Carbonado 1.x, which this version cannot open. Back up the data folder, delete app.db and keys, and start again.';

  @override
  String get vaultNoSharedKeys => 'There is no shared data on this server. Sync your first device to it, then try again.';

  @override
  String get vaultDataOtherKey => 'The data on this device is locked with another password. Log in first, then join the server.';

  @override
  String get databaseEncryptFailed => 'Your data could not be encrypted. The original file was kept. See the log for details.';

  // ---------------------------------------------------------------------------
  // Agent token
  // ---------------------------------------------------------------------------

  @override
  String get agentTokenNameRequired => 'Enter a name for the token.';

  @override
  String get agentTokenNotFound => 'No agent token with this id.';

  // ---------------------------------------------------------------------------
  // WebDAV account
  // ---------------------------------------------------------------------------

  @override
  String get webDavUrlInvalid => 'Enter the full address, such as https://server/folder, without a user name or a password.';

  @override
  String get webDavLoginFailed => 'The server refused the user name or the app password.';

  @override
  String get webDavRequestFailed => 'The server refused the request. Check the server address.';

  @override
  String get webDavUnreachable => 'The server cannot be reached. Check the address and the network.';

  @override
  String get webDavCertificateUntrusted => 'The server certificate is not trusted, or it changed. Set up the WebDAV account again.';

  // ---------------------------------------------------------------------------
  // Sync
  // ---------------------------------------------------------------------------

  @override
  String get syncNoAccount => 'Set up the WebDAV account first.';

  @override
  String get syncForked => 'Another copy of the data on this device already sent changes. The sync stopped.';

  @override
  String get syncDamaged => 'Some changes from another device could not be read. The next sync tries again.';

  @override
  String get syncCancelled => 'Sync cancelled. The next sync continues where it stopped.';

  @override
  String get syncMovedDevice => 'This copy of the data was restored from a backup or used on another computer. It now syncs as a new device, and nothing was lost.';

  @override
  String get syncUpdateNeeded => 'Another device uses a newer version of Carbonado. Update this app to receive its changes.';

  @override
  String get syncRestored => 'The data on this device was older than what it had sent. The missing changes were downloaded.';

  @override
  String get syncOtherKey => 'This server holds data locked with another password. Join it with that password.';

  // ---------------------------------------------------------------------------
  // Import
  // ---------------------------------------------------------------------------

  @override
  String get importProfileNotFound => 'Set up the column mapping of this account first.';

  @override
  String get importDelimiterInvalid => 'The delimiter must be one character.';

  @override
  String get importSkipLinesInvalid => 'The lines to skip cannot be negative.';

  @override
  String get importAmountColumnRequired => 'Choose at least one column: amount, money out or money in.';

  @override
  String get importColumnInvalid => 'Column numbers start at 1.';

  @override
  String get importFileUnreadable => 'The file could not be read with this encoding.';

  @override
  String get importAmountZero => 'The amount is zero.';

  @override
  String get importNoMatch => 'This row has no possible match.';

  @override
  String get importTransactionNotLinkable => 'This transaction cannot be linked to this row.';

  @override
  String importEncodingInvalid(String value, List<String> validValues) =>
      'Encoding "$value" is not one of ${validValues.join(', ')}.';

  @override
  String importDecimalSeparatorInvalid(String value, List<String> validValues) =>
      'Decimal separator "$value" is not one of ${validValues.join(' ')}.';

  @override
  String importDateFormatInvalid(String value) =>
      'Date format "$value" needs a day, a month and a year, like dd/MM/yyyy.';

  @override
  String importLineDateInvalid(String value) => 'Invalid date "$value".';

  @override
  String importLineAmountInvalid(String value) => 'Invalid amount "$value".';

  @override
  String importLineMissingColumn(int column) => 'Column $column is missing.';

  @override
  String get importNoLineReadableGeneric => 'No line could be read. Check the account\'s import settings.';

  @override
  String importNoLineDate(String value, String format) =>
      'No line could be read. The date "$value" does not match the format "$format". Check the account\'s import settings.';

  @override
  String importNoLineAmount(String value, String decimalSeparator) =>
      'No line could be read. The amount "$value" cannot be read with the decimal separator "$decimalSeparator". Check the account\'s import settings.';

  @override
  String importNoLineColumn(String column) =>
      'No line could be read. Column $column is missing from the lines. Check the delimiter and the column numbers in the account\'s import settings.';

  @override
  String importStagedNotFound(String id) => 'No staged row starts with "$id".';

  @override
  String importStagedAmbiguous(String id) => '"$id" matches more than one staged row. Type more characters.';

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  @override
  String settingsLanguageUnknown(String value, List<String> validValues) =>
      'The language "$value" is not one of ${validValues.join(', ')}.';

  @override
  String settingsCurrencyUnknown(String value, List<String> validValues) =>
      'The currency "$value" is not one of ${validValues.join(', ')}.';

  @override
  String settingsAutoLogoffRange(String value, int min, int max) =>
      'The auto log off "$value" is not valid. Enter a number of minutes from $min to $max.';

  // ---------------------------------------------------------------------------
  // AI
  // ---------------------------------------------------------------------------

  @override
  String get aiAnswerLanguage => 'English';

  @override
  String get aiModelsDownloadFailed =>
      'The list of AI models could not be downloaded. Check the network and the provider URL, or type the model name.';

  @override
  String aiApiKeyRequired(String provider) => 'Enter the $provider API key.';

  @override
  String get aiModelRequired =>
      'Enter the name of the model.';

  @override
  String aiModelNotInList(String id) =>
      'The AI model "$id" is not in the list of the provider. Check its name.';

  @override
  String aiModelWithoutLookups(String id) =>
      '"$id" cannot look up your budget. Choose a model that supports function calling.';

  @override
  String get aiQuestionRequired => 'Enter a question.';

  @override
  String aiApiKeyMissing(String provider) => 'No $provider API key is saved on this device. Add one first.';

  @override
  String get aiModelMissing => 'No AI model is chosen. Choose a model first.';

  @override
  String aiApiKeyRefused(String provider) => '$provider refused the API key. Check the key and its permissions.';

  @override
  String get aiChatFailed => 'The AI model did not answer. Check the network and the chosen model, or start a new conversation.';

  @override
  String get aiTooManyLookups => 'The AI model needed too many lookups. Ask a more precise question, or raise the limits.';

  @override
  String get aiChatTimeout => 'The AI model took too long. Try again, or raise the time limit.';

  @override
  String get aiChatCancelled => 'Question cancelled.';

  @override
  String get aiProviderMissing =>
      'No AI provider is saved. Add one first.';

  @override
  String aiProviderUnknown(String name) =>
      'There is no AI provider named "$name".';

  @override
  String aiProviderNameInvalid(int maxLength) =>
      'Enter a provider name of 1 to $maxLength characters.';

  @override
  String aiProviderNameUsed(String name) =>
      'An AI provider named "$name" already exists.';

  @override
  String get aiProviderUrlInvalid =>
      'Enter the base URL of the provider, for example https://api.example.com/v1.';

  @override
  String aiPrivacy(String provider, String url) =>
      'Your questions and the budget data needed for the answers are sent to $provider ($url).\nCarbonado does not check how this provider uses or keeps your data.\nRead its privacy policy first.';

  @override
  String get aiPrivacyExposed =>
      'This address uses http://, so your data and your API key are not encrypted on the network.';

  @override
  String aiLimitUnknown(String value, List<String> validValues) =>
      'The limit "$value" is not one of ${validValues.join(', ')}.';

  @override
  String aiLimitRange(String value, int min, int max) =>
      'The limit "$value" is not valid. Enter a number from $min to $max.';

  // ---------------------------------------------------------------------------
  // History labels
  // ---------------------------------------------------------------------------

  @override
  Map<String, String> get historyFieldLabels => const {
    'name': 'name',
    'on_budget': 'on budget',
    'show_in_budget': 'show in budget',
    'initial_balance_cents': 'starting balance',
    'start_date': 'start date',
    'closing_day': 'closing day',
    'reconciled_through': 'reconciled through',
    'asset_split': 'asset classes',
    'icon_code': 'icon',
    'color_value': 'colour',
    'note': 'note',
    'delimiter': 'delimiter',
    'encoding': 'encoding',
    'skip_lines': 'lines to skip',
    'date_column': 'date column',
    'date_format': 'date format',
    'amount_column': 'amount column',
    'money_out_column': 'money out column',
    'money_in_column': 'money in column',
    'decimal_separator': 'decimal separator',
    'invert_sign': 'invert sign',
    'payee_columns': 'payee columns',
    'notes_columns': 'note columns',
    'is_recurrent': 'recurring',
    'archived': 'archived',
    'type': 'type',
    'category_id': 'category',
    'planned_cents': 'planned',
    'account_id': 'account',
    'transfer_account_id': 'transfer account',
    'payee': 'payee',
    'amount_cents': 'amount',
    'notes': 'note',
    'date_occurred': 'date',
    'is_reconciled': 'reconciled',
    'value': 'value',
  };

  @override
  Map<String, String> get historyCategoryTypes => const {
    'income': 'income',
    'debt': 'debt',
    'expense': 'expense',
    'saving': 'saving',
  };

  @override
  Map<String, String> get historySettingNames => const {
    'currency': 'currency',
    'budget_currency': 'currency',
    'import_suggestions': 'import suggestions',
  };
}
