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
  String get settings_autoLogoff => 'Auto log off';

  @override
  String get settings_autoLogoffHint => 'Minutes without use before the app logs off. Used on this device only.';

  @override
  String get settings_autoLogoffMinutes => 'Minutes';

  @override
  String get settings_autoLogoffSaved => 'Auto log off saved.';

  @override
  String get settings_ai => 'AI chat';

  @override
  String settings_aiHint(String provider) {
    return 'Ask questions about your budget. Each question is billed by $provider on your key, and the budget data needed for the answer is sent to $provider. These settings are used on this device only.';
  }

  @override
  String get settings_aiProvider => 'Provider';

  @override
  String settings_aiProviderOption(String provider, String retention) {
    return '$provider — $retention';
  }

  @override
  String get settings_aiProviderSaved => 'Provider saved.';

  @override
  String get settings_aiZeroRetentionByDefault => 'zero data retention by default';

  @override
  String get settings_aiZeroRetentionOnRequest => 'zero data retention on request';

  @override
  String settings_aiRetentionWarning(String provider) {
    return '$provider keeps your questions and budget data for 30 days, unless it has accepted a zero retention request for your account. It can also train its models on them, unless you opt out in your $provider account.';
  }

  @override
  String settings_aiPolicy(String date, String url) {
    return 'Data policy checked on $date: $url';
  }

  @override
  String settings_aiPrices(String url) {
    return 'Prices: $url';
  }

  @override
  String settings_aiKey(String provider) {
    return '$provider API key (secret key)';
  }

  @override
  String get settings_aiKeyPresent => 'An API key is saved.';

  @override
  String get settings_aiKeySaved => 'API key saved.';

  @override
  String get settings_aiKeyRemove => 'Remove the key';

  @override
  String get settings_aiKeyRemoveTitle => 'Remove the API key';

  @override
  String settings_aiKeyRemoveMessage(String provider) {
    return 'The chat will not work with $provider until you add a key again. The key itself stays active at $provider.';
  }

  @override
  String get settings_aiKeyRemoved => 'API key removed.';

  @override
  String get settings_aiModel => 'Model';

  @override
  String settings_aiModelsDate(String date) {
    return 'List downloaded on $date.';
  }

  @override
  String get settings_aiModelsEmpty => 'Update the list to choose a model.';

  @override
  String get settings_aiModelsRefresh => 'Update the list';

  @override
  String get settings_aiModelsRefreshed => 'Model list updated.';

  @override
  String get settings_aiModelSaved => 'Model saved.';

  @override
  String settings_aiLimitRange(String label, int min, int max) {
    return '$label ($min to $max)';
  }

  @override
  String get settings_aiLimitTransactions => 'Transactions per lookup';

  @override
  String get settings_aiLimitLookups => 'Lookups per question';

  @override
  String get settings_aiLimitRounds => 'Rounds per question';

  @override
  String get settings_aiLimitSeconds => 'Seconds per question';

  @override
  String get settings_aiLimitsHint => 'To answer, the model looks up the budget, several times if needed. Higher limits can cost more.';

  @override
  String settings_aiLimitInvalid(String label) {
    return 'Not a valid value: $label. No limit was changed.';
  }

  @override
  String get settings_aiLimitsSaved => 'Limits saved.';

  @override
  String get nav_aiChat => 'AI chat';

  @override
  String get aiChat_new => 'New conversation';

  @override
  String get aiChat_empty => 'Ask a question about your budget, for example: “How much did I spend on groceries this month?”';

  @override
  String aiChat_setup(String provider) {
    return 'To use the chat, add a $provider API key and choose a model in the settings.';
  }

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
  String aiChat_tokens(String provider, int input, int cached, int output) {
    return 'Text sent: $input tokens, $cached of them reused from an earlier request\nText received: $output tokens\n\nA token is a small piece of text. $provider bills by token.';
  }

  @override
  String aiChat_notice(String provider) {
    return 'The budget data needed for the answer is sent to $provider. The model can only read your budget. Check its answers: it can be wrong.';
  }

  @override
  String get changePassword_title => 'Change password';

  @override
  String get changePassword_current => 'Current password';

  @override
  String get changePassword_done => 'Password changed.';

  @override
  String get history_tableBudgetSettings => 'Setting';

  @override
  String get history_tableInvestments => 'Holding';

  @override
  String get history_tableInvestmentAmounts => 'Holding amount';

  @override
  String get appbar_dialog_logout_title => 'Confirm Logout';

  @override
  String get appbar_dialog_logout_message => 'Are you sure you want to logout?';

  @override
  String get appbar_dialog_logout => 'Logout';

  @override
  String get login_close => 'Close';

  @override
  String get login_title => 'Carbonado';

  @override
  String get login_button_loggingIn => 'Unlocking...';

  @override
  String get login_button_login => 'Unlock';

  @override
  String login_footer_copyright(int year) {
    return '© $year Carbonado';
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
  String get common_save => 'Save';

  @override
  String get common_edit => 'Edit';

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
  String get column_over => 'Over';

  @override
  String get column_progress => 'Progress';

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
  String get budget_startingBalances => 'Starting balances';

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
  String get budget_leftoverFormula => 'Carry in + starting balances + income − debt − expenses − savings + adjustments';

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
  String get accounts_created => 'Account created.';

  @override
  String get accounts_updated => 'Account updated.';

  @override
  String get accounts_deleted => 'Account deleted.';

  @override
  String get accounts_reconcile => 'Reconcile';

  @override
  String accounts_reconcileTitle(String name) {
    return 'Reconcile $name';
  }

  @override
  String accounts_reconcileMismatch(String statement, String account, String difference) {
    return 'The balances do not match. Statement $statement, account $account, difference $difference. Fix the transactions or add an adjustment.';
  }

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
  String get field_accountType => 'Account type';

  @override
  String get field_institution => 'Institution';

  @override
  String get field_institutionHint => 'Like Fortuneo';

  @override
  String get field_owner => 'Owner';

  @override
  String get field_openingDate => 'Opening date (first deposit)';

  @override
  String get field_priorDeposits => 'Deposits made before Carbonado';

  @override
  String get field_priorDepositsHint => '0 if there are none';

  @override
  String get field_assetClass => 'Asset class';

  @override
  String get field_isin => 'ISIN code (optional)';

  @override
  String get field_amountReceived => 'How much did you receive?';

  @override
  String get accountType_peaExplanation => 'Account for shares and ETFs, with lower tax after 5 years. A withdrawal before that normally closes it.';

  @override
  String get accountType_peaPmeExplanation => 'Like a PEA, for shares of small and medium companies.';

  @override
  String get accountType_ctoExplanation => 'Account for all kinds of investments, with no deposit limit. Gains are taxed.';

  @override
  String get accountType_assuranceVieExplanation => 'Savings contract with an insurer. You can withdraw at any time, and tax is lower after 8 years.';

  @override
  String get accountType_livretExplanation => 'Savings account. The money is available at any time and does not go down.';

  @override
  String get accountType_scpiExplanation => 'Shares in rental property managed by a company. It pays rent, but selling can take time.';

  @override
  String get holdings_open => 'Update the amounts';

  @override
  String holdings_title(String account) {
    return '$account: holdings';
  }

  @override
  String holdings_summary(int count, String month) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count holdings',
      one: '1 holding',
    );
    return '$_temp0 · $month';
  }

  @override
  String get holdings_none => 'No holdings';

  @override
  String get holdings_notEntered => 'no amount entered';

  @override
  String get holdings_empty => 'Add the first holding, like an ETF or a fund.';

  @override
  String get holdings_column => 'Holding';

  @override
  String get holdings_riskColumn => 'Risk';

  @override
  String get holdings_add => 'Add a holding';

  @override
  String get holdings_edit => 'Edit the holding';

  @override
  String get holdings_sold => 'Sold';

  @override
  String get holdings_showSold => 'Show sold holdings';

  @override
  String get holdings_hideSold => 'Hide sold holdings';

  @override
  String get holdings_classRequired => 'Choose an asset class.';

  @override
  String holdings_currentBalance(String amount) {
    return 'Current balance: $amount';
  }

  @override
  String holdings_newBalance(String amount, String adjustment) {
    return 'New balance: $amount (adjustment $adjustment)';
  }

  @override
  String holdings_missing(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count holdings have no amount and count as 0.',
      one: '1 holding has no amount and counts as 0.',
    );
    return '$_temp0';
  }

  @override
  String get holdings_saved => 'Amounts saved.';

  @override
  String get holdings_delete => 'Delete the holding';

  @override
  String holdings_deleteConfirm(String name) {
    return 'Delete \"$name\"? All its past amounts are removed and the balance is calculated again.';
  }

  @override
  String get holdings_deleteSellHint => 'If you sold it, use Sell instead.';

  @override
  String get holdings_sell => 'Sell';

  @override
  String holdings_sellTitle(String name) {
    return 'Sell $name';
  }

  @override
  String get holdings_sellAll => 'Sell everything';

  @override
  String holdings_sellHelp(String month) {
    return 'The sale is recorded in $month. The money goes to the cash of this account.';
  }

  @override
  String get holdings_discardTitle => 'Amounts not saved';

  @override
  String get holdings_discardMessage => 'The amounts you entered are not saved. Continue without saving?';

  @override
  String get holdings_discard => 'Continue without saving';

  @override
  String holdings_deposits(String deposits, String limit, String room) {
    return 'Deposits: $deposits of $limit, $room.';
  }

  @override
  String holdings_depositsShared(String deposits, String limit, String room, String own) {
    return 'Deposits of your accounts that share this limit: $deposits of $limit, $room. In this account: $own.';
  }

  @override
  String holdings_fiveYears(String opened, String date, String status) {
    return 'Opened on $opened. 5 years on $date: $status.';
  }

  @override
  String get holdings_openingDateMissing => 'Add the opening date in the account form to see when it reaches 5 years.';

  @override
  String get holdings_depositsHelp => 'Only transfers from another account count as deposits.';

  @override
  String get allocation_title => 'Allocation';

  @override
  String get allocation_empty => 'To see how your money is split, click Update the amounts on an account of the Investments group.';

  @override
  String get allocation_help => 'Only the amounts entered with Update the amounts count here. An account without holdings is not included.';

  @override
  String get allocation_amountColumn => 'Amount';

  @override
  String get allocation_shareColumn => 'Current';

  @override
  String get allocation_targetColumn => 'Target';

  @override
  String get allocation_investColumn => 'To invest';

  @override
  String get allocation_accountColumn => 'Account';

  @override
  String allocation_share(String percent) {
    return '$percent%';
  }

  @override
  String get allocation_targetMark => 'The vertical line on each bar is your target.';

  @override
  String get allocation_setTarget => 'Set a target';

  @override
  String get allocation_editTarget => 'Edit the target';

  @override
  String get allocation_targetHelp => 'Choose the share of each asset class. The total must be 100%.';

  @override
  String allocation_targetTotal(int percent) {
    return 'Total: $percent%';
  }

  @override
  String get allocation_targetSaved => 'Target saved.';

  @override
  String get allocation_targetMissing => 'Set a target to see how to split the next amount you invest.';

  @override
  String get allocation_investAmount => 'Amount to invest';

  @override
  String get allocation_investHelp => 'The To invest column shows the split that moves you closer to your target. Carbonado does not buy anything.';

  @override
  String get allocation_holdings => 'Where everything is';

  @override
  String get allocation_cushionMissing => 'Safety cushion: it needs an account of type Livret and a full month of expenses.';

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
  String get field_delimiter => 'Delimiter';

  @override
  String get field_encoding => 'Encoding';

  @override
  String get field_skipLines => 'Header lines to skip';

  @override
  String get field_dateColumn => 'Date column';

  @override
  String get field_dateFormat => 'Date format';

  @override
  String get field_dateFormatHint => 'Like dd/MM/yyyy';

  @override
  String get field_amountColumn => 'Amount column';

  @override
  String get field_amountColumnHint => 'Negative is money out';

  @override
  String get field_decimalSeparator => 'Decimal separator';

  @override
  String get field_invertSign => 'Invert amounts';

  @override
  String get field_payeeColumns => 'Payee columns';

  @override
  String get field_notesColumns => 'Notes columns';

  @override
  String get field_columnsHint => 'Like 2,3';

  @override
  String get field_transferAccount => 'Transfer account';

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
    return 'Column mapping of $account';
  }

  @override
  String get import_profileSaved => 'Column mapping saved.';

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
      other: '$count lines could not be read.',
      one: '1 line could not be read.',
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
  String get import_noSample => 'Import a file to see its first lines here.';

  @override
  String get import_dateColumnRequired => 'Enter the date column.';

  @override
  String get import_encodingUtf8 => 'UTF-8';

  @override
  String get import_encodingLatin1 => 'Latin-1';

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
  String get import_sectionFile => 'File';

  @override
  String get import_sectionColumns => 'Columns';

  @override
  String get import_amountColumnRequired => 'Enter the amount column.';

  @override
  String get import_possibleDuplicate => 'Possible duplicate';

  @override
  String import_duplicateOf(String date, String payee) {
    return '$date $payee';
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
  String get login_missingPassword_hint => 'Your data is here, but its password file is missing. Enter your recovery code and choose a new password, or join your data from WebDAV.';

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
  String get sync_account => 'WebDAV account';

  @override
  String get sync_accountHint => 'A WebDAV folder that all your devices can reach, for example on Nextcloud or a NAS. Use an app password, not your main password.';

  @override
  String get sync_preset => 'Provider';

  @override
  String get sync_address => 'Server address';

  @override
  String get sync_user => 'User name';

  @override
  String get sync_appPassword => 'App password';

  @override
  String get sync_certificate => 'Trusted certificate';

  @override
  String get sync_saveAccount => 'Save account';

  @override
  String get sync_accountSaved => 'WebDAV account saved.';

  @override
  String get sync_changeAccount => 'Change';

  @override
  String get sync_removeAccount => 'Remove';

  @override
  String get sync_removeAccountTitle => 'Remove the WebDAV account?';

  @override
  String get sync_removeAccountMessage => 'This device stops syncing. The data on the server and on this device stays.';

  @override
  String get sync_accountRemoved => 'WebDAV account removed.';

  @override
  String get sync_otherKey => 'Data of another password';

  @override
  String get sync_otherKeyWarning => 'This server holds data locked with another password. Enter the password of your other device to join it. This device then uses that password. Its current password, recovery code and agent tokens stop working. Its data stays and is sent on the next sync.';

  @override
  String get sync_otherKeyPassword => 'Password of your other device';

  @override
  String get sync_otherKeyButton => 'Join this data';

  @override
  String get sync_otherKeyDone => 'This device now uses the password of your other device.';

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
  String get sync_preset_nextcloud => 'Nextcloud';

  @override
  String get sync_preset_koofr => 'Koofr';

  @override
  String get sync_preset_kdrive => 'kDrive';

  @override
  String get sync_preset_pcloudEu => 'pCloud (Europe)';

  @override
  String get sync_preset_pcloudUs => 'pCloud (United States)';

  @override
  String get sync_preset_synology => 'Synology NAS';

  @override
  String get login_join => 'Join my existing data';

  @override
  String get login_join_hint => 'Enter your WebDAV account and the password you use on your other device.';

  @override
  String get login_join_button => 'Join';

  @override
  String get sync_server => 'Server files';

  @override
  String get sync_serverHint => 'Use these after moving to a new server, or when a device reports changes that could not be read. Repair storage uploads what this device has and the server is missing. Full check downloads everything and repairs damaged files.';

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
  String get sync_local => 'Local database';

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
}
