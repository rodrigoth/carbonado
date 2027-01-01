import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/command/command_path.dart';

// ---------------------------------------------------------------------------
// CLI strings
// ---------------------------------------------------------------------------

class CliStrings {
  // ---------------------------------------------------------------------------
  // Run messages
  // ---------------------------------------------------------------------------

  static const cancelled = 'Cancelled.';
  static const commandFailed = 'The command failed. See the log for details.';
  static const invalidArguments = 'Invalid arguments.';
  static const noConfigOpen = 'Open or create a config first.';

  static String commandNotFound(CommandPath path) => 'No command at $path.';

  static String isDirectory(CommandPath path) => '$path is a directory. Use ls to list it.';

  static String fileNotFound(String path) => 'File not found: $path';
  static String fileOperationFailed(String operation, String path) => 'Could not $operation $path.';

  // ---------------------------------------------------------------------------
  // Session
  // ---------------------------------------------------------------------------

  static const loggedOut = 'Logged out.';
  static const sessionLabel = 'Session';
  static const loginLabel = 'Login';
  static const passwordLoginLabel = 'password';
  static const agentLoginLabel = 'agent token';
  static const demoLoginLabel = 'demo';
  static const demoNotice = 'Demo: your changes are not saved.';
  static const loggedInLabel = 'logged in';
  static const notLoggedIn = 'not logged in';
  static const yesLabel = 'yes';

  // ---------------------------------------------------------------------------
  // Budget
  // ---------------------------------------------------------------------------

