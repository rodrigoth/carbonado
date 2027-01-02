// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get statusBar_version => 'Version';

  @override
  String get nav_settings => 'Settings';

  @override
  String get nav_groupApp => 'App';

  @override
  String get settings_general => 'General';

  @override
  String get settings_security => 'Security and backup';

  @override
  String get settings_about => 'About';

  @override
  String get settings_language => 'Language';

  @override
  String get settings_languageHint => 'Used for the texts and amounts. The command line stays in English';

  @override
  String get settings_currency => 'Currency';

  @override
  String get settings_currencyHint => 'Used for all amounts of the budget';

  @override
  String settings_currencyChangeTitle(String currency) {
    return 'Change the currency to $currency?';
  }

  @override
  String get settings_currencyChangeMessage => 'Only the symbol changes. The amounts are not converted: 100.00 stays 100.00.';

  @override
  String get settings_currencyChange => 'Change';

  @override
  String get settings_currencySaved => 'Currency saved.';

  @override
  String get settings_importSuggestions => 'Import suggestions';

  @override
  String get settings_importSuggestionsHint => 'Suggests a category from similar transactions';

  @override
  String get settings_autoLogoff => 'Auto log off';

  @override
  String settings_autoLogoffHint(int min, int max) {
    return 'Minutes without use ($min to $max)';
  }

  @override
  String get settings_backup => 'Backup';

  @override
  String get settings_backupHint => 'One encrypted file';

  @override
  String get settings_backupSaved => 'Backup saved.';

  @override
  String get settings_backupCheck => 'Backup check';

  @override
  String get settings_backupCheckHint => 'Checks that the last file can be opened';

  @override
  String get settings_backupVerify => 'Verify';

  @override
  String get settings_backupVerified => 'The backup is good.';

  @override
  String get settings_ai => 'AI chat';

  @override
  String get settings_aiHint => 'Any OpenAI-compatible provider. Questions can be billed.';

  @override
  String get settings_aiProvider => 'Provider';

  @override
  String get settings_aiProviderSaved => 'Provider saved.';

  @override
  String get settings_aiProviderAdd => 'Add a provider';

  @override
  String get settings_aiProviderEdit => 'Edit the provider';

  @override
  String get settings_aiProviderPreset => 'Fill in from a known provider';

  @override
  String get settings_aiProviderName => 'Name';

  @override
  String get settings_aiProviderUrl => 'Base URL';

  @override
  String get settings_aiProviderUrlHint => 'A new URL removes the saved API key and model.';

  @override
  String get settings_aiProviderRemoveTitle => 'Remove the provider';

  @override
  String settings_aiProviderRemoveMessage(String provider) {
    return '$provider, its API key and its model are removed from this device.';
  }

  @override
  String get settings_aiProviderRemoved => 'Provider removed.';

  @override
  String get settings_aiKey => 'API key';

  @override
  String get settings_aiKeyHint => 'Optional for a local server';

  @override
  String get settings_aiKeyPresent => 'Saved';

  @override
  String get settings_aiKeySaved => 'API key saved.';

  @override
  String get settings_aiKeyRemove => 'Remove the key';

  @override
  String get settings_aiKeyRemoveTitle => 'Remove the API key';

  @override
  String settings_aiKeyRemoveMessage(String provider) {
    return '$provider may refuse your questions until you add a key again. The key itself stays active at $provider.';
  }

  @override
  String get settings_aiKeyRemoved => 'API key removed.';

  @override
  String get settings_aiModel => 'Model';

  @override
  String settings_aiModelsDate(String date) {
    return 'List downloaded on $date';
  }

  @override
  String get settings_aiModelsEmpty => 'Update the list or type a name';

  @override
  String get settings_aiModelsRefresh => 'Update the list';

  @override
  String get settings_aiModelsRefreshed => 'Model list updated.';

  @override
  String get settings_aiModelSaved => 'Model saved.';

  @override
  String settings_aiLimitRange(int min, int max) {
    return '$min to $max';
  }

  @override
  String get settings_aiLimitTransactions => 'Transactions per search';

  @override
  String get settings_aiLimitTransactionsHint => 'How many transactions the AI can read each time it searches your budget';

  @override
  String get settings_aiLimitLookups => 'Searches per question';

  @override
  String get settings_aiLimitLookupsHint => 'How many times the AI can search your budget to answer you';

  @override
  String get settings_aiLimitRounds => 'Steps per question';

  @override
  String get settings_aiLimitRoundsHint => 'How many times the AI can come back for more data before it answers';

  @override
  String get settings_aiLimitSeconds => 'Maximum wait';

  @override
  String get settings_aiLimitSecondsHint => 'How many seconds the AI has to answer before the question stops';

  @override
  String get nav_aiChat => 'AI chat';

  @override
  String get aiChat_new => 'New conversation';

  @override
  String get aiChat_empty => 'Ask a question about your budget, for example: “How much did I spend on groceries this month?”';

  @override
  String get aiChat_setup => 'To use the chat, add an AI provider and choose a model in the settings.';

  @override
  String get aiChat_openSettings => 'Open the settings';

  @override
  String get aiChat_question => 'Your question';

  @override
  String get aiChat_send => 'Send';

  @override
  String get aiChat_waiting => 'The model is looking through your budget…';

  @override
  String get aiChat_usage => 'Usage of this answer';

  @override
  String aiChat_tokens(int input, int cached, int output) {
    return 'Text sent: $input tokens, $cached of them reused from an earlier request\nText received: $output tokens\n\nA token is a small piece of text. Providers usually bill by token.';
  }

  @override
  String get aiChat_notice => 'The model can only read your budget. Check its answers: it can be wrong.';

  @override
  String get aiChat_report => 'Report inappropriate content';

  @override
  String get aiChat_reportNotice => 'Opens the contact page of Carbonado. The answers come from the provider you chose, not from Carbonado. Leave out private data.';

  @override
  String get aiChat_reportUrl => 'https://carbonadobudget.org/contact/';

  @override
  String get changePassword_title => 'Change password';

  @override
  String get changePassword_current => 'Current password';

  @override
  String get changePassword_done => 'Password changed.';

  @override
  String get history_tableBudgetSettings => 'Setting';

  @override
  String get appbar_dialog_logout_title => 'Confirm Logout';

  @override
  String get appbar_dialog_logout_message => 'Are you sure you want to logout?';

  @override
  String get appbar_dialog_logout => 'Logout';

  @override
  String get login_close => 'Close';

  @override
  String get login_title => 'Carbonado Budget';

  @override
  String get login_button_loggingIn => 'Unlocking...';

  @override
  String get login_button_login => 'Unlock';

  @override
  String login_footer_copyright(int year) {
    return '© $year Carbonado Budget';
  }

  @override
  String get common_cancel => 'Cancel';

  @override
  String get common_close => 'Close';

  @override
  String get nav_groupBudget => 'Budget';

  @override
  String get nav_groupManage => 'Manage';

  @override
  String get nav_groupData => 'Data';

  @override
  String get nav_dashboard => 'Dashboard';

  @override
  String get nav_budget => 'Monthly budget';

  @override
  String get nav_transactions => 'Transactions';

  @override
  String get nav_accounts => 'Accounts';

  @override
  String get nav_categories => 'Categories';

  @override
  String get nav_history => 'History';

  @override
  String counter_steps(String click, String rightClick, String ctrlRightClick) {
    return 'Click: $click\nRight click: $rightClick\nCtrl + right click: $ctrlRightClick';
  }

  @override
  String get common_save => 'Save';

  @override
  String get common_edit => 'Edit';

  @override
  String get common_archive => 'Archive';

  @override
  String get common_delete => 'Delete';

  @override
  String get common_yes => 'Yes';

  @override
  String get common_no => 'No';

  @override
  String get common_actionFailed => 'The action failed. See the log for details.';

  @override
  String get categoryType_income => 'Income';

  @override
  String get categoryType_debt => 'Debt';

  @override
  String get categoryType_expense => 'Expense';

  @override
  String get categoryType_saving => 'Saving';

  @override
  String get field_name => 'Name';

  @override
  String get field_type => 'Type';

  @override
  String get field_recurrent => 'Copy the plan to the next month';

  @override
  String get field_initialBalance => 'Initial balance';

  @override
  String get field_startDate => 'Start date';

  @override
  String get field_onBudget => 'Current account';

  @override
  String get field_showInBudget => 'Show in budget';

  @override
  String get field_closingDay => 'Closing day';

  @override
  String get field_closingDayHint => '1 to 31, optional';

  @override
  String get field_statementBalance => 'Statement balance';

  @override
  String get field_statementDate => 'Statement date';

  @override
  String get field_amount => 'Amount';

  @override
  String get field_amountHint => 'Negative is money out, like -12.50';

  @override
  String get field_transferAmountHint => 'Positive amount, like 100.00';

  @override
  String get field_date => 'Date';

  @override
  String get field_category => 'Category';

  @override
  String get field_note => 'Note';

  @override
  String get field_icon => 'Icon';

  @override
  String get field_color => 'Color';

  @override
  String get field_payee => 'Payee';

  @override
  String get field_notes => 'Notes';

  @override
  String get field_budgetMonth => 'Budget month';

  @override
  String get field_budgetMonthHint => 'From the date';

  @override
  String get field_budgetMonthPick => 'Pick a month';

  @override
  String get field_budgetMonthClear => 'Use the date';

  @override
  String get monthPicker_previousYear => 'Previous year';

  @override
  String get monthPicker_nextYear => 'Next year';

  @override
  String get field_from => 'From account';

  @override
  String get field_to => 'To account';

  @override
  String get column_recurrent => 'Recurrent';

  @override
  String get column_category => 'Category';

  @override
  String get column_planned => 'Planned';

  @override
  String get column_real => 'Real';

  @override
  String get column_remaining => 'Remaining';

  @override
  String get column_month => 'Month';

  @override
  String get column_over => 'Over';

  @override
  String get column_progress => 'Progress';

  @override
  String get column_assetClass => 'Asset class';

  @override
  String get column_share => 'Share';

  @override
  String get column_when => 'When';

  @override
  String get column_who => 'Who';

  @override
  String get column_what => 'What';

  @override
  String get budget_previousMonth => 'Previous month';

  @override
  String get budget_nextMonth => 'Next month';

  @override
  String get budget_copyPlans => 'Copy plans from last month';

  @override
  String budget_plansCopied(int count) {
    return 'Plans copied: $count.';
  }

  @override
  String get budget_carryIn => 'Carry in';

  @override
  String get budget_income => 'Income';

  @override
  String get budget_debt => 'Debt';

  @override
  String get budget_expenses => 'Expenses';

  @override
  String get budget_savings => 'Savings';

  @override
  String get budget_adjustments => 'Adjustments';

  @override
  String get budget_leftover => 'Leftover';

  @override
  String get budget_plannedLeftover => 'Planned leftover';

  @override
  String get budget_leftoverFormula => 'Carry in + income − debt − expenses − savings + adjustments';

  @override
  String get budget_noCategories => 'No categories of this type.';

  @override
  String budget_sectionTitle(String type, int count) {
    return '$type ($count)';
  }

  @override
  String budget_sectionTotals(String planned, String real, String remaining) {
    return 'Planned $planned · Real $real · Remaining $remaining';
  }

  @override
  String budget_percent(int percent) {
    return '$percent %';
  }

  @override
  String get transactions_add => 'Add transaction';

  @override
  String transactions_addTo(String account) {
    return 'Add transaction to $account';
  }

  @override
  String get transactions_addTransfer => 'Add transfer';

  @override
  String get transactions_edit => 'Edit transaction';

  @override
  String get transactions_delete => 'Delete transaction';

  @override
  String get transactions_deleteConfirm => 'Delete this transaction?';

  @override
  String get transactions_deleteTransferConfirm => 'Delete this transfer? Both sides are deleted.';

  @override
  String get transactions_created => 'Transaction created.';

  @override
  String get transactions_transferCreated => 'Transfer created.';

  @override
  String get transactions_updated => 'Transaction updated.';

  @override
  String get transactions_deleted => 'Transaction deleted.';

  @override
  String get transactions_unlock => 'Unlock';

  @override
  String get transactions_unlocked => 'Transaction unlocked.';

  @override
  String get transactions_locked => 'Reconciled. Unlock it to change the amount or date, or to delete it.';

  @override
  String get transactions_lockedNotice => 'This transaction is reconciled. The amount and date are locked.';

  @override
  String get transactions_noAccount => 'Create an account first.';

  @override
  String get transactions_empty => 'No transactions.';

  @override
  String get transactions_noMatch => 'No transactions match the filters.';

  @override
  String get transactions_search => 'Search transactions';

  @override
  String get transactions_allYears => 'All years';

  @override
  String get transactions_allMonths => 'All months';

  @override
  String get transactions_allAccounts => 'All accounts';

  @override
  String get transactions_allCategories => 'All categories';

  @override
  String get transactions_balance => 'Balance';

  @override
  String transactions_unreconciled(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unreconciled',
      one: '1 unreconciled',
      zero: 'All reconciled',
    );
    return '$_temp0';
  }

  @override
  String transactions_reconciledThrough(String date) {
    return 'Reconciled through $date';
  }

  @override
  String transactions_transferTo(String account) {
    return 'Transfer to $account';
  }

  @override
  String transactions_transferFrom(String account) {
    return 'Transfer from $account';
  }

  @override
  String transactions_budgetMonth(String month) {
    return 'Budget $month';
  }

  @override
  String get accounts_add => 'Add account';

  @override
  String get accounts_edit => 'Edit account';

  @override
  String get accounts_delete => 'Delete account';

  @override
  String accounts_deleteConfirm(String name) {
    return 'Delete account \"$name\"?';
  }

  @override
  String get accounts_archive => 'Archive account';

  @override
  String accounts_archiveConfirm(String name) {
    return 'Archive account \"$name\"? Its planned amounts after this month are removed.';
  }

  @override
  String get accounts_restore => 'Restore account';

  @override
  String get accounts_archivedSection => 'Archived';

  @override
  String get accounts_created => 'Account created.';

  @override
  String get accounts_updated => 'Account updated.';

  @override
  String get accounts_archived => 'Account archived.';

  @override
  String get accounts_restored => 'Account restored.';

  @override
  String get accounts_deleted => 'Account deleted.';

  @override
  String get accounts_reconcile => 'Reconcile';

  @override
  String accounts_reconcileTitle(String name) {
    return 'Reconcile $name';
  }

  @override
  String accounts_reconcileCurrent(String amount) {
    return 'Currently $amount';
  }

  @override
  String get accounts_reconcileStatement => 'Statement';

  @override
  String get accounts_reconcileAccount => 'Account';

  @override
  String get accounts_reconcileDifference => 'Difference';

  @override
  String get accounts_reconcileMismatch => 'The balances do not match. Fix the transactions or add an adjustment.';

  @override
  String get accounts_reconcileGain => 'The difference counts as a gain or a loss. Record the missing transfers first, or add an adjustment.';

  @override
  String get accounts_addAdjustment => 'Add adjustment';

  @override
  String accounts_reconciled(String name, int count) {
    return '$name reconciled. Transactions locked: $count.';
  }

  @override
  String accounts_reconciledAdjusted(String name, int count, String amount) {
    return '$name reconciled. Transactions locked: $count. Adjustment added: $amount.';
  }

  @override
  String get accounts_assetClasses => 'Asset classes';

  @override
  String accounts_assetClassesTitle(String name) {
    return 'Asset classes of $name';
  }

  @override
  String get accounts_assetClassesHint => 'Choose one or more classes.';

  @override
  String accounts_assetClassesBalance(String balance) {
    return 'Balance: $balance';
  }

  @override
  String accounts_assetClassesLeft(String amount) {
    return 'Left to assign: $amount';
  }

  @override
  String accounts_assetClassesOver(String amount) {
    return 'Over the balance: $amount';
  }

  @override
  String get accounts_assetClassesMatch => 'The amounts match the balance.';

  @override
  String get accounts_amountPerClass => 'One amount per class';

  @override
  String get accounts_performance => 'Performance';

  @override
  String accounts_performanceTitle(String name) {
    return 'Performance of $name';
  }

  @override
  String get accounts_performanceValue => 'Value';

  @override
  String get accounts_performancePutIn => 'Money put in';

  @override
  String get accounts_performanceGain => 'Gain';

  @override
  String get accounts_performanceTransfers => 'Transfers';

  @override
  String get accounts_onBudgetSection => 'Current accounts';

  @override
  String get accounts_offBudgetSection => 'Investments';

  @override
  String accounts_sectionTitle(String group, int count) {
    return '$group ($count)';
  }

  @override
  String accounts_total(String amount) {
    return '$amount total';
  }

  @override
  String get accounts_search => 'Search accounts';

  @override
  String get accounts_sortName => 'Sort by name';

  @override
  String get accounts_sortBalance => 'Sort by balance';

  @override
  String get accounts_sortLastUsed => 'Sort by last used';

  @override
  String get accounts_reconciledThroughLabel => 'Reconciled through';

  @override
  String get accounts_unreconciledLabel => 'Unreconciled';

  @override
  String get accounts_lastImportedLabel => 'Last import';

  @override
  String accounts_closesOn(int day) {
    return 'Closes on day $day';
  }

  @override
  String accounts_transactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
      zero: 'No transactions',
    );
    return '$_temp0';
  }

  @override
  String accounts_lastUsed(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'used $days days ago',
      one: 'used yesterday',
      zero: 'used today',
    );
    return '$_temp0';
  }

  @override
  String accounts_usage(String transactions, String lastUsed) {
    return '$transactions · $lastUsed';
  }

  @override
  String get categories_add => 'Add category';

  @override
  String get categories_edit => 'Edit category';

  @override
  String get categories_delete => 'Delete category';

  @override
  String categories_deleteConfirm(String name) {
    return 'Delete category \"$name\"?';
  }

  @override
  String get categories_archive => 'Archive category';

  @override
  String categories_archiveConfirm(String name) {
    return 'Archive category \"$name\"? Its planned amounts after this month are removed.';
  }

  @override
  String get categories_restore => 'Restore category';

  @override
  String get categories_archivedSection => 'Archived';

  @override
  String categories_sectionTitle(String type, int count) {
    return '$type ($count)';
  }

  @override
  String get categories_search => 'Search categories';

  @override
  String get categories_sortName => 'Sort by name';

  @override
  String get categories_sortAverage => 'Sort by average';

  @override
  String get categories_sortLastUsed => 'Sort by last used';

  @override
  String get categories_monthlyAverageLabel => 'Avg / month';

  @override
  String get categories_yearToDateLabel => 'This year';

  @override
  String categories_transactions(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transactions',
      one: '1 transaction',
      zero: 'No transactions',
    );
    return '$_temp0';
  }

  @override
  String categories_lastUsed(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'used $days days ago',
      one: 'used yesterday',
      zero: 'used today',
    );
    return '$_temp0';
  }

  @override
  String categories_usage(String transactions, String lastUsed) {
    return '$transactions · $lastUsed';
  }

  @override
  String categories_yearToDate(String amount) {
    return '$amount this year';
  }

  @override
  String get categories_created => 'Category created.';

  @override
  String get categories_updated => 'Category updated.';

  @override
  String get categories_archived => 'Category archived.';

  @override
  String get categories_restored => 'Category restored.';

  @override
  String get categories_deleted => 'Category deleted.';

  @override
  String get history_allSources => 'Everyone';

  @override
  String get history_allItems => 'Everything';

  @override
  String get history_today => 'Today';

  @override
  String get history_yesterday => 'Yesterday';

  @override
  String history_when(String day, String time) {
    return '$day $time';
  }

  @override
  String get history_sourceUser => 'You';

  @override
  String get history_sourceAgent => 'Agent';

  @override
  String get history_tableAccounts => 'Account';

  @override
  String get history_tableImportProfiles => 'Import profile';

  @override
  String get history_tableCategories => 'Category';

  @override
  String get history_tablePlans => 'Plan';

  @override
  String get history_tableTransactions => 'Transaction';

  @override
  String get history_empty => 'No changes yet.';

  @override
  String get history_discardTooltip => 'Discard this change and the newer ones';

  @override
  String history_discardTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Discard $count changes?',
      one: 'Discard 1 change?',
    );
    return '$_temp0';
  }

  @override
  String get history_discardMessage => 'This change and all the newer ones will be lost. This cannot be undone.';

  @override
  String get history_discardHidden => 'Some of them are not shown in the list.';

  @override
  String get history_discardImported => 'Discarded transactions that came from a file must be imported again.';

  @override
  String get history_discardConfirm => 'Discard';

  @override
  String history_discardDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes discarded.',
      one: '1 change discarded.',
    );
    return '$_temp0';
  }

  @override
  String history_itemTitle(String item) {
    return 'Changes of $item';
  }

  @override
  String login_hint(String name) {
    return 'Welcome back, $name.';
  }

  @override
  String get agentTokens_title => 'Agent tokens';

  @override
  String get agentTokens_intro => 'Agents use a token to run carbonado-cli. Their changes are recorded as agent. On another device, sync both devices before using a new token or after revoking one.';

  @override
  String get agentTokens_nameHint => 'Agent name';

  @override
  String get agentTokens_create => 'Create';

  @override
  String get agentTokens_empty => 'No agent tokens yet.';

  @override
  String get agentTokens_copyNow => 'Copy the token now. It is not shown again.';

  @override
  String get agentTokens_copy => 'Copy token';

  @override
  String get agentTokens_copied => 'Token copied.';

  @override
  String agentTokens_created(String created) {
    return 'Created $created';
  }

  @override
  String get agentTokens_revoke => 'Revoke';

  @override
  String get agentTokens_revokeTitle => 'Revoke token?';

  @override
  String agentTokens_revokeMessage(String name) {
    return '$name can no longer use carbonado-cli.';
  }

  @override
  String get nav_import => 'Import file';

  @override
  String get field_delimiter => 'Columns are separated by';

  @override
  String get field_encoding => 'Accented letters';

  @override
  String get field_transferAccount => 'Transfer account';

  @override
  String get column_line => 'Line';

  @override
  String get column_content => 'Content';

  @override
  String get column_reason => 'Reason';

  @override
  String get column_date => 'Date';

  @override
  String get column_payee => 'Description';

  @override
  String get column_notes => 'Notes';

  @override
  String get column_amount => 'Amount';

  @override
  String get column_duplicates => 'Duplicates';

  @override
  String get import_selectAccount => 'Select account';

  @override
  String get import_profile => 'Column mapping';

  @override
  String import_profileTitle(String account) {
    return 'What is in the file of $account?';
  }

  @override
  String get import_stage => 'Import CSV';

  @override
  String get import_noAccount => 'Create an account first.';

  @override
  String get import_empty => 'No staged rows. Import a CSV file.';

  @override
  String import_rowCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries',
      one: '1 entry',
      zero: 'No entries',
    );
    return '$_temp0';
  }

  @override
  String import_staged(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new rows staged.',
      one: '1 new row staged.',
      zero: 'No new rows.',
    );
    return '$_temp0';
  }

  @override
  String import_alreadyImportedCount(int count) {
    return '$count already imported, marked in the list.';
  }

  @override
  String import_refreshedCount(int count) {
    return '$count already in the list were updated.';
  }

  @override
  String import_linesSkipped(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count lines are not imported.',
      one: '1 line is not imported.',
    );
    return '$_temp0';
  }

  @override
  String get import_link => 'Link to the existing transaction';

  @override
  String get import_linked => 'Row linked to the existing transaction.';

  @override
  String get import_linkTitle => 'Link to a transaction';

  @override
  String get import_linkTransaction => 'Transaction';

  @override
  String get import_linkChoose => 'Choose a transaction.';

  @override
  String get import_linkHint => 'The transaction takes the date of this row, and its description and notes if empty. A reconciled transaction does not change.';

  @override
  String import_linkOption(String date, String payee, String amount) {
    return '$date $payee $amount';
  }

  @override
  String get import_discard => 'Discard';

  @override
  String get import_discardConfirm => 'Remove this row from the list? Importing the file again brings it back.';

  @override
  String get import_discarded => 'Row discarded.';

  @override
  String import_discardDuplicates(int count) {
    return 'Discard duplicates ($count)';
  }

  @override
  String get import_noCategory => 'No category';

  @override
  String get import_noTransfer => 'Not a transfer';

  @override
  String get import_noSample => 'This file is empty.';

  @override
  String get import_dateColumnRequired => 'Choose the column that has the date.';

  @override
  String get import_encodingUtf8 => 'Standard (UTF-8)';

  @override
  String get import_encodingLatin1 => 'Older files (Latin-1)';

  @override
  String get field_numberFormat => 'Numbers are written like';

  @override
  String get import_profileIntro => 'These are only the first lines of your file, as an example. If a column is wrong, change the menu above it.';

  @override
  String import_previewExample(int shown, int count) {
    return 'Example with the first $shown of $count transactions. All $count will be imported.';
  }

  @override
  String import_importCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import all $count transactions',
      one: 'Import 1 transaction',
    );
    return '$_temp0';
  }

  @override
  String get import_columnIgnored => 'Ignore';

  @override
  String get import_sectionCheck => 'How it will be imported';

  @override
  String import_dateQuestion(String date) {
    return 'Which day is $date?';
  }

  @override
  String get import_swapSigns => 'Swap money in and money out';

  @override
  String import_dateMeaning(String date) {
    return '$date means';
  }

  @override
  String get import_noSignQuestion => 'This file does not say if the money went out or came in. These amounts are:';

  @override
  String get import_moneyOut => 'Money out';

  @override
  String get import_moneyIn => 'Money in';

  @override
  String get import_fileOptions => 'Does something look wrong?';

  @override
  String get import_detectAgain => 'Detect again';

  @override
  String get import_delimiterSemicolon => 'Semicolon ( ; )';

  @override
  String get import_delimiterComma => 'Comma ( , )';

  @override
  String get import_delimiterTab => 'Tab';

  @override
  String get import_delimiterBar => 'Bar ( | )';

  @override
  String get import_noReadableLine => 'No line can be read this way. Check the date and amount columns.';

  @override
  String get import_csvFiles => 'CSV files';

  @override
  String get import_allFiles => 'All files';

  @override
  String get import_saveAndImport => 'Save and import';

  @override
  String get import_discardAll => 'Discard all';

  @override
  String import_discardAllConfirm(int count, String account) {
    return 'Remove all $count rows of $account from the list? Importing the file again brings them back.';
  }

  @override
  String import_discardedAll(int count) {
    return 'Discarded $count rows.';
  }

  @override
  String get import_amountColumnRequired => 'Choose at least one column: amount, money out or money in.';

  @override
  String get import_possibleDuplicate => 'Possible duplicate';

  @override
  String import_duplicateOf(String date, String payee) {
    return '$date $payee';
  }

  @override
  String get column_suggestion => 'Suggestion';

  @override
  String import_suggestedTransfer(String account) {
    return 'Transfer: $account';
  }

  @override
  String import_postSuggested(int count) {
    return 'Post ($count)';
  }

  @override
  String get import_stageTooltip => 'Add the rows of a CSV file to the list';

  @override
  String get import_profileTooltip => 'Choose the columns of the CSV file: date, amount, payee and notes';

  @override
  String get import_postSuggestedTooltip => 'Post all the rows with a suggestion, without the duplicates';

  @override
  String get import_discardAllTooltip => 'Remove all the rows from the list';

  @override
  String get import_postSuggestedTitle => 'Post suggested rows';

  @override
  String import_postSuggestedConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Post $count rows with their suggestions?',
      one: 'Post 1 row with its suggestion?',
    );
    return '$_temp0 Possible duplicates are left out.';
  }

  @override
  String import_postedSuggested(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows posted.',
      one: '1 row posted.',
      zero: 'No rows posted.',
    );
    return '$_temp0';
  }

  @override
  String get import_post => 'Post';

  @override
  String get import_postTitle => 'Post transaction';

  @override
  String get import_posted => 'Transaction posted.';

  @override
  String get dashboard_year => 'Year';

  @override
  String get dashboard_yearTotals => 'Year totals';

  @override
  String dashboard_planned(String amount) {
    return 'Planned $amount';
  }

  @override
  String get dashboard_monthlyTrend => 'Monthly trend';

  @override
  String get dashboard_trendLegend => 'Lighter bars are planned months';

  @override
  String get dashboard_savingsRate => 'Savings rate';

  @override
  String get dashboard_noIncome => 'No income yet';

  @override
  String get dashboard_expenseCategories => 'Top expense categories';

  @override
  String get dashboard_noExpenses => 'No expenses this year.';

  @override
  String get dashboard_overBudget => 'Over budget';

  @override
  String get dashboard_noOverBudget => 'No category is over budget.';

  @override
  String get dashboard_investmentGains => 'Investment gains';

  @override
  String get dashboard_assetAllocation => 'Investments by asset class';

  @override
  String get dashboard_noAllocation => 'No investment has a balance.';

  @override
  String get dashboard_netWorth => 'Net worth';

  @override
  String get dashboard_netWorthLegend => 'Total balance at the end of each month';

  @override
  String get dashboard_attention => 'Needs attention';

  @override
  String get dashboard_stagedRows => 'Staged import rows';

  @override
  String dashboard_stagedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rows to post',
      one: '1 row to post',
    );
    return '$_temp0';
  }

  @override
  String get login_demo => 'Try the demo';

  @override
  String get demo_notice => 'Demo: your changes are not saved.';

  @override
  String get demo_exit => 'Exit the demo';

  @override
  String get login_password => 'Password';

  @override
  String get login_confirmPassword => 'Confirm password';

  @override
  String get login_newPassword => 'New password';

  @override
  String get login_forgotPassword => 'Forgot password?';

  @override
  String get login_back => 'Back';

  @override
  String get login_working => 'Please wait...';

  @override
  String get login_setup_hint => 'Create a password to protect your data.';

  @override
  String get login_setup_name => 'Your name';

  @override
  String get login_setup_button => 'Create password';

  @override
  String get login_setup_warning => 'If you forget the password and lose the recovery code, your data cannot be recovered.';

  @override
  String get login_recover_hint => 'Enter your recovery code and choose a new password.';

  @override
  String get login_missingPassword_hint => 'Your data is here, but its password file is missing. Enter your recovery code and choose a new password, or join the data of your other device.';

  @override
  String get login_recover_code => 'Recovery code';

  @override
  String get login_recover_button => 'Set new password';

  @override
  String get login_code_title => 'Your recovery code';

  @override
  String get login_code_hint => 'Save this code. It is the only way back in if you forget your password.';

  @override
  String get login_code_copy => 'Copy';

  @override
  String get login_code_copied => 'Recovery code copied.';

  @override
  String get login_code_save => 'Save';

  @override
  String get login_code_saved => 'Recovery code saved.';

  @override
  String get login_code_saveFailed => 'The file could not be saved.';

  @override
  String login_code_fileContent(String code) {
    return 'Carbonado recovery code: $code';
  }

  @override
  String login_code_confirm(int count) {
    return 'Type the last $count characters of the code';
  }

  @override
  String get disclaimer_title => 'Disclaimer';

  @override
  String get disclaimer_open => 'Read the disclaimer';

  @override
  String get disclaimer_purpose => 'Carbonado is a personal budget tool. It does not give financial, accounting or tax advice.';

  @override
  String get disclaimer_balances => 'The amounts shown can contain errors. Check your balances and transactions against the official statements from your bank.';

  @override
  String get disclaimer_aiChat => 'The answers of the AI chat can be wrong. Check them in the app.';

  @override
  String get disclaimer_responsibility => 'You are responsible for your data, your backups and the decisions you make from the app.';

  @override
  String get disclaimer_agents => 'You are responsible for the changes made by the AI agents and scripts you give a token to.';

  @override
  String get disclaimer_recovery => 'If you lose both your password and your recovery code, your data cannot be recovered. Nobody, including the authors, can decrypt it or reset the access. Keep the recovery code in a safe place.';

  @override
  String get disclaimer_warranty => 'Carbonado is provided \"as is\", without any warranty. To the extent permitted by law, the authors are not liable for losses or damages related to its use. See sections 15 and 16 of the GNU General Public License v3.0.';

  @override
  String get recoveryCode_title => 'Recovery code';

  @override
  String recoveryCode_made(String date) {
    return 'Your recovery code was made on $date.';
  }

  @override
  String get recoveryCode_hint => 'A new code replaces the current one. The old code stops working here now, and on your other devices after their next sync.';

  @override
  String get recoveryCode_make => 'Make a new code';

  @override
  String get recoveryCode_saveButton => 'Save the new code';

  @override
  String get recoveryCode_done => 'New recovery code saved.';

  @override
  String get login_code_continue => 'Continue';

  @override
  String get nav_sync => 'Sync';

  @override
  String get sync_now => 'Sync now';

  @override
  String get sync_running => 'Syncing...';

  @override
  String get sync_cancelling => 'Cancelling...';

  @override
  String sync_finished(int received, int sent) {
    return 'Sync finished: $received changes received, $sent sent.';
  }

  @override
  String get sync_pending => 'Changes to send';

  @override
  String get sync_devicesWithChanges => 'Devices with changes';

  @override
  String get sync_device => 'This device';

  @override
  String get firstLaunch_title => 'Where do you want to keep your data?';

  @override
  String get firstLaunch_hint => 'For now, your data is only on this device. If you lose the device or uninstall the app, you can lose your data.';

  @override
  String get firstLaunch_choices => 'Choose one';

  @override
  String get firstLaunch_oneDevice => 'Only on this device';

  @override
  String get firstLaunch_oneDeviceHint => 'Save an encrypted backup file, for example on a USB drive';

  @override
  String get firstLaunch_backup => 'Save a backup';

  @override
  String get firstLaunch_severalDevices => 'On several devices';

  @override
  String get firstLaunch_severalDevicesHint => 'Sync with a free online service or your own NAS';

  @override
  String get firstLaunch_sync => 'Set up sync';

  @override
  String get firstLaunch_later => 'Later';

  @override
  String get sync_account => 'Sync between devices';

  @override
  String get sync_accountHint => 'Your data is encrypted before it leaves this device.';

  @override
  String get sync_preset => 'Where do you want to keep your data?';

  @override
  String get sync_address => 'Server address';

  @override
  String get sync_user => 'User name';

  @override
  String get sync_password => 'Password';

  @override
  String get sync_certificate => 'Trusted certificate';

  @override
  String get sync_saveAccount => 'Connect';

  @override
  String get sync_changeAccount => 'Change';

  @override
  String get sync_removeAccount => 'Remove';

  @override
  String get sync_removeAccountTitle => 'Stop syncing this device?';

  @override
  String get sync_removeAccountMessage => 'This device stops syncing. The data on the server and on this device stays.';

  @override
  String get sync_accountRemoved => 'This device no longer syncs.';

  @override
  String get sync_otherKey => 'Data of another password';

  @override
  String get sync_otherKeyWarning => 'This server holds data locked with another password. Enter the password of your other device to join it. This device then uses that password. Its current password, recovery code and agent tokens stop working. Its data stays and is sent on the next sync.';

  @override
  String get sync_otherKeyPassword => 'Password of your other device';

  @override
  String get sync_otherKeyDone => 'This device now uses the password of your other device.';

  @override
  String get backup_statusSaved => 'Backed up';

  @override
  String get backup_statusUnsaved => 'Not backed up';

  @override
  String get backup_statusNone => 'No backup yet. Click to choose where to save it.';

  @override
  String backup_statusMissing(String path) {
    return 'The last backup is no longer at $path. Click to choose where to save a new one.';
  }

  @override
  String backup_statusDate(String date) {
    return 'Last backup: $date. Click to update the file.';
  }

  @override
  String get sync_statusSynced => 'Synced';

  @override
  String get sync_statusUnsynced => 'Not synced';

  @override
  String get sync_statusOff => 'Sync off';

  @override
  String get sync_statusRejected => 'Login rejected';

  @override
  String get sync_statusRejectedDetails => 'The server rejected the sync login. Open Sync to update the account.';

  @override
  String get sync_statusUnreachable => 'Server unreachable';

  @override
  String get sync_statusUnreachableDetails => 'The server did not answer. Checks are paused until a sync succeeds.';

  @override
  String sync_statusDetails(int pending, int devices) {
    return '$pending changes to send, $devices devices with changes';
  }

  @override
  String get certificate_title => 'Untrusted certificate';

  @override
  String certificate_message(String fingerprint) {
    return 'This system does not trust the certificate of the server. Compare its SHA-256 fingerprint with the certificate on the server:\n\n$fingerprint';
  }

  @override
  String get certificate_trust => 'Trust';

  @override
  String get sync_preset_koofr => 'Koofr (European, free, suggested)';

  @override
  String get sync_preset_synology => 'Synology NAS';

  @override
  String get sync_preset_other => 'Other WebDAV server';

  @override
  String get sync_koofrAccountTitle => '1. Create a Koofr account';

  @override
  String get sync_koofrAccountText => 'Koofr is an online storage service. The free plan is enough. Already have an account? Go to step 2.';

  @override
  String get sync_koofrAccountButton => 'Create account';

  @override
  String get sync_koofrPasswordTitle => '2. Create a password for Carbonado';

  @override
  String get sync_koofrPasswordText => 'In Koofr, type a name, for example Carbonado, and generate the password. Copy it: this is not your Koofr password.';

  @override
  String get sync_koofrPasswordButton => 'Open Koofr';

  @override
  String get sync_koofrEmail => 'Koofr email';

  @override
  String get sync_koofrPassword => 'Generated password';

  @override
  String get sync_synologyHint => 'First install the WebDAV Server package on the NAS and turn on HTTPS.';

  @override
  String get sync_nasAddress => 'NAS address';

  @override
  String get sync_nasAddressHint => '192.168.1.20';

  @override
  String get sync_sharedFolder => 'Shared folder';

  @override
  String get sync_otherHint => 'Enter the full address of a WebDAV folder. If the server has app passwords, use one. With http://, your user name and password are not encrypted on the network.';

  @override
  String get sync_connect => 'Connect this device';

  @override
  String get sync_connectHint => 'Checks the account and starts the first sync.';

  @override
  String get sync_koofrConnectHint => 'Creates the folder carbonado in Koofr and starts the first sync.';

  @override
  String get sync_addressHint => 'Where your synced data is kept';

  @override
  String get sync_userHint => 'Used to sign in to the server';

  @override
  String get sync_passwordHint => 'The password of this user on the server';

  @override
  String get sync_certificateHint => 'You chose to trust this certificate';

  @override
  String get sync_sharedFolderHint => 'A folder that already exists on the NAS';

  @override
  String get sync_koofrEmailHint => 'The email of your Koofr account';

  @override
  String get sync_koofrPasswordHint => 'The password from step 2';

  @override
  String get sync_manageAccount => 'Change or remove';

  @override
  String get sync_manageAccountHint => 'Removing stops the sync. The data on the server and on this device stays.';

  @override
  String get sync_maintenance => 'Maintenance';

  @override
  String get sync_repairHint => 'Uploads what this device has and the server is missing. Use it after moving to a new server.';

  @override
  String get sync_repairButton => 'Repair';

  @override
  String get sync_checkHint => 'Downloads everything and repairs damaged files. Use it when a device reports changes that could not be read.';

  @override
  String get sync_checkButton => 'Check';

  @override
  String get sync_rebuildButton => 'Rebuild';

  @override
  String get login_restore => 'Restore a backup';

  @override
  String get login_restore_hint => 'Choose the backup file. Then enter the password used at the time of the backup, or its recovery code.';

  @override
  String get login_restore_choose => 'Choose the file';

  @override
  String get login_restore_secret => 'Password or recovery code';

  @override
  String get login_restore_button => 'Restore';

  @override
  String get login_join => 'Join my existing data';

  @override
  String get login_join_hint => 'Choose where your data is kept, and enter the password you use on your other device.';

  @override
  String get login_join_button => 'Join';

  @override
  String get sync_repair => 'Repair storage';

  @override
  String get sync_check => 'Full check';

  @override
  String sync_repairFinished(int checked, int uploaded) {
    return 'Repair finished: $checked blocks checked, $uploaded uploaded.';
  }

  @override
  String sync_checkFinished(int checked, int uploaded, int notRepaired) {
    return 'Full check finished: $checked blocks checked, $uploaded uploaded again, $notRepaired not repaired.';
  }

  @override
  String get sync_stepKeys => 'Checking the keys';

  @override
  String get sync_stepHeads => 'Reading the server';

  @override
  String get sync_stepDownload => 'Downloading blocks';

  @override
  String get sync_stepUpload => 'Uploading blocks';

  @override
  String get sync_stepRepair => 'Checking blocks on the server';

  @override
  String get sync_stepCheck => 'Checking all blocks';

  @override
  String sync_progressCount(String step, int done, int total) {
    return '$step: $done of $total';
  }

  @override
  String get sync_localHint => 'Rebuilds the local database of this device from the stored changes. Use it if the data on this device looks wrong.';

  @override
  String get sync_rebuild => 'Rebuild local database';

  @override
  String get sync_rebuildNone => 'The local database matches the stored changes. There is nothing to rebuild.';

  @override
  String get sync_rebuildTitle => 'Replace the local database?';

  @override
  String sync_rebuildMessage(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count values in the local database differ from the stored changes.',
      one: '1 value in the local database differs from the stored changes.',
    );
    return '$_temp0 Replacing sets them to the values of the changes.';
  }

  @override
  String get sync_rebuildConfirm => 'Replace';

  @override
  String get sync_rebuildDone => 'Local database rebuilt.';

  @override
  String get nav_whatsNew => 'What\'s new';

  @override
  String get whatsNew_newDatabase => 'The database has a new version. Update the app on all your devices.';

  @override
  String get whatsNew_v190ArchiveAccount => 'Archive an account that you no longer use, when its balance is 0. Its history stays, and you can restore it later.';

  @override
  String get whatsNew_v190DiscardChanges => 'Discard your latest changes, before they are synced, in the History page.';

  @override
  String get whatsNew_v182Stores => 'The app is now in the Microsoft Store and the Snap Store.';

  @override
  String get whatsNew_v181MoneyColumns => 'Import CSV files with separate Money out and Money in columns.';

  @override
  String get whatsNew_v181Fees => 'Import the fees of a CSV file: choose Money out for the fee column, next to the Amount column.';

  @override
  String get whatsNew_v181SkippedLines => 'The Column mapping window lists the lines that are not imported, with the reason.';

  @override
  String get whatsNew_v180AssetClasses => 'Choose the asset classes of each investment, such as stocks, bonds or real estate.';

  @override
  String get whatsNew_v180Dashboard => 'The Dashboard shows the amount and the percent of each asset class.';

  @override
  String get whatsNew_v180ImportDetection => 'The Import file page finds the columns, the date format and the number format of a CSV file.';

  @override
  String get whatsNew_v180ImportPreview => 'The Column mapping window shows how the transactions will be imported, and how many.';

  @override
  String get whatsNew_v180Reconcile => 'When you reconcile an account, the app shows the difference between the statement and the account.';
}
