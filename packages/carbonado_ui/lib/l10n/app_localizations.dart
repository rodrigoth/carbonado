import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr')
  ];

  /// No description provided for @statusBar_version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get statusBar_version;

  /// No description provided for @nav_settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get nav_settings;

  /// No description provided for @nav_groupApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get nav_groupApp;

  /// No description provided for @settings_autoLogoff.
  ///
  /// In en, this message translates to:
  /// **'Auto log off'**
  String get settings_autoLogoff;

  /// No description provided for @settings_autoLogoffHint.
  ///
  /// In en, this message translates to:
  /// **'Minutes without use before the app logs off. Used on this device only.'**
  String get settings_autoLogoffHint;

  /// No description provided for @settings_autoLogoffMinutes.
  ///
  /// In en, this message translates to:
  /// **'Minutes'**
  String get settings_autoLogoffMinutes;

  /// No description provided for @settings_autoLogoffSaved.
  ///
  /// In en, this message translates to:
  /// **'Auto log off saved.'**
  String get settings_autoLogoffSaved;

  /// No description provided for @settings_ai.
  ///
  /// In en, this message translates to:
  /// **'AI chat'**
  String get settings_ai;

  /// No description provided for @settings_aiHint.
  ///
  /// In en, this message translates to:
  /// **'Ask questions about your budget. Each question is billed by {provider} on your key, and the budget data needed for the answer is sent to {provider}. These settings are used on this device only.'**
  String settings_aiHint(String provider);

  /// No description provided for @settings_aiProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get settings_aiProvider;

  /// No description provided for @settings_aiProviderOption.
  ///
  /// In en, this message translates to:
  /// **'{provider} — {retention}'**
  String settings_aiProviderOption(String provider, String retention);

  /// No description provided for @settings_aiProviderSaved.
  ///
  /// In en, this message translates to:
  /// **'Provider saved.'**
  String get settings_aiProviderSaved;

  /// No description provided for @settings_aiZeroRetentionByDefault.
  ///
  /// In en, this message translates to:
  /// **'zero data retention by default'**
  String get settings_aiZeroRetentionByDefault;

  /// No description provided for @settings_aiZeroRetentionOnRequest.
  ///
  /// In en, this message translates to:
  /// **'zero data retention on request'**
  String get settings_aiZeroRetentionOnRequest;

  /// No description provided for @settings_aiRetentionWarning.
  ///
  /// In en, this message translates to:
  /// **'{provider} keeps your questions and budget data for 30 days, unless it has accepted a zero retention request for your account. It can also train its models on them, unless you opt out in your {provider} account.'**
  String settings_aiRetentionWarning(String provider);

  /// No description provided for @settings_aiPolicy.
  ///
  /// In en, this message translates to:
  /// **'Data policy checked on {date}: {url}'**
  String settings_aiPolicy(String date, String url);

  /// No description provided for @settings_aiPrices.
  ///
  /// In en, this message translates to:
  /// **'Prices: {url}'**
  String settings_aiPrices(String url);

  /// No description provided for @settings_aiKey.
  ///
  /// In en, this message translates to:
  /// **'{provider} API key (secret key)'**
  String settings_aiKey(String provider);

  /// No description provided for @settings_aiKeyPresent.
  ///
  /// In en, this message translates to:
  /// **'An API key is saved.'**
  String get settings_aiKeyPresent;

  /// No description provided for @settings_aiKeySaved.
  ///
  /// In en, this message translates to:
  /// **'API key saved.'**
  String get settings_aiKeySaved;

  /// No description provided for @settings_aiKeyRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove the key'**
  String get settings_aiKeyRemove;

  /// No description provided for @settings_aiKeyRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the API key'**
  String get settings_aiKeyRemoveTitle;

  /// No description provided for @settings_aiKeyRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'The chat will not work with {provider} until you add a key again. The key itself stays active at {provider}.'**
  String settings_aiKeyRemoveMessage(String provider);

  /// No description provided for @settings_aiKeyRemoved.
  ///
  /// In en, this message translates to:
  /// **'API key removed.'**
  String get settings_aiKeyRemoved;

  /// No description provided for @settings_aiModel.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get settings_aiModel;

  /// No description provided for @settings_aiModelsDate.
  ///
  /// In en, this message translates to:
  /// **'List downloaded on {date}.'**
  String settings_aiModelsDate(String date);

  /// No description provided for @settings_aiModelsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Update the list to choose a model.'**
  String get settings_aiModelsEmpty;

  /// No description provided for @settings_aiModelsRefresh.
  ///
  /// In en, this message translates to:
  /// **'Update the list'**
  String get settings_aiModelsRefresh;

  /// No description provided for @settings_aiModelsRefreshed.
  ///
  /// In en, this message translates to:
  /// **'Model list updated.'**
  String get settings_aiModelsRefreshed;

  /// No description provided for @settings_aiModelSaved.
  ///
  /// In en, this message translates to:
  /// **'Model saved.'**
  String get settings_aiModelSaved;

  /// No description provided for @settings_aiLimitRange.
  ///
  /// In en, this message translates to:
  /// **'{label} ({min} to {max})'**
  String settings_aiLimitRange(String label, int min, int max);

  /// No description provided for @settings_aiLimitTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions per lookup'**
  String get settings_aiLimitTransactions;

  /// No description provided for @settings_aiLimitLookups.
  ///
  /// In en, this message translates to:
  /// **'Lookups per question'**
  String get settings_aiLimitLookups;

  /// No description provided for @settings_aiLimitRounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds per question'**
  String get settings_aiLimitRounds;

  /// No description provided for @settings_aiLimitSeconds.
  ///
  /// In en, this message translates to:
  /// **'Seconds per question'**
  String get settings_aiLimitSeconds;

  /// No description provided for @settings_aiLimitsHint.
  ///
  /// In en, this message translates to:
  /// **'To answer, the model looks up the budget, several times if needed. Higher limits can cost more.'**
  String get settings_aiLimitsHint;

  /// No description provided for @settings_aiLimitInvalid.
  ///
  /// In en, this message translates to:
  /// **'Not a valid value: {label}. No limit was changed.'**
  String settings_aiLimitInvalid(String label);

  /// No description provided for @settings_aiLimitsSaved.
  ///
  /// In en, this message translates to:
  /// **'Limits saved.'**
  String get settings_aiLimitsSaved;

  /// No description provided for @nav_aiChat.
  ///
  /// In en, this message translates to:
  /// **'AI chat'**
  String get nav_aiChat;

  /// No description provided for @aiChat_new.
  ///
  /// In en, this message translates to:
  /// **'New conversation'**
  String get aiChat_new;

  /// No description provided for @aiChat_empty.
  ///
  /// In en, this message translates to:
  /// **'Ask a question about your budget, for example: “How much did I spend on groceries this month?”'**
  String get aiChat_empty;

  /// No description provided for @aiChat_setup.
  ///
  /// In en, this message translates to:
  /// **'To use the chat, add a {provider} API key and choose a model in the settings.'**
  String aiChat_setup(String provider);

  /// No description provided for @aiChat_openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open the settings'**
  String get aiChat_openSettings;

  /// No description provided for @aiChat_question.
  ///
  /// In en, this message translates to:
  /// **'Your question'**
  String get aiChat_question;

  /// No description provided for @aiChat_send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get aiChat_send;

  /// No description provided for @aiChat_waiting.
  ///
  /// In en, this message translates to:
  /// **'The model is looking through your budget…'**
  String get aiChat_waiting;

  /// No description provided for @aiChat_usage.
  ///
  /// In en, this message translates to:
  /// **'Usage of this answer'**
  String get aiChat_usage;

  /// No description provided for @aiChat_tokens.
  ///
  /// In en, this message translates to:
  /// **'Text sent: {input} tokens, {cached} of them reused from an earlier request\nText received: {output} tokens\n\nA token is a small piece of text. {provider} bills by token.'**
  String aiChat_tokens(String provider, int input, int cached, int output);

  /// No description provided for @aiChat_notice.
  ///
  /// In en, this message translates to:
  /// **'The budget data needed for the answer is sent to {provider}. The model can only read your budget. Check its answers: it can be wrong.'**
  String aiChat_notice(String provider);

  /// No description provided for @changePassword_title.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword_title;

  /// No description provided for @changePassword_current.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get changePassword_current;

  /// No description provided for @changePassword_done.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get changePassword_done;

  /// No description provided for @history_tableBudgetSettings.
  ///
  /// In en, this message translates to:
  /// **'Setting'**
  String get history_tableBudgetSettings;

  /// No description provided for @history_tableInvestments.
  ///
  /// In en, this message translates to:
  /// **'Holding'**
  String get history_tableInvestments;

  /// No description provided for @history_tableInvestmentAmounts.
  ///
  /// In en, this message translates to:
  /// **'Holding amount'**
  String get history_tableInvestmentAmounts;

  /// Logout confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Confirm Logout'**
  String get appbar_dialog_logout_title;

  /// Logout confirmation message
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get appbar_dialog_logout_message;

  /// Logout button label
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get appbar_dialog_logout;

  /// Close window button tooltip
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get login_close;

  /// Title of login screen
  ///
  /// In en, this message translates to:
  /// **'Carbonado'**
  String get login_title;

  /// Shown during login process
  ///
  /// In en, this message translates to:
  /// **'Unlocking...'**
  String get login_button_loggingIn;

  /// Login button label
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get login_button_login;

  /// Footer copyright text
  ///
  /// In en, this message translates to:
  /// **'© {year} Carbonado'**
  String login_footer_copyright(int year);

  /// Generic cancel button label.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get common_cancel;

  /// Generic close button label.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get common_close;

  /// No description provided for @nav_groupBudget.
  ///
  /// In en, this message translates to:
  /// **'Budget'**
  String get nav_groupBudget;

  /// No description provided for @nav_groupManage.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get nav_groupManage;

  /// No description provided for @nav_groupData.
  ///
  /// In en, this message translates to:
  /// **'Data'**
  String get nav_groupData;

  /// No description provided for @nav_dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get nav_dashboard;

  /// No description provided for @nav_budget.
  ///
  /// In en, this message translates to:
  /// **'Monthly budget'**
  String get nav_budget;

  /// No description provided for @nav_transactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions'**
  String get nav_transactions;

  /// No description provided for @nav_accounts.
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get nav_accounts;

  /// No description provided for @nav_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get nav_categories;

  /// No description provided for @nav_history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get nav_history;

  /// No description provided for @common_save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get common_save;

  /// No description provided for @common_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get common_edit;

  /// No description provided for @common_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get common_delete;

  /// No description provided for @common_yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get common_yes;

  /// No description provided for @common_no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get common_no;

  /// No description provided for @common_actionFailed.
  ///
  /// In en, this message translates to:
  /// **'The action failed. See the log for details.'**
  String get common_actionFailed;

  /// No description provided for @categoryType_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get categoryType_income;

  /// No description provided for @categoryType_debt.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get categoryType_debt;

  /// No description provided for @categoryType_expense.
  ///
  /// In en, this message translates to:
  /// **'Expense'**
  String get categoryType_expense;

  /// No description provided for @categoryType_saving.
  ///
  /// In en, this message translates to:
  /// **'Saving'**
  String get categoryType_saving;

  /// No description provided for @field_name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get field_name;

  /// No description provided for @field_type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get field_type;

  /// No description provided for @field_recurrent.
  ///
  /// In en, this message translates to:
  /// **'Copy the plan to the next month'**
  String get field_recurrent;

  /// No description provided for @field_initialBalance.
  ///
  /// In en, this message translates to:
  /// **'Initial balance'**
  String get field_initialBalance;

  /// No description provided for @field_startDate.
  ///
  /// In en, this message translates to:
  /// **'Start date'**
  String get field_startDate;

  /// No description provided for @field_onBudget.
  ///
  /// In en, this message translates to:
  /// **'Current account'**
  String get field_onBudget;

  /// No description provided for @field_showInBudget.
  ///
  /// In en, this message translates to:
  /// **'Show in budget'**
  String get field_showInBudget;

  /// No description provided for @field_closingDay.
  ///
  /// In en, this message translates to:
  /// **'Closing day'**
  String get field_closingDay;

  /// No description provided for @field_closingDayHint.
  ///
  /// In en, this message translates to:
  /// **'1 to 31, optional'**
  String get field_closingDayHint;

  /// No description provided for @field_statementBalance.
  ///
  /// In en, this message translates to:
  /// **'Statement balance'**
  String get field_statementBalance;

  /// No description provided for @field_statementDate.
  ///
  /// In en, this message translates to:
  /// **'Statement date'**
  String get field_statementDate;

  /// No description provided for @field_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get field_amount;

  /// No description provided for @field_amountHint.
  ///
  /// In en, this message translates to:
  /// **'Negative is money out, like -12.50'**
  String get field_amountHint;

  /// No description provided for @field_transferAmountHint.
  ///
  /// In en, this message translates to:
  /// **'Positive amount, like 100.00'**
  String get field_transferAmountHint;

  /// No description provided for @field_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get field_date;

  /// No description provided for @field_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get field_category;

  /// No description provided for @field_note.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get field_note;

  /// No description provided for @field_icon.
  ///
  /// In en, this message translates to:
  /// **'Icon'**
  String get field_icon;

  /// No description provided for @field_color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get field_color;

  /// No description provided for @field_payee.
  ///
  /// In en, this message translates to:
  /// **'Payee'**
  String get field_payee;

  /// No description provided for @field_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get field_notes;

  /// No description provided for @field_budgetMonth.
  ///
  /// In en, this message translates to:
  /// **'Budget month'**
  String get field_budgetMonth;

  /// No description provided for @field_budgetMonthHint.
  ///
  /// In en, this message translates to:
  /// **'From the date'**
  String get field_budgetMonthHint;

  /// No description provided for @field_budgetMonthPick.
  ///
  /// In en, this message translates to:
  /// **'Pick a month'**
  String get field_budgetMonthPick;

  /// No description provided for @field_budgetMonthClear.
  ///
  /// In en, this message translates to:
  /// **'Use the date'**
  String get field_budgetMonthClear;

  /// No description provided for @monthPicker_previousYear.
  ///
  /// In en, this message translates to:
  /// **'Previous year'**
  String get monthPicker_previousYear;

  /// No description provided for @monthPicker_nextYear.
  ///
  /// In en, this message translates to:
  /// **'Next year'**
  String get monthPicker_nextYear;

  /// No description provided for @field_from.
  ///
  /// In en, this message translates to:
  /// **'From account'**
  String get field_from;

  /// No description provided for @field_to.
  ///
  /// In en, this message translates to:
  /// **'To account'**
  String get field_to;

  /// No description provided for @column_recurrent.
  ///
  /// In en, this message translates to:
  /// **'Recurrent'**
  String get column_recurrent;

  /// No description provided for @column_category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get column_category;

  /// No description provided for @column_planned.
  ///
  /// In en, this message translates to:
  /// **'Planned'**
  String get column_planned;

  /// No description provided for @column_real.
  ///
  /// In en, this message translates to:
  /// **'Real'**
  String get column_real;

  /// No description provided for @column_remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get column_remaining;

  /// No description provided for @column_over.
  ///
  /// In en, this message translates to:
  /// **'Over'**
  String get column_over;

  /// No description provided for @column_progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get column_progress;

  /// No description provided for @column_when.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get column_when;

  /// No description provided for @column_who.
  ///
  /// In en, this message translates to:
  /// **'Who'**
  String get column_who;

  /// No description provided for @column_what.
  ///
  /// In en, this message translates to:
  /// **'What'**
  String get column_what;

  /// No description provided for @budget_previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get budget_previousMonth;

  /// No description provided for @budget_nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get budget_nextMonth;

  /// No description provided for @budget_copyPlans.
  ///
  /// In en, this message translates to:
  /// **'Copy plans from last month'**
  String get budget_copyPlans;

  /// No description provided for @budget_plansCopied.
  ///
  /// In en, this message translates to:
  /// **'Plans copied: {count}.'**
  String budget_plansCopied(int count);

  /// No description provided for @budget_carryIn.
  ///
  /// In en, this message translates to:
  /// **'Carry in'**
  String get budget_carryIn;

  /// No description provided for @budget_startingBalances.
  ///
  /// In en, this message translates to:
  /// **'Starting balances'**
  String get budget_startingBalances;

  /// No description provided for @budget_income.
  ///
  /// In en, this message translates to:
  /// **'Income'**
  String get budget_income;

  /// No description provided for @budget_debt.
  ///
  /// In en, this message translates to:
  /// **'Debt'**
  String get budget_debt;

  /// No description provided for @budget_expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get budget_expenses;

  /// No description provided for @budget_savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get budget_savings;

  /// No description provided for @budget_adjustments.
  ///
  /// In en, this message translates to:
  /// **'Adjustments'**
  String get budget_adjustments;

  /// No description provided for @budget_leftover.
  ///
  /// In en, this message translates to:
  /// **'Leftover'**
  String get budget_leftover;

  /// No description provided for @budget_leftoverFormula.
  ///
  /// In en, this message translates to:
  /// **'Carry in + starting balances + income − debt − expenses − savings + adjustments'**
  String get budget_leftoverFormula;

  /// No description provided for @budget_noCategories.
  ///
  /// In en, this message translates to:
  /// **'No categories of this type.'**
  String get budget_noCategories;

  /// No description provided for @budget_sectionTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} ({count})'**
  String budget_sectionTitle(String type, int count);

  /// No description provided for @budget_sectionTotals.
  ///
  /// In en, this message translates to:
  /// **'Planned {planned} · Real {real} · Remaining {remaining}'**
  String budget_sectionTotals(String planned, String real, String remaining);

  /// No description provided for @budget_percent.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String budget_percent(int percent);

  /// No description provided for @transactions_add.
  ///
  /// In en, this message translates to:
  /// **'Add transaction'**
  String get transactions_add;

  /// No description provided for @transactions_addTo.
  ///
  /// In en, this message translates to:
  /// **'Add transaction to {account}'**
  String transactions_addTo(String account);

  /// No description provided for @transactions_addTransfer.
  ///
  /// In en, this message translates to:
  /// **'Add transfer'**
  String get transactions_addTransfer;

  /// No description provided for @transactions_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit transaction'**
  String get transactions_edit;

  /// No description provided for @transactions_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete transaction'**
  String get transactions_delete;

  /// No description provided for @transactions_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this transaction?'**
  String get transactions_deleteConfirm;

  /// No description provided for @transactions_deleteTransferConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete this transfer? Both sides are deleted.'**
  String get transactions_deleteTransferConfirm;

  /// No description provided for @transactions_created.
  ///
  /// In en, this message translates to:
  /// **'Transaction created.'**
  String get transactions_created;

  /// No description provided for @transactions_transferCreated.
  ///
  /// In en, this message translates to:
  /// **'Transfer created.'**
  String get transactions_transferCreated;

  /// No description provided for @transactions_updated.
  ///
  /// In en, this message translates to:
  /// **'Transaction updated.'**
  String get transactions_updated;

  /// No description provided for @transactions_deleted.
  ///
  /// In en, this message translates to:
  /// **'Transaction deleted.'**
  String get transactions_deleted;

  /// No description provided for @transactions_unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get transactions_unlock;

  /// No description provided for @transactions_unlocked.
  ///
  /// In en, this message translates to:
  /// **'Transaction unlocked.'**
  String get transactions_unlocked;

  /// No description provided for @transactions_locked.
  ///
  /// In en, this message translates to:
  /// **'Reconciled. Unlock it to change the amount or date, or to delete it.'**
  String get transactions_locked;

  /// No description provided for @transactions_lockedNotice.
  ///
  /// In en, this message translates to:
  /// **'This transaction is reconciled. The amount and date are locked.'**
  String get transactions_lockedNotice;

  /// No description provided for @transactions_noAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account first.'**
  String get transactions_noAccount;

  /// No description provided for @transactions_empty.
  ///
  /// In en, this message translates to:
  /// **'No transactions.'**
  String get transactions_empty;

  /// No description provided for @transactions_noMatch.
  ///
  /// In en, this message translates to:
  /// **'No transactions match the filters.'**
  String get transactions_noMatch;

  /// No description provided for @transactions_search.
  ///
  /// In en, this message translates to:
  /// **'Search transactions'**
  String get transactions_search;

  /// No description provided for @transactions_allYears.
  ///
  /// In en, this message translates to:
  /// **'All years'**
  String get transactions_allYears;

  /// No description provided for @transactions_allMonths.
  ///
  /// In en, this message translates to:
  /// **'All months'**
  String get transactions_allMonths;

  /// No description provided for @transactions_allAccounts.
  ///
  /// In en, this message translates to:
  /// **'All accounts'**
  String get transactions_allAccounts;

  /// No description provided for @transactions_allCategories.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get transactions_allCategories;

  /// No description provided for @transactions_balance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get transactions_balance;

  /// No description provided for @transactions_unreconciled.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All reconciled} =1{1 unreconciled} other{{count} unreconciled}}'**
  String transactions_unreconciled(int count);

  /// No description provided for @transactions_reconciledThrough.
  ///
  /// In en, this message translates to:
  /// **'Reconciled through {date}'**
  String transactions_reconciledThrough(String date);

  /// No description provided for @transactions_transferTo.
  ///
  /// In en, this message translates to:
  /// **'Transfer to {account}'**
  String transactions_transferTo(String account);

  /// No description provided for @transactions_transferFrom.
  ///
  /// In en, this message translates to:
  /// **'Transfer from {account}'**
  String transactions_transferFrom(String account);

  /// No description provided for @transactions_budgetMonth.
  ///
  /// In en, this message translates to:
  /// **'Budget {month}'**
  String transactions_budgetMonth(String month);

  /// No description provided for @accounts_add.
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get accounts_add;

  /// No description provided for @accounts_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit account'**
  String get accounts_edit;

  /// No description provided for @accounts_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get accounts_delete;

  /// No description provided for @accounts_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete account \"{name}\"?'**
  String accounts_deleteConfirm(String name);

  /// No description provided for @accounts_created.
  ///
  /// In en, this message translates to:
  /// **'Account created.'**
  String get accounts_created;

  /// No description provided for @accounts_updated.
  ///
  /// In en, this message translates to:
  /// **'Account updated.'**
  String get accounts_updated;

  /// No description provided for @accounts_deleted.
  ///
  /// In en, this message translates to:
  /// **'Account deleted.'**
  String get accounts_deleted;

  /// No description provided for @accounts_reconcile.
  ///
  /// In en, this message translates to:
  /// **'Reconcile'**
  String get accounts_reconcile;

  /// No description provided for @accounts_reconcileTitle.
  ///
  /// In en, this message translates to:
  /// **'Reconcile {name}'**
  String accounts_reconcileTitle(String name);

  /// No description provided for @accounts_reconcileMismatch.
  ///
  /// In en, this message translates to:
  /// **'The balances do not match. Statement {statement}, account {account}, difference {difference}. Fix the transactions or add an adjustment.'**
  String accounts_reconcileMismatch(String statement, String account, String difference);

  /// No description provided for @accounts_addAdjustment.
  ///
  /// In en, this message translates to:
  /// **'Add adjustment'**
  String get accounts_addAdjustment;

  /// No description provided for @accounts_reconciled.
  ///
  /// In en, this message translates to:
  /// **'{name} reconciled. Transactions locked: {count}.'**
  String accounts_reconciled(String name, int count);

  /// No description provided for @accounts_reconciledAdjusted.
  ///
  /// In en, this message translates to:
  /// **'{name} reconciled. Transactions locked: {count}. Adjustment added: {amount}.'**
  String accounts_reconciledAdjusted(String name, int count, String amount);

  /// No description provided for @accounts_onBudgetSection.
  ///
  /// In en, this message translates to:
  /// **'Current accounts'**
  String get accounts_onBudgetSection;

  /// No description provided for @accounts_offBudgetSection.
  ///
  /// In en, this message translates to:
  /// **'Investments'**
  String get accounts_offBudgetSection;

  /// No description provided for @accounts_sectionTitle.
  ///
  /// In en, this message translates to:
  /// **'{group} ({count})'**
  String accounts_sectionTitle(String group, int count);

  /// No description provided for @accounts_total.
  ///
  /// In en, this message translates to:
  /// **'{amount} total'**
  String accounts_total(String amount);

  /// No description provided for @accounts_search.
  ///
  /// In en, this message translates to:
  /// **'Search accounts'**
  String get accounts_search;

  /// No description provided for @accounts_sortName.
  ///
  /// In en, this message translates to:
  /// **'Sort by name'**
  String get accounts_sortName;

  /// No description provided for @accounts_sortBalance.
  ///
  /// In en, this message translates to:
  /// **'Sort by balance'**
  String get accounts_sortBalance;

  /// No description provided for @accounts_sortLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Sort by last used'**
  String get accounts_sortLastUsed;

  /// No description provided for @accounts_reconciledThroughLabel.
  ///
  /// In en, this message translates to:
  /// **'Reconciled through'**
  String get accounts_reconciledThroughLabel;

  /// No description provided for @accounts_unreconciledLabel.
  ///
  /// In en, this message translates to:
  /// **'Unreconciled'**
  String get accounts_unreconciledLabel;

  /// No description provided for @accounts_lastImportedLabel.
  ///
  /// In en, this message translates to:
  /// **'Last import'**
  String get accounts_lastImportedLabel;

  /// No description provided for @accounts_closesOn.
  ///
  /// In en, this message translates to:
  /// **'Closes on day {day}'**
  String accounts_closesOn(int day);

  /// No description provided for @accounts_transactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No transactions} =1{1 transaction} other{{count} transactions}}'**
  String accounts_transactions(int count);

  /// No description provided for @accounts_lastUsed.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{used today} =1{used yesterday} other{used {days} days ago}}'**
  String accounts_lastUsed(int days);

  /// No description provided for @accounts_usage.
  ///
  /// In en, this message translates to:
  /// **'{transactions} · {lastUsed}'**
  String accounts_usage(String transactions, String lastUsed);

  /// No description provided for @field_accountType.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get field_accountType;

  /// No description provided for @field_institution.
  ///
  /// In en, this message translates to:
  /// **'Institution'**
  String get field_institution;

  /// No description provided for @field_institutionHint.
  ///
  /// In en, this message translates to:
  /// **'Like Fortuneo'**
  String get field_institutionHint;

  /// No description provided for @field_owner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get field_owner;

  /// No description provided for @field_openingDate.
  ///
  /// In en, this message translates to:
  /// **'Opening date (first deposit)'**
  String get field_openingDate;

  /// No description provided for @field_priorDeposits.
  ///
  /// In en, this message translates to:
  /// **'Deposits made before Carbonado'**
  String get field_priorDeposits;

  /// No description provided for @field_priorDepositsHint.
  ///
  /// In en, this message translates to:
  /// **'0 if there are none'**
  String get field_priorDepositsHint;

  /// No description provided for @field_assetClass.
  ///
  /// In en, this message translates to:
  /// **'Asset class'**
  String get field_assetClass;

  /// No description provided for @field_isin.
  ///
  /// In en, this message translates to:
  /// **'ISIN code (optional)'**
  String get field_isin;

  /// No description provided for @field_amountReceived.
  ///
  /// In en, this message translates to:
  /// **'How much did you receive?'**
  String get field_amountReceived;

  /// No description provided for @accountType_peaExplanation.
  ///
  /// In en, this message translates to:
  /// **'Account for shares and ETFs, with lower tax after 5 years. A withdrawal before that normally closes it.'**
  String get accountType_peaExplanation;

  /// No description provided for @accountType_peaPmeExplanation.
  ///
  /// In en, this message translates to:
  /// **'Like a PEA, for shares of small and medium companies.'**
  String get accountType_peaPmeExplanation;

  /// No description provided for @accountType_ctoExplanation.
  ///
  /// In en, this message translates to:
  /// **'Account for all kinds of investments, with no deposit limit. Gains are taxed.'**
  String get accountType_ctoExplanation;

  /// No description provided for @accountType_assuranceVieExplanation.
  ///
  /// In en, this message translates to:
  /// **'Savings contract with an insurer. You can withdraw at any time, and tax is lower after 8 years.'**
  String get accountType_assuranceVieExplanation;

  /// No description provided for @accountType_livretExplanation.
  ///
  /// In en, this message translates to:
  /// **'Savings account. The money is available at any time and does not go down.'**
  String get accountType_livretExplanation;

  /// No description provided for @accountType_scpiExplanation.
  ///
  /// In en, this message translates to:
  /// **'Shares in rental property managed by a company. It pays rent, but selling can take time.'**
  String get accountType_scpiExplanation;

  /// No description provided for @holdings_open.
  ///
  /// In en, this message translates to:
  /// **'Update the amounts'**
  String get holdings_open;

  /// No description provided for @holdings_title.
  ///
  /// In en, this message translates to:
  /// **'{account}: holdings'**
  String holdings_title(String account);

  /// No description provided for @holdings_summary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 holding} other{{count} holdings}} · {month}'**
  String holdings_summary(int count, String month);

  /// No description provided for @holdings_none.
  ///
  /// In en, this message translates to:
  /// **'No holdings'**
  String get holdings_none;

  /// No description provided for @holdings_notEntered.
  ///
  /// In en, this message translates to:
  /// **'no amount entered'**
  String get holdings_notEntered;

  /// No description provided for @holdings_empty.
  ///
  /// In en, this message translates to:
  /// **'Add the first holding, like an ETF or a fund.'**
  String get holdings_empty;

  /// No description provided for @holdings_column.
  ///
  /// In en, this message translates to:
  /// **'Holding'**
  String get holdings_column;

  /// No description provided for @holdings_riskColumn.
  ///
  /// In en, this message translates to:
  /// **'Risk'**
  String get holdings_riskColumn;

  /// No description provided for @holdings_add.
  ///
  /// In en, this message translates to:
  /// **'Add a holding'**
  String get holdings_add;

  /// No description provided for @holdings_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit the holding'**
  String get holdings_edit;

  /// No description provided for @holdings_sold.
  ///
  /// In en, this message translates to:
  /// **'Sold'**
  String get holdings_sold;

  /// No description provided for @holdings_showSold.
  ///
  /// In en, this message translates to:
  /// **'Show sold holdings'**
  String get holdings_showSold;

  /// No description provided for @holdings_hideSold.
  ///
  /// In en, this message translates to:
  /// **'Hide sold holdings'**
  String get holdings_hideSold;

  /// No description provided for @holdings_classRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose an asset class.'**
  String get holdings_classRequired;

  /// No description provided for @holdings_currentBalance.
  ///
  /// In en, this message translates to:
  /// **'Current balance: {amount}'**
  String holdings_currentBalance(String amount);

  /// No description provided for @holdings_newBalance.
  ///
  /// In en, this message translates to:
  /// **'New balance: {amount} (adjustment {adjustment})'**
  String holdings_newBalance(String amount, String adjustment);

  /// No description provided for @holdings_missing.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 holding has no amount and counts as 0.} other{{count} holdings have no amount and count as 0.}}'**
  String holdings_missing(int count);

  /// No description provided for @holdings_saved.
  ///
  /// In en, this message translates to:
  /// **'Amounts saved.'**
  String get holdings_saved;

  /// No description provided for @holdings_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete the holding'**
  String get holdings_delete;

  /// No description provided for @holdings_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"? All its past amounts are removed and the balance is calculated again.'**
  String holdings_deleteConfirm(String name);

  /// No description provided for @holdings_deleteSellHint.
  ///
  /// In en, this message translates to:
  /// **'If you sold it, use Sell instead.'**
  String get holdings_deleteSellHint;

  /// No description provided for @holdings_sell.
  ///
  /// In en, this message translates to:
  /// **'Sell'**
  String get holdings_sell;

  /// No description provided for @holdings_sellTitle.
  ///
  /// In en, this message translates to:
  /// **'Sell {name}'**
  String holdings_sellTitle(String name);

  /// No description provided for @holdings_sellAll.
  ///
  /// In en, this message translates to:
  /// **'Sell everything'**
  String get holdings_sellAll;

  /// No description provided for @holdings_sellHelp.
  ///
  /// In en, this message translates to:
  /// **'The sale is recorded in {month}. The money goes to the cash of this account.'**
  String holdings_sellHelp(String month);

  /// No description provided for @holdings_discardTitle.
  ///
  /// In en, this message translates to:
  /// **'Amounts not saved'**
  String get holdings_discardTitle;

  /// No description provided for @holdings_discardMessage.
  ///
  /// In en, this message translates to:
  /// **'The amounts you entered are not saved. Continue without saving?'**
  String get holdings_discardMessage;

  /// No description provided for @holdings_discard.
  ///
  /// In en, this message translates to:
  /// **'Continue without saving'**
  String get holdings_discard;

  /// No description provided for @holdings_deposits.
  ///
  /// In en, this message translates to:
  /// **'Deposits: {deposits} of {limit}, {room}.'**
  String holdings_deposits(String deposits, String limit, String room);

  /// No description provided for @holdings_depositsShared.
  ///
  /// In en, this message translates to:
  /// **'Deposits of your accounts that share this limit: {deposits} of {limit}, {room}. In this account: {own}.'**
  String holdings_depositsShared(String deposits, String limit, String room, String own);

  /// No description provided for @holdings_fiveYears.
  ///
  /// In en, this message translates to:
  /// **'Opened on {opened}. 5 years on {date}: {status}.'**
  String holdings_fiveYears(String opened, String date, String status);

  /// No description provided for @holdings_openingDateMissing.
  ///
  /// In en, this message translates to:
  /// **'Add the opening date in the account form to see when it reaches 5 years.'**
  String get holdings_openingDateMissing;

  /// No description provided for @holdings_depositsHelp.
  ///
  /// In en, this message translates to:
  /// **'Only transfers from another account count as deposits.'**
  String get holdings_depositsHelp;

  /// No description provided for @allocation_title.
  ///
  /// In en, this message translates to:
  /// **'Allocation'**
  String get allocation_title;

  /// No description provided for @allocation_empty.
  ///
  /// In en, this message translates to:
  /// **'To see how your money is split, click Update the amounts on an account of the Investments group.'**
  String get allocation_empty;

  /// No description provided for @allocation_help.
  ///
  /// In en, this message translates to:
  /// **'Only the amounts entered with Update the amounts count here. An account without holdings is not included.'**
  String get allocation_help;

  /// No description provided for @allocation_amountColumn.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get allocation_amountColumn;

  /// No description provided for @allocation_shareColumn.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get allocation_shareColumn;

  /// No description provided for @allocation_targetColumn.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get allocation_targetColumn;

  /// No description provided for @allocation_investColumn.
  ///
  /// In en, this message translates to:
  /// **'To invest'**
  String get allocation_investColumn;

  /// No description provided for @allocation_accountColumn.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get allocation_accountColumn;

  /// No description provided for @allocation_share.
  ///
  /// In en, this message translates to:
  /// **'{percent}%'**
  String allocation_share(String percent);

  /// No description provided for @allocation_targetMark.
  ///
  /// In en, this message translates to:
  /// **'The vertical line on each bar is your target.'**
  String get allocation_targetMark;

  /// No description provided for @allocation_setTarget.
  ///
  /// In en, this message translates to:
  /// **'Set a target'**
  String get allocation_setTarget;

  /// No description provided for @allocation_editTarget.
  ///
  /// In en, this message translates to:
  /// **'Edit the target'**
  String get allocation_editTarget;

  /// No description provided for @allocation_targetHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose the share of each asset class. The total must be 100%.'**
  String get allocation_targetHelp;

  /// No description provided for @allocation_targetTotal.
  ///
  /// In en, this message translates to:
  /// **'Total: {percent}%'**
  String allocation_targetTotal(int percent);

  /// No description provided for @allocation_targetSaved.
  ///
  /// In en, this message translates to:
  /// **'Target saved.'**
  String get allocation_targetSaved;

  /// No description provided for @allocation_targetMissing.
  ///
  /// In en, this message translates to:
  /// **'Set a target to see how to split the next amount you invest.'**
  String get allocation_targetMissing;

  /// No description provided for @allocation_investAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to invest'**
  String get allocation_investAmount;

  /// No description provided for @allocation_investHelp.
  ///
  /// In en, this message translates to:
  /// **'The To invest column shows the split that moves you closer to your target. Carbonado does not buy anything.'**
  String get allocation_investHelp;

  /// No description provided for @allocation_holdings.
  ///
  /// In en, this message translates to:
  /// **'Where everything is'**
  String get allocation_holdings;

  /// No description provided for @allocation_cushionMissing.
  ///
  /// In en, this message translates to:
  /// **'Safety cushion: it needs an account of type Livret and a full month of expenses.'**
  String get allocation_cushionMissing;

  /// No description provided for @categories_add.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get categories_add;

  /// No description provided for @categories_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit category'**
  String get categories_edit;

  /// No description provided for @categories_delete.
  ///
  /// In en, this message translates to:
  /// **'Delete category'**
  String get categories_delete;

  /// No description provided for @categories_deleteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete category \"{name}\"?'**
  String categories_deleteConfirm(String name);

  /// No description provided for @categories_sectionTitle.
  ///
  /// In en, this message translates to:
  /// **'{type} ({count})'**
  String categories_sectionTitle(String type, int count);

  /// No description provided for @categories_search.
  ///
  /// In en, this message translates to:
  /// **'Search categories'**
  String get categories_search;

  /// No description provided for @categories_sortName.
  ///
  /// In en, this message translates to:
  /// **'Sort by name'**
  String get categories_sortName;

  /// No description provided for @categories_sortAverage.
  ///
  /// In en, this message translates to:
  /// **'Sort by average'**
  String get categories_sortAverage;

  /// No description provided for @categories_sortLastUsed.
  ///
  /// In en, this message translates to:
  /// **'Sort by last used'**
  String get categories_sortLastUsed;

  /// No description provided for @categories_monthlyAverageLabel.
  ///
  /// In en, this message translates to:
  /// **'Avg / month'**
  String get categories_monthlyAverageLabel;

  /// No description provided for @categories_yearToDateLabel.
  ///
  /// In en, this message translates to:
  /// **'This year'**
  String get categories_yearToDateLabel;

  /// No description provided for @categories_transactions.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No transactions} =1{1 transaction} other{{count} transactions}}'**
  String categories_transactions(int count);

  /// No description provided for @categories_lastUsed.
  ///
  /// In en, this message translates to:
  /// **'{days, plural, =0{used today} =1{used yesterday} other{used {days} days ago}}'**
  String categories_lastUsed(int days);

  /// No description provided for @categories_usage.
  ///
  /// In en, this message translates to:
  /// **'{transactions} · {lastUsed}'**
  String categories_usage(String transactions, String lastUsed);

  /// No description provided for @categories_yearToDate.
  ///
  /// In en, this message translates to:
  /// **'{amount} this year'**
  String categories_yearToDate(String amount);

  /// No description provided for @categories_created.
  ///
  /// In en, this message translates to:
  /// **'Category created.'**
  String get categories_created;

  /// No description provided for @categories_updated.
  ///
  /// In en, this message translates to:
  /// **'Category updated.'**
  String get categories_updated;

  /// No description provided for @categories_deleted.
  ///
  /// In en, this message translates to:
  /// **'Category deleted.'**
  String get categories_deleted;

  /// No description provided for @history_allSources.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get history_allSources;

  /// No description provided for @history_allItems.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get history_allItems;

  /// No description provided for @history_today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get history_today;

  /// No description provided for @history_yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get history_yesterday;

  /// No description provided for @history_when.
  ///
  /// In en, this message translates to:
  /// **'{day} {time}'**
  String history_when(String day, String time);

  /// No description provided for @history_sourceUser.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get history_sourceUser;

  /// No description provided for @history_sourceAgent.
  ///
  /// In en, this message translates to:
  /// **'Agent'**
  String get history_sourceAgent;

  /// No description provided for @history_tableAccounts.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get history_tableAccounts;

  /// No description provided for @history_tableImportProfiles.
  ///
  /// In en, this message translates to:
  /// **'Import profile'**
  String get history_tableImportProfiles;

  /// No description provided for @history_tableCategories.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get history_tableCategories;

  /// No description provided for @history_tablePlans.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get history_tablePlans;

  /// No description provided for @history_tableTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get history_tableTransactions;

  /// No description provided for @history_empty.
  ///
  /// In en, this message translates to:
  /// **'No changes yet.'**
  String get history_empty;

  /// No description provided for @history_itemTitle.
  ///
  /// In en, this message translates to:
  /// **'Changes of {item}'**
  String history_itemTitle(String item);

  /// Greeting on the unlock card
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}.'**
  String login_hint(String name);

  /// Title of the agent tokens dialog and its menu item
  ///
  /// In en, this message translates to:
  /// **'Agent tokens'**
  String get agentTokens_title;

  /// Explanation at the top of the agent tokens dialog
  ///
  /// In en, this message translates to:
  /// **'Agents use a token to run carbonado-cli. Their changes are recorded as agent. On another device, sync both devices before using a new token or after revoking one.'**
  String get agentTokens_intro;

  /// Hint of the agent name field in the agent tokens dialog
  ///
  /// In en, this message translates to:
  /// **'Agent name'**
  String get agentTokens_nameHint;

  /// Button that creates an agent token
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get agentTokens_create;

  /// Shown when there are no agent tokens
  ///
  /// In en, this message translates to:
  /// **'No agent tokens yet.'**
  String get agentTokens_empty;

  /// Notice above a newly created token
  ///
  /// In en, this message translates to:
  /// **'Copy the token now. It is not shown again.'**
  String get agentTokens_copyNow;

  /// Tooltip of the copy token button
  ///
  /// In en, this message translates to:
  /// **'Copy token'**
  String get agentTokens_copy;

  /// Shown after the token is copied
  ///
  /// In en, this message translates to:
  /// **'Token copied.'**
  String get agentTokens_copied;

  /// Creation time of an agent token
  ///
  /// In en, this message translates to:
  /// **'Created {created}'**
  String agentTokens_created(String created);

  /// Button and tooltip that revokes an agent token
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get agentTokens_revoke;

  /// Title of the revoke confirmation
  ///
  /// In en, this message translates to:
  /// **'Revoke token?'**
  String get agentTokens_revokeTitle;

  /// Message of the revoke confirmation
  ///
  /// In en, this message translates to:
  /// **'{name} can no longer use carbonado-cli.'**
  String agentTokens_revokeMessage(String name);

  /// No description provided for @nav_import.
  ///
  /// In en, this message translates to:
  /// **'Import file'**
  String get nav_import;

  /// No description provided for @field_delimiter.
  ///
  /// In en, this message translates to:
  /// **'Delimiter'**
  String get field_delimiter;

  /// No description provided for @field_encoding.
  ///
  /// In en, this message translates to:
  /// **'Encoding'**
  String get field_encoding;

  /// No description provided for @field_skipLines.
  ///
  /// In en, this message translates to:
  /// **'Header lines to skip'**
  String get field_skipLines;

  /// No description provided for @field_dateColumn.
  ///
  /// In en, this message translates to:
  /// **'Date column'**
  String get field_dateColumn;

  /// No description provided for @field_dateFormat.
  ///
  /// In en, this message translates to:
  /// **'Date format'**
  String get field_dateFormat;

  /// No description provided for @field_dateFormatHint.
  ///
  /// In en, this message translates to:
  /// **'Like dd/MM/yyyy'**
  String get field_dateFormatHint;

  /// No description provided for @field_amountColumn.
  ///
  /// In en, this message translates to:
  /// **'Amount column'**
  String get field_amountColumn;

  /// No description provided for @field_amountColumnHint.
  ///
  /// In en, this message translates to:
  /// **'Negative is money out'**
  String get field_amountColumnHint;

  /// No description provided for @field_decimalSeparator.
  ///
  /// In en, this message translates to:
  /// **'Decimal separator'**
  String get field_decimalSeparator;

  /// No description provided for @field_invertSign.
  ///
  /// In en, this message translates to:
  /// **'Invert amounts'**
  String get field_invertSign;

  /// No description provided for @field_payeeColumns.
  ///
  /// In en, this message translates to:
  /// **'Payee columns'**
  String get field_payeeColumns;

  /// No description provided for @field_notesColumns.
  ///
  /// In en, this message translates to:
  /// **'Notes columns'**
  String get field_notesColumns;

  /// No description provided for @field_columnsHint.
  ///
  /// In en, this message translates to:
  /// **'Like 2,3'**
  String get field_columnsHint;

  /// No description provided for @field_transferAccount.
  ///
  /// In en, this message translates to:
  /// **'Transfer account'**
  String get field_transferAccount;

  /// No description provided for @column_date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get column_date;

  /// No description provided for @column_payee.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get column_payee;

  /// No description provided for @column_notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get column_notes;

  /// No description provided for @column_amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get column_amount;

  /// No description provided for @column_duplicates.
  ///
  /// In en, this message translates to:
  /// **'Duplicates'**
  String get column_duplicates;

  /// No description provided for @import_selectAccount.
  ///
  /// In en, this message translates to:
  /// **'Select account'**
  String get import_selectAccount;

  /// No description provided for @import_profile.
  ///
  /// In en, this message translates to:
  /// **'Column mapping'**
  String get import_profile;

  /// No description provided for @import_profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Column mapping of {account}'**
  String import_profileTitle(String account);

  /// No description provided for @import_profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Column mapping saved.'**
  String get import_profileSaved;

  /// No description provided for @import_stage.
  ///
  /// In en, this message translates to:
  /// **'Import CSV'**
  String get import_stage;

  /// No description provided for @import_noAccount.
  ///
  /// In en, this message translates to:
  /// **'Create an account first.'**
  String get import_noAccount;

  /// No description provided for @import_empty.
  ///
  /// In en, this message translates to:
  /// **'No staged rows. Import a CSV file.'**
  String get import_empty;

  /// No description provided for @import_rowCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No entries} =1{1 entry} other{{count} entries}}'**
  String import_rowCount(int count);

  /// No description provided for @import_staged.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No new rows.} =1{1 new row staged.} other{{count} new rows staged.}}'**
  String import_staged(int count);

  /// No description provided for @import_alreadyImportedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} already imported, marked in the list.'**
  String import_alreadyImportedCount(int count);

  /// No description provided for @import_refreshedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} already in the list were updated.'**
  String import_refreshedCount(int count);

  /// No description provided for @import_linesSkipped.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 line could not be read.} other{{count} lines could not be read.}}'**
  String import_linesSkipped(int count);

  /// No description provided for @import_link.
  ///
  /// In en, this message translates to:
  /// **'Link to the existing transaction'**
  String get import_link;

  /// No description provided for @import_linked.
  ///
  /// In en, this message translates to:
  /// **'Row linked to the existing transaction.'**
  String get import_linked;

  /// No description provided for @import_linkTitle.
  ///
  /// In en, this message translates to:
  /// **'Link to a transaction'**
  String get import_linkTitle;

  /// No description provided for @import_linkTransaction.
  ///
  /// In en, this message translates to:
  /// **'Transaction'**
  String get import_linkTransaction;

  /// No description provided for @import_linkChoose.
  ///
  /// In en, this message translates to:
  /// **'Choose a transaction.'**
  String get import_linkChoose;

  /// No description provided for @import_linkHint.
  ///
  /// In en, this message translates to:
  /// **'The transaction takes the date of this row, and its description and notes if empty. A reconciled transaction does not change.'**
  String get import_linkHint;

  /// No description provided for @import_linkOption.
  ///
  /// In en, this message translates to:
  /// **'{date} {payee} {amount}'**
  String import_linkOption(String date, String payee, String amount);

  /// No description provided for @import_discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get import_discard;

  /// No description provided for @import_discardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove this row from the list? Importing the file again brings it back.'**
  String get import_discardConfirm;

  /// No description provided for @import_discarded.
  ///
  /// In en, this message translates to:
  /// **'Row discarded.'**
  String get import_discarded;

  /// No description provided for @import_discardDuplicates.
  ///
  /// In en, this message translates to:
  /// **'Discard duplicates ({count})'**
  String import_discardDuplicates(int count);

  /// No description provided for @import_noCategory.
  ///
  /// In en, this message translates to:
  /// **'No category'**
  String get import_noCategory;

  /// No description provided for @import_noTransfer.
  ///
  /// In en, this message translates to:
  /// **'Not a transfer'**
  String get import_noTransfer;

  /// No description provided for @import_noSample.
  ///
  /// In en, this message translates to:
  /// **'Import a file to see its first lines here.'**
  String get import_noSample;

  /// No description provided for @import_dateColumnRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the date column.'**
  String get import_dateColumnRequired;

  /// No description provided for @import_encodingUtf8.
  ///
  /// In en, this message translates to:
  /// **'UTF-8'**
  String get import_encodingUtf8;

  /// No description provided for @import_encodingLatin1.
  ///
  /// In en, this message translates to:
  /// **'Latin-1'**
  String get import_encodingLatin1;

  /// No description provided for @import_csvFiles.
  ///
  /// In en, this message translates to:
  /// **'CSV files'**
  String get import_csvFiles;

  /// No description provided for @import_allFiles.
  ///
  /// In en, this message translates to:
  /// **'All files'**
  String get import_allFiles;

  /// No description provided for @import_saveAndImport.
  ///
  /// In en, this message translates to:
  /// **'Save and import'**
  String get import_saveAndImport;

  /// No description provided for @import_discardAll.
  ///
  /// In en, this message translates to:
  /// **'Discard all'**
  String get import_discardAll;

  /// No description provided for @import_discardAllConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove all {count} rows of {account} from the list? Importing the file again brings them back.'**
  String import_discardAllConfirm(int count, String account);

  /// No description provided for @import_discardedAll.
  ///
  /// In en, this message translates to:
  /// **'Discarded {count} rows.'**
  String import_discardedAll(int count);

  /// No description provided for @import_sectionFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get import_sectionFile;

  /// No description provided for @import_sectionColumns.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get import_sectionColumns;

  /// No description provided for @import_amountColumnRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the amount column.'**
  String get import_amountColumnRequired;

  /// No description provided for @import_possibleDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Possible duplicate'**
  String get import_possibleDuplicate;

  /// No description provided for @import_duplicateOf.
  ///
  /// In en, this message translates to:
  /// **'{date} {payee}'**
  String import_duplicateOf(String date, String payee);

  /// No description provided for @import_post.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get import_post;

  /// No description provided for @import_postTitle.
  ///
  /// In en, this message translates to:
  /// **'Post transaction'**
  String get import_postTitle;

  /// No description provided for @import_posted.
  ///
  /// In en, this message translates to:
  /// **'Transaction posted.'**
  String get import_posted;

  /// No description provided for @dashboard_year.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get dashboard_year;

  /// No description provided for @dashboard_yearTotals.
  ///
  /// In en, this message translates to:
  /// **'Year totals'**
  String get dashboard_yearTotals;

  /// No description provided for @dashboard_planned.
  ///
  /// In en, this message translates to:
  /// **'Planned {amount}'**
  String dashboard_planned(String amount);

  /// No description provided for @dashboard_monthlyTrend.
  ///
  /// In en, this message translates to:
  /// **'Monthly trend'**
  String get dashboard_monthlyTrend;

  /// No description provided for @dashboard_trendLegend.
  ///
  /// In en, this message translates to:
  /// **'Lighter bars are planned months'**
  String get dashboard_trendLegend;

  /// No description provided for @dashboard_savingsRate.
  ///
  /// In en, this message translates to:
  /// **'Savings rate'**
  String get dashboard_savingsRate;

  /// No description provided for @dashboard_noIncome.
  ///
  /// In en, this message translates to:
  /// **'No income yet'**
  String get dashboard_noIncome;

  /// No description provided for @dashboard_expenseCategories.
  ///
  /// In en, this message translates to:
  /// **'Top expense categories'**
  String get dashboard_expenseCategories;

  /// No description provided for @dashboard_noExpenses.
  ///
  /// In en, this message translates to:
  /// **'No expenses this year.'**
  String get dashboard_noExpenses;

  /// No description provided for @dashboard_overBudget.
  ///
  /// In en, this message translates to:
  /// **'Over budget'**
  String get dashboard_overBudget;

  /// No description provided for @dashboard_noOverBudget.
  ///
  /// In en, this message translates to:
  /// **'No category is over budget.'**
  String get dashboard_noOverBudget;

  /// No description provided for @dashboard_netWorth.
  ///
  /// In en, this message translates to:
  /// **'Net worth'**
  String get dashboard_netWorth;

  /// No description provided for @dashboard_netWorthLegend.
  ///
  /// In en, this message translates to:
  /// **'Total balance at the end of each month'**
  String get dashboard_netWorthLegend;

  /// No description provided for @dashboard_attention.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get dashboard_attention;

  /// No description provided for @dashboard_stagedRows.
  ///
  /// In en, this message translates to:
  /// **'Staged import rows'**
  String get dashboard_stagedRows;

  /// No description provided for @dashboard_stagedCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 row to post} other{{count} rows to post}}'**
  String dashboard_stagedCount(int count);

  /// Password field label
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get login_password;

  /// Password confirmation field label
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get login_confirmPassword;

  /// New password field label
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get login_newPassword;

  /// Link to the recovery form
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get login_forgotPassword;

  /// Back to the unlock form
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get login_back;

  /// Shown while the key is derived
  ///
  /// In en, this message translates to:
  /// **'Please wait...'**
  String get login_working;

  /// Hint on the first run card
  ///
  /// In en, this message translates to:
  /// **'Create a password to protect your data.'**
  String get login_setup_hint;

  /// Name field on the first run card
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get login_setup_name;

  /// Button that creates the password
  ///
  /// In en, this message translates to:
  /// **'Create password'**
  String get login_setup_button;

  /// Warning on the first run card
  ///
  /// In en, this message translates to:
  /// **'If you forget the password and lose the recovery code, your data cannot be recovered.'**
  String get login_setup_warning;

  /// Hint on the recovery card
  ///
  /// In en, this message translates to:
  /// **'Enter your recovery code and choose a new password.'**
  String get login_recover_hint;

  /// Hint on the recovery card when the data exists but its password file is missing
  ///
  /// In en, this message translates to:
  /// **'Your data is here, but its password file is missing. Enter your recovery code and choose a new password, or join your data from WebDAV.'**
  String get login_missingPassword_hint;

  /// Recovery code field label
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get login_recover_code;

  /// Button that sets the new password
  ///
  /// In en, this message translates to:
  /// **'Set new password'**
  String get login_recover_button;

  /// Title of the recovery code card
  ///
  /// In en, this message translates to:
  /// **'Your recovery code'**
  String get login_code_title;

  /// Hint on the recovery code card
  ///
  /// In en, this message translates to:
  /// **'Save this code. It is the only way back in if you forget your password.'**
  String get login_code_hint;

  /// Copy the recovery code
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get login_code_copy;

  /// Shown after the code is copied
  ///
  /// In en, this message translates to:
  /// **'Recovery code copied.'**
  String get login_code_copied;

  /// Save the recovery code to a file
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get login_code_save;

  /// Shown after the code is saved
  ///
  /// In en, this message translates to:
  /// **'Recovery code saved.'**
  String get login_code_saved;

  /// Shown when the code file cannot be written
  ///
  /// In en, this message translates to:
  /// **'The file could not be saved.'**
  String get login_code_saveFailed;

  /// Content of the saved recovery code file
  ///
  /// In en, this message translates to:
  /// **'Carbonado recovery code: {code}'**
  String login_code_fileContent(String code);

  /// Field where the user types the end of the recovery code before continuing
  ///
  /// In en, this message translates to:
  /// **'Type the last {count} characters of the code'**
  String login_code_confirm(int count);

  /// Login screen link and dialog title
  ///
  /// In en, this message translates to:
  /// **'Disclaimer'**
  String get disclaimer_title;

  /// Settings button that opens the disclaimer
  ///
  /// In en, this message translates to:
  /// **'Read the disclaimer'**
  String get disclaimer_open;

  /// Disclaimer: what the app is
  ///
  /// In en, this message translates to:
  /// **'Carbonado is a personal budget tool. It does not give financial, accounting or tax advice.'**
  String get disclaimer_purpose;

  /// Disclaimer: check the balances
  ///
  /// In en, this message translates to:
  /// **'The amounts shown can contain errors. Check your balances and transactions against the official statements from your bank.'**
  String get disclaimer_balances;

  /// Disclaimer paragraph about the AI chat
  ///
  /// In en, this message translates to:
  /// **'The answers of the AI chat can be wrong. Check them in the app.'**
  String get disclaimer_aiChat;

  /// Disclaimer: user responsibility
  ///
  /// In en, this message translates to:
  /// **'You are responsible for your data, your backups and the decisions you make from the app.'**
  String get disclaimer_responsibility;

  /// Disclaimer: agent changes
  ///
  /// In en, this message translates to:
  /// **'You are responsible for the changes made by the AI agents and scripts you give a token to.'**
  String get disclaimer_agents;

  /// Disclaimer: lost password and recovery code
  ///
  /// In en, this message translates to:
  /// **'If you lose both your password and your recovery code, your data cannot be recovered. Nobody, including the authors, can decrypt it or reset the access. Keep the recovery code in a safe place.'**
  String get disclaimer_recovery;

  /// Disclaimer: no warranty
  ///
  /// In en, this message translates to:
  /// **'Carbonado is provided \"as is\", without any warranty. To the extent permitted by law, the authors are not liable for losses or damages related to its use. See sections 15 and 16 of the GNU General Public License v3.0.'**
  String get disclaimer_warranty;

  /// No description provided for @recoveryCode_title.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get recoveryCode_title;

  /// No description provided for @recoveryCode_made.
  ///
  /// In en, this message translates to:
  /// **'Your recovery code was made on {date}.'**
  String recoveryCode_made(String date);

  /// No description provided for @recoveryCode_hint.
  ///
  /// In en, this message translates to:
  /// **'A new code replaces the current one. The old code stops working here now, and on your other devices after their next sync.'**
  String get recoveryCode_hint;

  /// No description provided for @recoveryCode_make.
  ///
  /// In en, this message translates to:
  /// **'Make a new code'**
  String get recoveryCode_make;

  /// No description provided for @recoveryCode_saveButton.
  ///
  /// In en, this message translates to:
  /// **'Save the new code'**
  String get recoveryCode_saveButton;

  /// No description provided for @recoveryCode_done.
  ///
  /// In en, this message translates to:
  /// **'New recovery code saved.'**
  String get recoveryCode_done;

  /// Button that opens the app
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get login_code_continue;

  /// No description provided for @nav_sync.
  ///
  /// In en, this message translates to:
  /// **'Sync'**
  String get nav_sync;

  /// No description provided for @sync_now.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get sync_now;

  /// No description provided for @sync_running.
  ///
  /// In en, this message translates to:
  /// **'Syncing...'**
  String get sync_running;

  /// Cancel button while a sync stops
  ///
  /// In en, this message translates to:
  /// **'Cancelling...'**
  String get sync_cancelling;

  /// No description provided for @sync_finished.
  ///
  /// In en, this message translates to:
  /// **'Sync finished: {received} changes received, {sent} sent.'**
  String sync_finished(int received, int sent);

  /// No description provided for @sync_pending.
  ///
  /// In en, this message translates to:
  /// **'Changes to send'**
  String get sync_pending;

  /// No description provided for @sync_devicesWithChanges.
  ///
  /// In en, this message translates to:
  /// **'Devices with changes'**
  String get sync_devicesWithChanges;

  /// No description provided for @sync_device.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get sync_device;

  /// No description provided for @sync_account.
  ///
  /// In en, this message translates to:
  /// **'WebDAV account'**
  String get sync_account;

  /// No description provided for @sync_accountHint.
  ///
  /// In en, this message translates to:
  /// **'A WebDAV folder that all your devices can reach, for example on Nextcloud or a NAS. Use an app password, not your main password.'**
  String get sync_accountHint;

  /// No description provided for @sync_preset.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get sync_preset;

  /// No description provided for @sync_address.
  ///
  /// In en, this message translates to:
  /// **'Server address'**
  String get sync_address;

  /// No description provided for @sync_user.
  ///
  /// In en, this message translates to:
  /// **'User name'**
  String get sync_user;

  /// No description provided for @sync_appPassword.
  ///
  /// In en, this message translates to:
  /// **'App password'**
  String get sync_appPassword;

  /// No description provided for @sync_certificate.
  ///
  /// In en, this message translates to:
  /// **'Trusted certificate'**
  String get sync_certificate;

  /// No description provided for @sync_saveAccount.
  ///
  /// In en, this message translates to:
  /// **'Save account'**
  String get sync_saveAccount;

  /// No description provided for @sync_accountSaved.
  ///
  /// In en, this message translates to:
  /// **'WebDAV account saved.'**
  String get sync_accountSaved;

  /// No description provided for @sync_changeAccount.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get sync_changeAccount;

  /// No description provided for @sync_removeAccount.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get sync_removeAccount;

  /// No description provided for @sync_removeAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the WebDAV account?'**
  String get sync_removeAccountTitle;

  /// No description provided for @sync_removeAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This device stops syncing. The data on the server and on this device stays.'**
  String get sync_removeAccountMessage;

  /// No description provided for @sync_accountRemoved.
  ///
  /// In en, this message translates to:
  /// **'WebDAV account removed.'**
  String get sync_accountRemoved;

  /// No description provided for @sync_otherKey.
  ///
  /// In en, this message translates to:
  /// **'Data of another password'**
  String get sync_otherKey;

  /// No description provided for @sync_otherKeyWarning.
  ///
  /// In en, this message translates to:
  /// **'This server holds data locked with another password. Enter the password of your other device to join it. This device then uses that password. Its current password, recovery code and agent tokens stop working. Its data stays and is sent on the next sync.'**
  String get sync_otherKeyWarning;

  /// No description provided for @sync_otherKeyPassword.
  ///
  /// In en, this message translates to:
  /// **'Password of your other device'**
  String get sync_otherKeyPassword;

  /// No description provided for @sync_otherKeyButton.
  ///
  /// In en, this message translates to:
  /// **'Join this data'**
  String get sync_otherKeyButton;

  /// No description provided for @sync_otherKeyDone.
  ///
  /// In en, this message translates to:
  /// **'This device now uses the password of your other device.'**
  String get sync_otherKeyDone;

  /// No description provided for @sync_statusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get sync_statusSynced;

  /// No description provided for @sync_statusUnsynced.
  ///
  /// In en, this message translates to:
  /// **'Not synced'**
  String get sync_statusUnsynced;

  /// No description provided for @sync_statusOff.
  ///
  /// In en, this message translates to:
  /// **'Sync off'**
  String get sync_statusOff;

  /// No description provided for @sync_statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Login rejected'**
  String get sync_statusRejected;

  /// No description provided for @sync_statusRejectedDetails.
  ///
  /// In en, this message translates to:
  /// **'The server rejected the sync login. Open Sync to update the account.'**
  String get sync_statusRejectedDetails;

  /// No description provided for @sync_statusUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Server unreachable'**
  String get sync_statusUnreachable;

  /// No description provided for @sync_statusUnreachableDetails.
  ///
  /// In en, this message translates to:
  /// **'The server did not answer. Checks are paused until a sync succeeds.'**
  String get sync_statusUnreachableDetails;

  /// No description provided for @sync_statusDetails.
  ///
  /// In en, this message translates to:
  /// **'{pending} changes to send, {devices} devices with changes'**
  String sync_statusDetails(int pending, int devices);

  /// No description provided for @certificate_title.
  ///
  /// In en, this message translates to:
  /// **'Untrusted certificate'**
  String get certificate_title;

  /// No description provided for @certificate_message.
  ///
  /// In en, this message translates to:
  /// **'This system does not trust the certificate of the server. Compare its SHA-256 fingerprint with the certificate on the server:\n\n{fingerprint}'**
  String certificate_message(String fingerprint);

  /// No description provided for @certificate_trust.
  ///
  /// In en, this message translates to:
  /// **'Trust'**
  String get certificate_trust;

  /// No description provided for @sync_preset_nextcloud.
  ///
  /// In en, this message translates to:
  /// **'Nextcloud'**
  String get sync_preset_nextcloud;

  /// No description provided for @sync_preset_koofr.
  ///
  /// In en, this message translates to:
  /// **'Koofr'**
  String get sync_preset_koofr;

  /// No description provided for @sync_preset_kdrive.
  ///
  /// In en, this message translates to:
  /// **'kDrive'**
  String get sync_preset_kdrive;

  /// No description provided for @sync_preset_pcloudEu.
  ///
  /// In en, this message translates to:
  /// **'pCloud (Europe)'**
  String get sync_preset_pcloudEu;

  /// No description provided for @sync_preset_pcloudUs.
  ///
  /// In en, this message translates to:
  /// **'pCloud (United States)'**
  String get sync_preset_pcloudUs;

  /// No description provided for @sync_preset_synology.
  ///
  /// In en, this message translates to:
  /// **'Synology NAS'**
  String get sync_preset_synology;

  /// No description provided for @login_join.
  ///
  /// In en, this message translates to:
  /// **'Join my existing data'**
  String get login_join;

  /// No description provided for @login_join_hint.
  ///
  /// In en, this message translates to:
  /// **'Enter your WebDAV account and the password you use on your other device.'**
  String get login_join_hint;

  /// No description provided for @login_join_button.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get login_join_button;

  /// No description provided for @sync_server.
  ///
  /// In en, this message translates to:
  /// **'Server files'**
  String get sync_server;

  /// No description provided for @sync_serverHint.
  ///
  /// In en, this message translates to:
  /// **'Use these after moving to a new server, or when a device reports changes that could not be read. Repair storage uploads what this device has and the server is missing. Full check downloads everything and repairs damaged files.'**
  String get sync_serverHint;

  /// No description provided for @sync_repair.
  ///
  /// In en, this message translates to:
  /// **'Repair storage'**
  String get sync_repair;

  /// No description provided for @sync_check.
  ///
  /// In en, this message translates to:
  /// **'Full check'**
  String get sync_check;

  /// No description provided for @sync_repairFinished.
  ///
  /// In en, this message translates to:
  /// **'Repair finished: {checked} blocks checked, {uploaded} uploaded.'**
  String sync_repairFinished(int checked, int uploaded);

  /// No description provided for @sync_checkFinished.
  ///
  /// In en, this message translates to:
  /// **'Full check finished: {checked} blocks checked, {uploaded} uploaded again, {notRepaired} not repaired.'**
  String sync_checkFinished(int checked, int uploaded, int notRepaired);

  /// No description provided for @sync_stepKeys.
  ///
  /// In en, this message translates to:
  /// **'Checking the keys'**
  String get sync_stepKeys;

  /// No description provided for @sync_stepHeads.
  ///
  /// In en, this message translates to:
  /// **'Reading the server'**
  String get sync_stepHeads;

  /// No description provided for @sync_stepDownload.
  ///
  /// In en, this message translates to:
  /// **'Downloading blocks'**
  String get sync_stepDownload;

  /// No description provided for @sync_stepUpload.
  ///
  /// In en, this message translates to:
  /// **'Uploading blocks'**
  String get sync_stepUpload;

  /// No description provided for @sync_stepRepair.
  ///
  /// In en, this message translates to:
  /// **'Checking blocks on the server'**
  String get sync_stepRepair;

  /// No description provided for @sync_stepCheck.
  ///
  /// In en, this message translates to:
  /// **'Checking all blocks'**
  String get sync_stepCheck;

  /// No description provided for @sync_progressCount.
  ///
  /// In en, this message translates to:
  /// **'{step}: {done} of {total}'**
  String sync_progressCount(String step, int done, int total);

  /// No description provided for @sync_local.
  ///
  /// In en, this message translates to:
  /// **'Local database'**
  String get sync_local;

  /// No description provided for @sync_localHint.
  ///
  /// In en, this message translates to:
  /// **'Rebuilds the local database of this device from the stored changes. Use it if the data on this device looks wrong.'**
  String get sync_localHint;

  /// No description provided for @sync_rebuild.
  ///
  /// In en, this message translates to:
  /// **'Rebuild local database'**
  String get sync_rebuild;

  /// No description provided for @sync_rebuildNone.
  ///
  /// In en, this message translates to:
  /// **'The local database matches the stored changes. There is nothing to rebuild.'**
  String get sync_rebuildNone;

  /// No description provided for @sync_rebuildTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace the local database?'**
  String get sync_rebuildTitle;

  /// No description provided for @sync_rebuildMessage.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 value in the local database differs from the stored changes.} other{{count} values in the local database differ from the stored changes.}} Replacing sets them to the values of the changes.'**
  String sync_rebuildMessage(int count);

  /// No description provided for @sync_rebuildConfirm.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get sync_rebuildConfirm;

  /// No description provided for @sync_rebuildDone.
  ///
  /// In en, this message translates to:
  /// **'Local database rebuilt.'**
  String get sync_rebuildDone;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