  static const columnName = 'Name';
  static const columnBudget = 'Budget';
  static const columnInitialBalance = 'Initial balance';
  static const columnBalance = 'Balance';
  static const columnStartDate = 'Start';
  static const columnClosingDay = 'Closing day';
  static const columnType = 'Type';
  static const columnRecurrent = 'Recurrent';
  static const columnArchived = 'Archived';
  static const columnId = 'Id';
  static const columnDate = 'Date';
  static const columnMonth = 'Month';
  static const columnYear = 'Year';
  static const columnPayee = 'Payee';
  static const columnCategory = 'Category';
  static const columnTransfer = 'Transfer';
  static const columnAmount = 'Amount';
  static const columnReconciled = 'Reconciled';
  static const columnPlanned = 'Planned';
  static const columnReal = 'Real';
  static const columnRemaining = 'Remaining';
  static const columnTransactions = 'Transactions';
  static const columnLastUsed = 'Last used';
  static const columnLastImported = 'Last imported';
  static const columnUnreconciled = 'Unreconciled';
  static const columnMonthlyAverage = 'Avg / month';
  static const columnYearToDate = 'Year to date';
  static const columnAccount = 'Account';
  static const columnNotes = 'Notes';
  static const columnLine = 'Line';
  static const columnError = 'Error';
  static const columnMatch = 'Match';
  static const columnSuggestion = 'Suggestion';
  static const columnOnBudget = 'Current accounts';
  static const columnOffBudget = 'Investments';
  static const columnTotal = 'Total';
  static const columnValue = 'Value';
  static const columnPutIn = 'Money put in';
  static const columnGain = 'Gain';
  static const columnAssetClass = 'Asset class';
  static const columnAssetClasses = 'Asset classes';
  static const columnShare = 'Share';
  static const columnTransfers = 'Transfers';
  static const gainPercentLabel = 'Gain percent';
  static const onBudgetLabel = 'on';
  static const offBudgetLabel = 'off';
  static const monthLabel = 'Month';
  static const carryInLabel = 'Carry in';
  static const incomeLabel = 'Income';
  static const debtLabel = 'Debt';
  static const expensesLabel = 'Expenses';
  static const savingsLabel = 'Savings';
  static const adjustmentsLabel = 'Adjustments';
  static const leftoverLabel = 'Leftover';
  static const plannedLeftoverLabel = 'Planned leftover';
  static String totalLabel(String type) => 'Total $type';
  static String accountCreated(String name) => 'Account $name created.';
  static String accountUpdated(String name) => 'Account $name updated.';
  static String accountArchived(String name) => 'Account $name archived.';
  static String accountRestored(String name) => 'Account $name restored.';
  static String accountDeleted(String name) => 'Account $name deleted.';
  static String accountNotFound(String name) => 'No account named $name.';
  static String accountAmbiguous(String name) => 'More than one account is named $name.';
  static String accountReconciled(String name, String date, int count) =>
      'Account $name reconciled through $date. Transactions locked: $count.';
  static String adjustmentAdded(String amount) => 'Adjustment added: $amount.';
  static String reconcileMismatch(String statement, String account, String difference) =>
      'The balances do not match. Statement $statement, account $account, difference $difference. '
      'Fix the transactions, or run again with --adjust true.';
  static String categoryCreated(String name) => 'Category $name created.';
  static String categoryRenamed(String from, String to) => 'Category $from renamed to $to.';
  static String categoryUpdated(String name) => 'Category $name updated.';
  static String categoryArchived(String name) => 'Category $name archived.';
  static String categoryRestored(String name) => 'Category $name restored.';
  static String categoryDeleted(String name) => 'Category $name deleted.';
  static String categoryNotFound(String name) => 'No category named $name.';
  static String categoryAmbiguous(String name) => 'More than one category is named $name.';
  static String planLineNotFound(String name) => 'No category or investment account named $name.';
  static String planLineAmbiguous(String name) => 'More than one category or investment account is named $name.';
  static const importDiscarded = 'Row discarded.';
  static String importDiscardedAll(int count) => 'Discarded $count rows.';
  static String importProfileSaved(String account) => 'Column mapping of $account saved.';
  static String importStaged(int count) => 'Staged $count new rows.';
  static String importAlreadyImportedCount(int count) => '$count already imported, marked in the list.';
  static String importRefreshedCount(int count) => '$count already in the list were updated.';
  static String importLineSkipped(int line, String reason) => 'Line $line skipped: $reason';
  static String importLinked(String transactionId) => 'Row linked to transaction $transactionId.';
  static String importPosted(String transactionId) => 'Transaction $transactionId created.';
  static String importPostedSuggested(int count) => 'Posted $count suggested rows.';
  static const importSuggestionsOff =
      'The import suggestions are off. Turn them on with settings/import-suggestions true.';
  static String importSuggestedTransfer(String account) => 'transfer: $account';
  static String importPossibleDuplicate(String date, String payee) => 'possible duplicate: $date $payee';
  static String transactionCreated(String id) => 'Transaction $id created.';
  static String transferCreated(String fromId, String toId) => 'Transfer created: $fromId and $toId.';
  static String transactionUpdated(String id) => 'Transaction $id updated.';
  static String transactionDeleted(String id) => 'Transaction $id deleted.';
  static String transactionUnlocked(String id) => 'Transaction $id unlocked.';
  static String planSet(String category, String month) => 'Plan for $category in $month saved.';
  static String plansCopied(int count, String from, String to) => 'Plans copied from $from to $to: $count.';

  // ---------------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------------

  static String currencySet(String code) => 'Currency set to $code. The amounts are not converted.';
  static String autoLogoffSet(int minutes) => 'Auto log off set to $minutes minutes.';
  static String autoLoggedOff(int minutes) => 'Logged off after $minutes minutes without use.';

  // ---------------------------------------------------------------------------
  // AI
  // ---------------------------------------------------------------------------

