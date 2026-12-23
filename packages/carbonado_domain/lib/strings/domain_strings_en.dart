import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/strings/domain_strings.dart';
import 'package:carbonado_domain/util/day_date.dart';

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
  String get accountNameDuplicate => 'An active account with this name already exists in this account type.';

  @override
  String accountClosingDayInvalid(int min, int max) => 'The closing day must be between $min and $max.';

  @override
  String accountNameTooLong(int maxLength) => 'The account name can have up to $maxLength characters.';

  @override
  String accountNoteTooLong(int maxLength) => 'The account note can have up to $maxLength characters.';

  @override
  String accountDetailTooLong(int maxLength) => 'The institution and the owner can have up to $maxLength characters.';

  @override
  String get accountPriorDepositsNegative => 'The earlier deposits cannot be negative.';

  @override
  String accountUnknownType(String value, List<String> validValues) =>
      'The account type "$value" is not one of ${validValues.join(', ')}.';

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
  String transactionBalanceTooLow(String account, String balance, String date) =>
      '$account had only $balance on $date. If it was worth more, update its amounts first.';

  @override
  String transactionSellFirst(String account, String cash) =>
      '$account has $cash in cash. Sell first, then make the transfer.';

  @override
  String transactionAmountsOutdated(String account) =>
      'The cash of $account is lower than this transfer. Update its amounts.';

  @override
  String transactionLaterAmounts(String account) =>
      'The amounts of $account for a later month did not change. Check them.';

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
  // Holdings
  // ---------------------------------------------------------------------------

  @override
  String get investmentNameEmpty => 'The holding name cannot be empty.';

  @override
  String investmentNameTooLong(int maxLength) => 'The holding name can have up to $maxLength characters.';

  @override
  String get investmentNameDuplicate =>
      'A holding with this name already exists in this account. It may be in the sold holdings.';

  @override
  String get investmentNotFound => 'The holding does not exist in this account.';

  @override
  String get investmentAccountOnBudget => 'Only accounts of the Investments group can have holdings.';

  @override
  String investmentUnknownAssetClass(String value, List<String> validValues) =>
      'The asset class "$value" is not one of ${validValues.join(', ')}.';

  @override
  String investmentIsinInvalid(String value) =>
      'The ISIN "$value" is not valid. It has 12 characters, for example FR0000120271.';

  @override
  String get investmentAmountsDuplicate => 'The same holding is given more than once.';

  @override
  String get investmentAmountNegative => 'The amount of a holding cannot be negative.';

  @override
  String investmentAmountMissing(String name) => 'Enter an amount for "$name", like 1200.50.';

  @override
  String get investmentAmountsEmpty => 'Enter the amount of at least one holding.';

  @override
  String investmentMonthInFuture(String month) => '$month has not started yet.';

  @override
  String investmentMonthBeforeStart(String month, String start) =>
      '$month is before the start of the account in $start.';

  @override
  String get investmentMonthLocked => 'A balance adjustment that would change is reconciled. Unlock it first.';

  @override
  String get investmentSellNotAvailable =>
      'Selling is available for the holdings of a PEA, PEA-PME or CTO, except cash. For the others, enter the new amounts.';

  @override
  String get investmentSellAmountNotPositive => 'The amount received must be greater than zero.';

  @override
  String get investmentSellNothingOwned => 'This holding has no amount to sell.';

  @override
  String get investmentSellTooMuch =>
      'The amount received must be less than the amount of the holding. To sell all of it, choose to sell everything.';

  @override
  String get investmentSellLaterAmounts =>
      'Later amounts are already entered for this holding or the cash. Sell in the latest month, or correct the amounts by hand.';

  @override
  String investmentCashNameOf(String account) => 'Cash $account';

  @override
  String get investmentCashName => 'Cash';

  @override
  String get investmentBalancesOutdated => 'The balances of your investments may be out of date.';

  @override
  String get investmentAdjustmentCalculated =>
      'This line is calculated from your holdings. Change their amounts instead.';

  @override
  String get investmentAdjustmentPayee => 'Holdings adjustment';

  @override
  String get investmentTargetDuplicate => 'The same asset class is given more than once.';

  @override
  String get investmentTargetOutOfRange => 'A target percentage must be between 0 and 100.';

  @override
  String investmentTargetTotal(int total) => 'The target must total 100%. It totals $total%.';

  @override
  String get investmentTargetMissing => 'Set a target first.';

  @override
  String get investmentSplitAmountNotPositive => 'The amount to invest must be greater than zero.';

  @override
  String investmentRiskSummary(int low, int medium, int high) =>
      '$low% of your investments are low risk, $medium% are medium risk and $high% are high risk.';

  @override
  String investmentSafetyCushion(int months, int tenths) =>
      'Your livrets cover $months.$tenths months of expenses and loan payments.';

  @override
  String investmentCushionBasis(int months) => 'Based on ${months == 1 ? '1 month' : '$months months'}.';

  @override
  String investmentMonthlyReminder(String month, int updated, int total) =>
      '$month: $updated of $total ${total == 1 ? 'account' : 'accounts'} updated.';

  @override
  String investmentLockedMonth(String account, String month, String balance, String holdings) =>
      '$account, $month is locked: the balance is $balance, but the holdings total $holdings.';

  @override
  String investmentDepositLeft(String amount) => '$amount left';

  @override
  String investmentDepositOver(String amount) => '$amount over the limit';

  @override
  String get investmentDepositOwnerNeeded =>
      'Add the owner of each PEA and PEA-PME to check the shared limits.';

  @override
  String get investmentPriorDepositsNeeded =>
      'Add the deposits made before Carbonado to each PEA and PEA-PME, or 0 if there are none.';

  @override
  String get investmentFiveYearsReached => 'reached';

  @override
  String investmentFiveYearsIn(int months) => 'in ${months == 1 ? '1 month' : '$months months'}';

  @override
  Map<String, String> get investmentRiskLevels => const {
    'veryLow': 'very low',
    'low': 'low',
    'medium': 'medium',
    'high': 'high',
    'veryHigh': 'very high',
  };

  @override
  Map<String, String> get investmentRiskExplanations => const {
    'crypto': 'Can lose most of its value, very quickly.',
    'equities': 'Can fall by half in a bad period. For money not needed for many years.',
    'realEstate': 'The value can fall, and selling can take time.',
    'bonds': 'Usually moves less than equities, but can lose value.',
    'fondsEuros': 'Capital guaranteed by the insurer. Depending on the contract, fees can reduce it a little.',
    'cash': 'The amount does not go down, but rising prices reduce its value. Withdrawals depend on the account.',
  };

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
  String dateOf(int ms) => DayDate.format(ms);

  @override
  String dateMonthOf(BudgetMonth month) => '$month';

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
  String historyInvestment(String name) => 'holding "$name"';

  @override
  String historyInvestmentAmount(String name, String month) => 'amount of "$name" for $month';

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

  // ---------------------------------------------------------------------------
  // Storage
  // ---------------------------------------------------------------------------

  @override
  String get storageWriteFailed => 'The change could not be saved. See the log for details.';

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
  String get webDavUrlInvalid => 'Enter a server address that starts with https:// or http://.';

  @override
  String get webDavLoginFailed => 'The server refused the user name or the app password.';

  @override
  String get webDavRequestFailed => 'The server refused the request. Check the server address.';

  @override
  String get webDavUnreachable => 'The server cannot be reached. Check the address and the network.';

  @override
  String get webDavCheckBeforeWrite => 'This server replaces files that should be kept. Carbonado checks the server before each upload instead.';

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
  String settingsAutoLogoffRange(String value, int min, int max) =>
      'The auto log off "$value" is not valid. Enter a number of minutes from $min to $max.';

  // ---------------------------------------------------------------------------
  // AI
  // ---------------------------------------------------------------------------

  @override
  String get aiModelsDownloadFailed => 'The list of AI models could not be downloaded. Check the network and try again.';

  @override
  String aiApiKeyRequired(String provider) => 'Enter the $provider API key.';

  @override
  String aiModelNotFound(String id) => 'The AI model "$id" is not in the list. Choose a model from the list.';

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
  String aiProviderUnknown(String value, List<String> validValues) =>
      'The AI provider "$value" is not one of ${validValues.join(', ')}.';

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
    'icon_code': 'icon',
    'color_value': 'colour',
    'note': 'note',
    'delimiter': 'delimiter',
    'encoding': 'encoding',
    'skip_lines': 'lines to skip',
    'date_column': 'date column',
    'date_format': 'date format',
    'amount_column': 'amount column',
    'decimal_separator': 'decimal separator',
    'invert_sign': 'invert sign',
    'payee_columns': 'payee columns',
    'notes_columns': 'note columns',
    'is_recurrent': 'recurring',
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
    'account_type': 'account type',
    'opening_date': 'opening date',
    'prior_deposits_cents': 'earlier deposits',
    'institution': 'institution',
    'owner': 'owner',
    'investment_id': 'holding',
    'asset_class': 'asset class',
    'isin': 'ISIN',
  };

  @override
  Map<String, String> get historyCategoryTypes => const {
    'income': 'income',
    'debt': 'debt',
    'expense': 'expense',
    'saving': 'saving',
  };

  @override
  Map<String, String> get historySettingNames => const {'currency': 'currency', 'allocation_target': 'target allocation'};

  @override
  Map<String, String> get historyAssetClasses => const {
    'crypto': 'crypto',
    'equities': 'equities',
    'realEstate': 'real estate',
    'bonds': 'bonds',
    'fondsEuros': 'fonds euros',
    'cash': 'cash',
  };

  @override
  String historyTargetPercent(String assetClass, int percent) => '$assetClass $percent%';

  @override
  Map<String, String> get historyAccountTypes => const {
    'pea': 'PEA',
    'peaPme': 'PEA-PME',
    'cto': 'CTO',
    'assuranceVie': 'assurance-vie',
    'livret': 'livret',
    'scpi': 'SCPI',
    'other': 'other',
  };
}