  static const columnModel = 'Model';
  static const columnStatus = 'Status';
  static const aiGroupDescription = 'AI models for the budget chat';
  static const aiModelsDescription = 'List the models of the chosen provider';
  static const aiRefreshDescription = 'Download the models of the chosen provider again';
  static const aiKeyDescription = 'Save the API key of the chosen provider on this device';
  static const aiRemoveKeyDescription = 'Remove the API key of the chosen provider from this device';
  static const aiUseDescription = 'Choose the model for the budget chat';
  static const aiStatusDescription = 'Show the chosen provider and model, the limits and whether an API key is saved';
  static const paramModel = 'Model name, for example from ai/models';
  static String aiKeyPrompt(String provider) => '$provider API key: ';
  static String aiKeySaved(String provider) => '$provider API key saved.';
  static String aiKeyRemoved(String provider) => '$provider API key removed.';
  static const aiSettingsAgentRefused = 'Agent sessions cannot change the AI provider, the model or the limits.';
  static const aiKeyAgentRefused = 'Agent sessions cannot change the API key.';
  static const aiAskDescription = 'Ask a question about the budget. Budget data is sent to the chosen provider';
  static const aiNewDescription = 'Start a new conversation';
  static const paramQuestion = 'Question, in quotes';
  static const aiAsking = 'Waiting for the model';
  static const aiAskAgentRefused = 'Agent sessions cannot use the AI chat.';
  static const aiNewStarted = 'New conversation started.';
  static const aiAnswerLabel = 'Answer';
  static const aiTokensLabel = 'Tokens';
  static String aiTokens(int input, int cached, int output) => '$input input ($cached cached), $output output';
  static const aiLimitDescription = 'Set how much the model can look up for one question';
  static const paramAiLimit = 'transactions per lookup, or lookups, rounds or seconds per question';
  static const paramAiLimitNumber = 'New limit';
  static const aiTransactionLimitLabel = 'Transactions per lookup';
  static const aiLookupLimitLabel = 'Lookups per question';
  static const aiRoundLimitLabel = 'Rounds per question';
  static const aiSecondLimitLabel = 'Seconds per question';
  static String aiLimitSet(String limit, String number) => 'Limit $limit set to $number.';
  static const aiKeyLabel = 'API key';
  static const aiKeySet = 'saved';
  static const aiNotSet = 'not set';
  static String aiModelSet(String model) => 'Model set to $model.';
  static const columnProvider = 'Provider';
  static const columnUrl = 'URL';
  static const aiProviderChosen = 'chosen';
  static const aiProvidersDescription = 'List the saved AI providers';
  static const aiProviderDescription = 'Choose a saved AI provider. Each one has its own API key and model';
  static const paramAiProvider = 'Provider name from ai/providers';
  static const aiPresetsDescription = 'List the names and URLs of known AI providers';
  static const aiAddProviderDescription = 'Add an OpenAI-compatible AI provider and choose it';
  static const aiEditProviderDescription = 'Change the name or the URL of an AI provider. A new URL removes its API key and model';
  static const aiRemoveProviderDescription = 'Remove an AI provider with its API key and model';
  static const paramAiProviderName = 'Provider name';
  static const paramAiProviderUrl = 'Base URL, for example https://api.example.com/v1';
  static const aiNoProviders = 'No AI provider is saved. Add one with ai/add-provider.';
  static String aiProviderUpdated(String provider) => 'Provider $provider updated.';
  static String aiProviderRemoved(String provider) => 'Provider $provider removed.';
  static String aiProviderSet(String provider) => 'Provider set to $provider.';
  static String aiModelsNote(String date) => 'List downloaded on $date.';

  // ---------------------------------------------------------------------------
  // History
  // ---------------------------------------------------------------------------

  static const columnWhen = 'When';
  static const columnWho = 'Who';
  static const columnWhat = 'What';
  static const columnNote = 'Note';
  static const historyGroupDescription = 'Changes made by you and by agents';
  static const historyListDescription = 'List the latest changes, newest first';
  static const historyItemDescription = 'List every change of one item, oldest first';
  static const historyUnsentDescription = 'List the changes of this device that are not synced, newest first';
  static const historyDiscardDescription = 'Discard the changes that are not synced, from one change to the newest';
  static const historyAgentRefused = 'Agent sessions cannot discard changes.';
  static String historyDiscarded(int count) => count == 1 ? '1 change discarded.' : '$count changes discarded.';
  static const columnChange = 'Change';
  static const paramDiscardFrom =
      'Number of the oldest change to discard, as shown by history/unsent. Default: the first one since the login';
  static const paramSource = 'Who made the change';
  static const paramTable = 'Kind of item';
  static const paramLimit = 'Number of changes to show. Default 50';
  static const paramItemId = 'Item id, or its first characters as shown in the Id column';

  // ---------------------------------------------------------------------------
  // Sync
  // ---------------------------------------------------------------------------

  static const syncGroupDescription = 'Sync with your other devices through a WebDAV server';
  static const syncAccountDescription = 'Check and save the WebDAV account. Asks for the app password';
  static const syncAgentRefused = 'Agent sessions cannot change the sync account.';
  static const syncRemoveAccountDescription = 'Remove the saved WebDAV account';
  static const syncPresetsDescription = 'List the addresses of Koofr and Synology';
  static const syncStatusDescription = 'Show the server, this device and the changes to sync';
  static const syncRunDescription = 'Send and receive the changes now';
  static const syncRepairDescription = 'Upload the changes this device has that are missing on the server';
  static const syncCheckDescription = 'Download every change on the server and repair damaged files';
  static const syncRebuildPreviewDescription = 'Count the values of the local database that differ from the stored changes';
  static const syncRebuildDescription = 'Rebuild the local database from the stored changes';
  static const syncRebuildNone = 'The local database matches the stored changes. There is nothing to rebuild.';
  static const syncRebuilt = 'Local database rebuilt.';
  static String syncRebuildDifferences(int count) =>
      '${count == 1 ? '1 value' : '$count values'} in the local database '
      '${count == 1 ? 'differs' : 'differ'} from the stored changes. Run /sync/rebuild to replace them.';
  static const syncCheckedLabel = 'Blocks checked';
  static const syncUploadedLabel = 'Blocks uploaded';
  static const syncHeadsLabel = 'Heads written';
  static const syncNotRepairedLabel = 'Blocks not repaired';
  static const syncStepKeys = 'Checking the keys';
  static const syncStepHeads = 'Reading the server';
  static const syncStepDownload = 'Downloading blocks';
  static const syncStepUpload = 'Uploading blocks';
  static const syncStepRepair = 'Checking blocks on the server';
  static const syncStepCheck = 'Checking all blocks';
  static const paramAddress = 'WebDAV address of the folder, for example https://example.com/carbonado';
  static const paramUser = 'User name on the server';
  static const paramCertificate = 'SHA-256 fingerprint of the server certificate to trust';
  static const appPasswordPrompt = 'App password: ';
  static const syncAccountSaved = 'WebDAV account saved.';
  static const syncAccountRemoved = 'WebDAV account removed.';
  static const syncNoAccount = 'not set';
  static const syncServerLabel = 'Server';
  static const syncUserLabel = 'User';
  static const syncDeviceLabel = 'This device';
  static const syncPendingLabel = 'Changes to send';
  static const syncDevicesWithChangesLabel = 'Devices with changes';
  static const syncReceivedLabel = 'Changes received';
  static const syncSentLabel = 'Changes sent';
  static const syncWarningLabel = 'Warning';
  static const columnPreset = 'Preset';
  static const columnAddress = 'Address';

  static String certificateUntrusted(String fingerprint, String option) =>
      'This system does not trust the server certificate. Its SHA-256 fingerprint is $fingerprint. '
      'Compare it with the certificate on the server, then run again with $option $fingerprint.';

  // ---------------------------------------------------------------------------
  // Command descriptions
  // ---------------------------------------------------------------------------

  static const accountsGroupDescription = 'Budget accounts';
  static const accountsListDescription = 'List accounts';
  static const accountsCreateDescription = 'Create an account';
  static const accountsUpdateDescription = 'Change the name or initial balance of an account';
  static const accountsClosingDayDescription = 'Set or clear the closing day of an account';
  static const accountsReconcileDescription = 'Compare an account with a statement and lock its transactions';
  static const accountsReconcileClassesDescription = 'Reconcile an investment with one amount per asset class';
  static const accountsSetClassesDescription = 'Set or clear the asset classes of an investment';
  static const accountsAllocationDescription = 'Show the investments by asset class';
  static const accountsArchiveDescription = 'Archive an account with a balance of 0 and remove its plans after the current month';
  static const accountsRestoreDescription = 'Restore an archived account';
  static const accountsDeleteDescription = 'Delete an account';
  static const accountsNetWorthDescription = 'Show the current net worth, current accounts and investments';
  static const accountsNetWorthYearDescription = 'Show the net worth at the end of each month of a year';
  static const accountsInvestmentGainsDescription = 'Show the gain of each investment per month of a year';
  static const accountsPerformanceDescription =
      'Show the value, the money put in and the gain of an investment. The percent is not an annual return. '
      'A transfer that is not recorded before the reconciliation counts as a gain or a loss';
  static const accountsPerformanceMonthsDescription =
      'Show the transfers, the gain, the money put in and the value of an investment per month';
  static const categoriesGroupDescription = 'Budget categories';
  static const categoriesListDescription = 'List categories';
  static const categoriesCreateDescription = 'Create a category';
  static const categoriesRenameDescription = 'Rename a category';
  static const categoriesUpdateDescription = 'Change the name or the recurrent flag of a category';
  static const categoriesArchiveDescription = 'Archive a category and remove its plans after the current month';
  static const categoriesRestoreDescription = 'Restore an archived category';
  static const categoriesDeleteDescription = 'Delete a category';
  static const transactionsGroupDescription = 'Account transactions and transfers';
  static const transactionsListDescription = 'List the transactions of an account';
  static const transactionsCreateDescription = 'Create a transaction';
  static const transactionsTransferDescription = 'Move money from one account to another';
  static const transactionsUpdateDescription = 'Change a transaction';
  static const transactionsUnlockDescription = 'Unlock a reconciled transaction';
  static const transactionsDeleteDescription = 'Delete a transaction';
  static const plansGroupDescription = 'Planned amounts per category and month';
  static const plansSetDescription = 'Set the planned amount of a category or investment account for a month';
  static const plansCopyDescription = 'Copy the plans of recurrent categories to another month';
  static const budgetGroupDescription = 'Monthly budget';
  static const budgetCategoriesDescription = 'Show planned and real amounts per category for a month';
  static const budgetSummaryDescription = 'Show carry in, totals, leftover and planned leftover for a month';
  static const budgetYearDescription = 'Show planned and real amounts per category and month for a year';
  static const budgetYearsDescription = 'List the years that have plans or transactions';
  static const importGroupDescription = 'Import bank and card CSV files';
  static const importProfileDescription = 'Set the column mapping of the CSV files of an account';
  static const importPreviewDescription = 'Show how a CSV file is read, without staging it';
  static const importStageDescription = 'Add the rows of a CSV file to the staging area';
  static const importListDescription = 'List staged rows with possible duplicates';
  static const importPostSuggestedDescription =
      'Post the staged rows that have a suggestion, without the possible duplicates';
  static const importLinkDescription = 'Link a staged row to a transaction, by default its possible match. It takes the row date and fills empty fields';
  static const importDiscardDescription = 'Remove a staged row';
  static const importDiscardAllDescription = 'Remove every staged row of an account, or of all accounts';
  static const importDiscardDuplicatesDescription = 'Remove the possible duplicates of an account, or of all accounts';
  static const importPostDescription =
      'Post a staged row as a transaction, with its category or transfer account, notes and budget month';
  static const settingsGroupDescription = 'Settings of the budget and of this device';
  static const settingsCurrencyDescription = 'Set the currency of the budget, without converting the amounts';
  static const paramCurrency = 'Currency code';
  static const settingsImportSuggestionsDescription =
      'Suggest the category of the imported rows from similar past transactions';
  static const paramImportSuggestions = 'true to suggest, false to stop';
  static String importSuggestionsSet({required bool enabled}) =>
      enabled ? 'Import suggestions are on.' : 'Import suggestions are off.';
  static const settingsAutoLogoffDescription = 'Set the minutes without use before the prompt logs off';

  static const backupGroupDescription = 'Backup of the data and the keys';
  static const backupSaveDescription = 'Save a backup in one file, by default the file of the last backup. An existing file is replaced';
  static const backupStatusDescription = 'Show the last backup, and if its file is missing or there are changes after it';
  static const backupVerifyDescription = 'Check that the file of the last backup is not damaged and opens';
  static const backupVerified = 'The backup is good.';
  static const backupLastLabel = 'Last backup';
  static const backupNever = 'never';
  static const backupAgentRefused = 'Agent sessions cannot save a backup.';
  static const backupFileNeeded = 'There is no backup file yet, or it is missing. Add the file to write.';
  static const backupFileLabel = 'File';
  static String backupFileMissing(String path) => '$path (missing)';
  static const backupStateLabel = 'State';
  static const backupStateSaved = 'Backed up';
  static const backupStateUnsaved = 'Not backed up';
  static String backupSaved(String path) => 'Backup saved to $path.';

  static const sessionGroupDescription = 'Login session';
  static const logoutDescription = 'Log out';
  static const passwordDescription = 'Change the password';
  static const currentPasswordPrompt = 'Current password: ';
  static const newPasswordPrompt = 'New password: ';
  static const passwordChanged = 'Password changed. Other devices get the new password on their next sync.';
  static const passwordAgentRefused = 'Agent sessions cannot change the password.';
  static const recoveryCodeDescription = 'Make a new recovery code. The old code stops working';
  static const recoveryCodeAgentRefused = 'Agent sessions cannot make a recovery code.';
  static String recoveryCodeMade(String date) => 'Your recovery code was made on $date. A new code replaces it.';
  static const recoveryCodeMismatch = 'Those characters do not match the end of the code. Try again, or press Enter to stop.';
  static const recoveryCodeReplaced = 'New recovery code saved. Other devices stop accepting the old code after their next sync.';

  static const tokensGroupDescription = 'Agent tokens on this device';
  static const tokensCreateDescription = 'Create an agent token';
  static const tokensListDescription = 'List agent tokens';
  static const tokensRevokeDescription = 'Revoke an agent token';
  static const paramTokenName = 'Name of the agent that uses the token';
  static const paramTokenId = 'Token id';
  static const tokenLabel = 'Token';
  static const tokenShownOnce = 'Copy the token now. It is not shown again.';
  static const tokenRevoked = 'Token revoked.';
  static const tokensAgentRefused = 'Agent sessions cannot manage tokens.';
  static const columnCreated = 'Created';

  // ---------------------------------------------------------------------------
  // Parameter descriptions
  // ---------------------------------------------------------------------------

  static const paramAccount = 'Account name';
  static const paramFromAccount = 'Account the money leaves';
  static const paramToAccount = 'Account the money enters';
  static const paramStartDate = 'Start date, YYYY-MM-DD';
  static const paramInitialBalance = 'Initial balance, like 1200.50';
  static const paramOnBudget = 'Part of the monthly budget. Default true';
  static const paramShowInBudget = 'Show an investment account as a saving line in the budget. Default true';
  static const paramClosingDay = 'Closing day of the month, 1 to 31';
  static const paramClosingDayClear = 'Closing day of the month, 1 to 31. Omit to clear it';
  static const paramStatementBalance = 'Statement balance, like 1898.60';
  static const paramStatementDate = 'Statement date, YYYY-MM-DD';
  static const paramAdjust = 'Add an adjustment for any difference. Default false';
  static String paramAssetAmounts(List<String> codes) =>
      'Amount of each class, such as stocks:9500.00,cash:500.00. Classes: ${codes.join(', ')}';
  static String paramAssetClasses(List<String> codes) =>
      'One class, or an amount per class such as stocks:9500.00,cash:500.00. Empty clears it. '
      'Classes: ${codes.join(', ')}';
  static const paramInvestment = 'Investment account name';
  static const paramCategory = 'Category name';
  static const paramPlanLine = 'Category or investment account name';
  static const paramCategoryType = 'Category type';
  static const paramRecurrent = 'Copy its plan to the next month. Default false';
  static const paramCategoryNote = 'Short note, up to 30 characters';
  static const paramAccountNote = 'Short note, up to 30 characters';
  static const paramTransactionId = 'Transaction id';
  static const paramAmount = 'Amount, like -12.50 for money out';
  static const paramTransferAmount = 'Positive amount, like 100.00';
  static const paramPlannedAmount = 'Planned amount, like 300.00';
  static const paramDate = 'Date, YYYY-MM-DD';
  static const paramPayee = 'Payee';
  static const paramNotes = 'Notes';
  static const paramBudgetMonth = 'Budget month, YYYY-MM. Default from the date';
  static const paramMonth = 'Month, YYYY-MM';
  static const paramYear = 'Year, YYYY';
  static const paramStatsMonth = 'Month for the statistics, YYYY-MM. Default the current month';
  static const paramFromMonth = 'Month to copy from, YYYY-MM';
  static const paramToMonth = 'Month to copy to, YYYY-MM';
  static const paramMinutes =
      'Minutes, from ${SettingsService.autoLogoffMin} to ${SettingsService.autoLogoffMax}';
  static const paramStagedId = 'Staged row id, or its first characters';
  static const paramCsvFile = 'CSV file';
  static const paramBackupFile = 'Backup file to write. Default the file of the last backup';
  static const paramDelimiter = 'Column delimiter, like ; or ,';
  static const paramDateColumn = 'Date column number, from 1';
  static const paramDateFormat = 'Date format, like dd/MM/yyyy';
  static const paramAmountColumn = 'Amount column number. Negative is money out';
  static const paramMoneyOutColumn = 'Money out column number, like a debit or a fee';
  static const paramMoneyInColumn = 'Money in column number, like a credit';
  static const paramPayeeColumns = 'Payee column numbers, like 2,3';
  static const paramNotesColumns = 'Notes column numbers, like 4';
  static const paramDecimalSeparator = 'Decimal separator. Default ,';
  static const paramEncoding = 'File encoding. Default utf8';
  static const paramSkipLines = 'Header lines to skip. Default 1';
  static const paramInvertSign = 'Invert the amount column. Default false';
  static const paramTransferAccount = 'Other account of a transfer';

  // ---------------------------------------------------------------------------
  // Console
  // ---------------------------------------------------------------------------

  static const unterminatedQuote = 'A quote is not closed.';
  static const multipleQueries = 'Use ? for one value at a time.';

  static String invalidOption(String token) => 'Invalid option $token.';
  static String missingOptionValue(String name) => 'Missing value for --$name.';

  // ---------------------------------------------------------------------------
  // Shell
  // ---------------------------------------------------------------------------

  static const lsDescription = 'List a directory';
  static const cdDescription = 'Change the current directory';
  static const pwdDescription = 'Show the current directory';
  static const treeDescription = 'Show a directory and everything below it';
  static const helpDescription = 'Show help for a directory or command';
  static const findDescription = 'Find commands by name or description';
  static const statusDescription = 'Show the session status';
  static const exitDescription = 'Leave the shell';
  static const helpRunHint = 'Type a command path to run it. Add --yes to skip a confirmation.';
  static const helpQueryHint = 'Put ? in place of a value to list its choices.';
  static const resultColumnField = 'Field';
  static const resultColumnValue = 'Value';
  static const resultLabel = 'Result';
  static const listingColumnName = 'Name';
  static const listingColumnDescription = 'Description';
  static const choiceColumnValue = 'Choice';
  static const paramColumnName = 'Parameter';
  static const paramColumnType = 'Type';
  static const paramColumnDescription = 'Description';
  static const destructiveNote = 'Asks for confirmation. Add --yes to skip it.';
  static const destructiveNeedsYes = 'Add --yes to run a destructive command in a script.';
  static const noPreviousDirectory = 'No previous directory.';

  static String directoryNotFound(CommandPath path) => 'No directory at $path.';
  static String movedToParent(CommandPath from, CommandPath to) => 'Moved to $to: $from is no longer available.';
  static String noMatches(String text) => 'No command matches "$text".';
  static String confirmPrompt(String description) => '$description? [y/N] ';
  static String requiredParam(String name) => '<$name>';
  static String optionalParam(String name) => '[$name]';
  static String oneOf(List<String> values) => 'One of: ${values.join(', ')}.';

  static String usage(String path, String syntax) {
    final parts = [path, syntax].where((part) => part.isNotEmpty);
    return 'Usage: ${parts.join(' ')}';
  }

  // ---------------------------------------------------------------------------
  // Prompt and startup
  // ---------------------------------------------------------------------------

  static const promptName = 'carbonado';
  static const promptEnd = '> ';
  static const passwordPrompt = 'Password: ';
  static const confirmPasswordPrompt = 'Confirm password: ';
  static const setupIntro =
      'Create a password to protect your data. If you forget the password and lose the recovery code, your data cannot be recovered.';
  static const recoveryCodeTitle = 'Your recovery code:';
  static const recoveryCodeHint = 'Save this code now. It is the only way back in if you forget your password.';
  static String recoveryCodeConfirmPrompt(int length) => 'Type the last $length characters of the code: ';
  static const recoveryCodeNotSaved = 'The recovery code was not confirmed. Nothing was saved.';
  static String unlockPrompt(String name) => 'Unlock as $name.';
  static const missingPasswordIntro =
      'Your data is on this computer, but its password file is missing. Enter your recovery code and choose a new password, or start with --join to join your data from WebDAV.';
  static const recoveryCodePrompt = 'Recovery code: ';
  static String namePrompt(String defaultName) => defaultName.isEmpty ? 'Your name: ' : 'Your name [$defaultName]: ';
  static const disclaimer =
      'Check your balances against your bank statements. The answers of the AI chat can be wrong. '
      'Carbonado is provided without any warranty.';
  static const usageLine = 'Usage: carbonado-cli [options]';
  static const optionHelp = 'Show this usage and exit.';
  static const optionVersion = 'Show the version and exit.';
  static const optionDebug = 'Write log messages to stderr.';
  static const optionScript = 'Run the command lines in a file.';
  static const optionTokenFile =
      'File with an agent token. Changes are recorded as agent. \$CARBONADO_TOKEN also works.';
  static const optionDemo = 'Opens a demo with sample data. Nothing is saved and no password is needed.';
  static const optionDataDir = 'Folder for the app database. Default is the user data folder.';
  static const optionJoin = 'WebDAV address of the folder to join on the first login.';
  static const optionJoinUser = 'User name on the WebDAV server, with --join.';
  static const optionJoinCertificate = 'SHA-256 fingerprint of the server certificate to trust, with --join.';
  static const optionRestore = 'Backup file to restore on the first login.';
  static const restoreAgentRefused = 'Agent sessions cannot restore a backup.';
  static String restorePrompt(String path) =>
      'Restore $path. Type the password used at the time of the backup, or its recovery code.';
  static const restoredIntro = 'Backup restored. Enter the recovery code again and choose a new password.';
  static const joinNeedsUser = 'Add --join-user to --join.';
  static String joinPrompt(String address) => 'Join $address. Type the app password, then the password of your data.';

  static String scriptLineFailed(int line) => 'Script stopped at line $line.';
  static String unexpectedArgument(String argument) => 'Unexpected argument $argument.';
}
