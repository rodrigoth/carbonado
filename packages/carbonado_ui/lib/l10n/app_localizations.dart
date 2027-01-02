import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_pt.dart';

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
    Locale('fr'),
    Locale('pt')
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

  /// No description provided for @settings_general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settings_general;

  /// No description provided for @settings_security.
  ///
  /// In en, this message translates to:
  /// **'Security and backup'**
  String get settings_security;

  /// No description provided for @settings_about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settings_about;

  /// No description provided for @settings_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settings_language;

  /// No description provided for @settings_languageHint.
  ///
  /// In en, this message translates to:
  /// **'Used for the texts and amounts. The command line stays in English'**
  String get settings_languageHint;

  /// No description provided for @settings_currency.
  ///
  /// In en, this message translates to:
  /// **'Currency'**
  String get settings_currency;

  /// No description provided for @settings_currencyHint.
  ///
  /// In en, this message translates to:
  /// **'Used for all amounts of the budget'**
  String get settings_currencyHint;

  /// No description provided for @settings_currencyChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change the currency to {currency}?'**
  String settings_currencyChangeTitle(String currency);

  /// No description provided for @settings_currencyChangeMessage.
  ///
  /// In en, this message translates to:
  /// **'Only the symbol changes. The amounts are not converted: 100.00 stays 100.00.'**
  String get settings_currencyChangeMessage;

  /// No description provided for @settings_currencyChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get settings_currencyChange;

  /// No description provided for @settings_currencySaved.
  ///
  /// In en, this message translates to:
  /// **'Currency saved.'**
  String get settings_currencySaved;

  /// No description provided for @settings_importSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Import suggestions'**
  String get settings_importSuggestions;

  /// No description provided for @settings_importSuggestionsHint.
  ///
  /// In en, this message translates to:
  /// **'Suggests a category from similar transactions'**
  String get settings_importSuggestionsHint;

  /// No description provided for @settings_autoLogoff.
  ///
  /// In en, this message translates to:
  /// **'Auto log off'**
  String get settings_autoLogoff;

  /// No description provided for @settings_autoLogoffHint.
  ///
  /// In en, this message translates to:
  /// **'Minutes without use ({min} to {max})'**
  String settings_autoLogoffHint(int min, int max);

  /// No description provided for @settings_backup.
  ///
  /// In en, this message translates to:
  /// **'Backup'**
  String get settings_backup;

  /// No description provided for @settings_backupHint.
  ///
  /// In en, this message translates to:
  /// **'One encrypted file'**
  String get settings_backupHint;

  /// No description provided for @settings_backupSaved.
  ///
  /// In en, this message translates to:
  /// **'Backup saved.'**
  String get settings_backupSaved;

  /// No description provided for @settings_backupCheck.
  ///
  /// In en, this message translates to:
  /// **'Backup check'**
  String get settings_backupCheck;

  /// No description provided for @settings_backupCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Checks that the last file can be opened'**
  String get settings_backupCheckHint;

  /// No description provided for @settings_backupVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get settings_backupVerify;

  /// No description provided for @settings_backupVerified.
  ///
  /// In en, this message translates to:
  /// **'The backup is good.'**
  String get settings_backupVerified;

  /// No description provided for @settings_ai.
  ///
  /// In en, this message translates to:
  /// **'AI chat'**
  String get settings_ai;

  /// No description provided for @settings_aiHint.
  ///
  /// In en, this message translates to:
  /// **'Any OpenAI-compatible provider. Questions can be billed.'**
  String get settings_aiHint;

  /// No description provided for @settings_aiProvider.
  ///
  /// In en, this message translates to:
  /// **'Provider'**
  String get settings_aiProvider;

  /// No description provided for @settings_aiProviderSaved.
  ///
  /// In en, this message translates to:
  /// **'Provider saved.'**
  String get settings_aiProviderSaved;

  /// No description provided for @settings_aiProviderAdd.
  ///
  /// In en, this message translates to:
  /// **'Add a provider'**
  String get settings_aiProviderAdd;

  /// No description provided for @settings_aiProviderEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit the provider'**
  String get settings_aiProviderEdit;

  /// No description provided for @settings_aiProviderPreset.
  ///
  /// In en, this message translates to:
  /// **'Fill in from a known provider'**
  String get settings_aiProviderPreset;

  /// No description provided for @settings_aiProviderName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get settings_aiProviderName;

  /// No description provided for @settings_aiProviderUrl.
  ///
  /// In en, this message translates to:
  /// **'Base URL'**
  String get settings_aiProviderUrl;

  /// No description provided for @settings_aiProviderUrlHint.
  ///
  /// In en, this message translates to:
  /// **'A new URL removes the saved API key and model.'**
  String get settings_aiProviderUrlHint;

  /// No description provided for @settings_aiProviderRemoveTitle.
  ///
  /// In en, this message translates to:
  /// **'Remove the provider'**
  String get settings_aiProviderRemoveTitle;

  /// No description provided for @settings_aiProviderRemoveMessage.
  ///
  /// In en, this message translates to:
  /// **'{provider}, its API key and its model are removed from this device.'**
  String settings_aiProviderRemoveMessage(String provider);

  /// No description provided for @settings_aiProviderRemoved.
  ///
  /// In en, this message translates to:
  /// **'Provider removed.'**
  String get settings_aiProviderRemoved;

  /// No description provided for @settings_aiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get settings_aiKey;

  /// No description provided for @settings_aiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Optional for a local server'**
  String get settings_aiKeyHint;

  /// No description provided for @settings_aiKeyPresent.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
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
  /// **'{provider} may refuse your questions until you add a key again. The key itself stays active at {provider}.'**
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
  /// **'List downloaded on {date}'**
  String settings_aiModelsDate(String date);

  /// No description provided for @settings_aiModelsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Update the list or type a name'**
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
  /// **'{min} to {max}'**
  String settings_aiLimitRange(int min, int max);

  /// No description provided for @settings_aiLimitTransactions.
  ///
  /// In en, this message translates to:
  /// **'Transactions per search'**
  String get settings_aiLimitTransactions;

  /// No description provided for @settings_aiLimitTransactionsHint.
  ///
  /// In en, this message translates to:
  /// **'How many transactions the AI can read each time it searches your budget'**
  String get settings_aiLimitTransactionsHint;

  /// No description provided for @settings_aiLimitLookups.
  ///
  /// In en, this message translates to:
  /// **'Searches per question'**
  String get settings_aiLimitLookups;

  /// No description provided for @settings_aiLimitLookupsHint.
  ///
  /// In en, this message translates to:
  /// **'How many times the AI can search your budget to answer you'**
  String get settings_aiLimitLookupsHint;

  /// No description provided for @settings_aiLimitRounds.
  ///
  /// In en, this message translates to:
  /// **'Steps per question'**
  String get settings_aiLimitRounds;

  /// No description provided for @settings_aiLimitRoundsHint.
  ///
  /// In en, this message translates to:
  /// **'How many times the AI can come back for more data before it answers'**
  String get settings_aiLimitRoundsHint;

  /// No description provided for @settings_aiLimitSeconds.
  ///
  /// In en, this message translates to:
  /// **'Maximum wait'**
  String get settings_aiLimitSeconds;

  /// No description provided for @settings_aiLimitSecondsHint.
  ///
  /// In en, this message translates to:
  /// **'How many seconds the AI has to answer before the question stops'**
  String get settings_aiLimitSecondsHint;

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
  /// **'To use the chat, add an AI provider and choose a model in the settings.'**
  String get aiChat_setup;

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
  /// **'Text sent: {input} tokens, {cached} of them reused from an earlier request\nText received: {output} tokens\n\nA token is a small piece of text. Providers usually bill by token.'**
  String aiChat_tokens(int input, int cached, int output);

  /// No description provided for @aiChat_notice.
  ///
  /// In en, this message translates to:
  /// **'The model can only read your budget. Check its answers: it can be wrong.'**
  String get aiChat_notice;

  /// No description provided for @aiChat_report.
  ///
  /// In en, this message translates to:
  /// **'Report inappropriate content'**
  String get aiChat_report;

  /// No description provided for @aiChat_reportNotice.
  ///
  /// In en, this message translates to:
  /// **'Opens the contact page of Carbonado. The answers come from the provider you chose, not from Carbonado. Leave out private data.'**
  String get aiChat_reportNotice;

  /// No description provided for @aiChat_reportUrl.
  ///
  /// In en, this message translates to:
  /// **'https://carbonadobudget.org/contact/'**
  String get aiChat_reportUrl;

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
  /// **'Carbonado Budget'**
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
  /// **'© {year} Carbonado Budget'**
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

  /// No description provided for @counter_steps.
  ///
  /// In en, this message translates to:
  /// **'Click: {click}\nRight click: {rightClick}\nCtrl + right click: {ctrlRightClick}'**
  String counter_steps(String click, String rightClick, String ctrlRightClick);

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

  /// No description provided for @common_archive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get common_archive;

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

  /// No description provided for @column_month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get column_month;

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

  /// No description provided for @column_assetClass.
  ///
  /// In en, this message translates to:
  /// **'Asset class'**
  String get column_assetClass;

  /// No description provided for @column_share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get column_share;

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

  /// No description provided for @budget_plannedLeftover.
  ///
  /// In en, this message translates to:
  /// **'Planned leftover'**
  String get budget_plannedLeftover;

  /// No description provided for @budget_leftoverFormula.
  ///
  /// In en, this message translates to:
  /// **'Carry in + income − debt − expenses − savings + adjustments'**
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

  /// No description provided for @accounts_archive.
  ///
  /// In en, this message translates to:
  /// **'Archive account'**
  String get accounts_archive;

  /// No description provided for @accounts_archiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive account \"{name}\"? Its planned amounts after this month are removed.'**
  String accounts_archiveConfirm(String name);

  /// No description provided for @accounts_restore.
  ///
  /// In en, this message translates to:
  /// **'Restore account'**
  String get accounts_restore;

  /// No description provided for @accounts_archivedSection.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get accounts_archivedSection;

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

  /// No description provided for @accounts_archived.
  ///
  /// In en, this message translates to:
  /// **'Account archived.'**
  String get accounts_archived;

  /// No description provided for @accounts_restored.
  ///
  /// In en, this message translates to:
  /// **'Account restored.'**
  String get accounts_restored;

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

  /// No description provided for @accounts_reconcileCurrent.
  ///
  /// In en, this message translates to:
  /// **'Currently {amount}'**
  String accounts_reconcileCurrent(String amount);

  /// No description provided for @accounts_reconcileStatement.
  ///
  /// In en, this message translates to:
  /// **'Statement'**
  String get accounts_reconcileStatement;

  /// No description provided for @accounts_reconcileAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accounts_reconcileAccount;

  /// No description provided for @accounts_reconcileDifference.
  ///
  /// In en, this message translates to:
  /// **'Difference'**
  String get accounts_reconcileDifference;

  /// No description provided for @accounts_reconcileMismatch.
  ///
  /// In en, this message translates to:
  /// **'The balances do not match. Fix the transactions or add an adjustment.'**
  String get accounts_reconcileMismatch;

  /// No description provided for @accounts_reconcileGain.
  ///
  /// In en, this message translates to:
  /// **'The difference counts as a gain or a loss. Record the missing transfers first, or add an adjustment.'**
  String get accounts_reconcileGain;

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

  /// No description provided for @accounts_assetClasses.
  ///
  /// In en, this message translates to:
  /// **'Asset classes'**
  String get accounts_assetClasses;

  /// No description provided for @accounts_assetClassesTitle.
  ///
  /// In en, this message translates to:
  /// **'Asset classes of {name}'**
  String accounts_assetClassesTitle(String name);

  /// No description provided for @accounts_assetClassesHint.
  ///
  /// In en, this message translates to:
  /// **'Choose one or more classes.'**
  String get accounts_assetClassesHint;

  /// No description provided for @accounts_assetClassesBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance: {balance}'**
  String accounts_assetClassesBalance(String balance);

  /// No description provided for @accounts_assetClassesLeft.
  ///
  /// In en, this message translates to:
  /// **'Left to assign: {amount}'**
  String accounts_assetClassesLeft(String amount);

  /// No description provided for @accounts_assetClassesOver.
  ///
  /// In en, this message translates to:
  /// **'Over the balance: {amount}'**
  String accounts_assetClassesOver(String amount);

  /// No description provided for @accounts_assetClassesMatch.
  ///
  /// In en, this message translates to:
  /// **'The amounts match the balance.'**
  String get accounts_assetClassesMatch;

  /// No description provided for @accounts_amountPerClass.
  ///
  /// In en, this message translates to:
  /// **'One amount per class'**
  String get accounts_amountPerClass;

  /// No description provided for @accounts_performance.
  ///
  /// In en, this message translates to:
  /// **'Performance'**
  String get accounts_performance;

  /// No description provided for @accounts_performanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Performance of {name}'**
  String accounts_performanceTitle(String name);

  /// No description provided for @accounts_performanceValue.
  ///
  /// In en, this message translates to:
  /// **'Value'**
  String get accounts_performanceValue;

  /// No description provided for @accounts_performancePutIn.
  ///
  /// In en, this message translates to:
  /// **'Money put in'**
  String get accounts_performancePutIn;

  /// No description provided for @accounts_performanceGain.
  ///
  /// In en, this message translates to:
  /// **'Gain'**
  String get accounts_performanceGain;

  /// No description provided for @accounts_performanceTransfers.
  ///
  /// In en, this message translates to:
  /// **'Transfers'**
  String get accounts_performanceTransfers;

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

  /// No description provided for @categories_archive.
  ///
  /// In en, this message translates to:
  /// **'Archive category'**
  String get categories_archive;

  /// No description provided for @categories_archiveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Archive category \"{name}\"? Its planned amounts after this month are removed.'**
  String categories_archiveConfirm(String name);

  /// No description provided for @categories_restore.
  ///
  /// In en, this message translates to:
  /// **'Restore category'**
  String get categories_restore;

  /// No description provided for @categories_archivedSection.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get categories_archivedSection;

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

  /// No description provided for @categories_archived.
  ///
  /// In en, this message translates to:
  /// **'Category archived.'**
  String get categories_archived;

  /// No description provided for @categories_restored.
  ///
  /// In en, this message translates to:
  /// **'Category restored.'**
  String get categories_restored;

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

  /// No description provided for @history_discardTooltip.
  ///
  /// In en, this message translates to:
  /// **'Discard this change and the newer ones'**
  String get history_discardTooltip;

  /// No description provided for @history_discardTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Discard 1 change?} other{Discard {count} changes?}}'**
  String history_discardTitle(int count);

  /// No description provided for @history_discardMessage.
  ///
  /// In en, this message translates to:
  /// **'This change and all the newer ones will be lost. This cannot be undone.'**
  String get history_discardMessage;

  /// No description provided for @history_discardHidden.
  ///
  /// In en, this message translates to:
  /// **'Some of them are not shown in the list.'**
  String get history_discardHidden;

  /// No description provided for @history_discardImported.
  ///
  /// In en, this message translates to:
  /// **'Discarded transactions that came from a file must be imported again.'**
  String get history_discardImported;

  /// No description provided for @history_discardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get history_discardConfirm;

  /// No description provided for @history_discardDone.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change discarded.} other{{count} changes discarded.}}'**
  String history_discardDone(int count);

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
  /// **'Columns are separated by'**
  String get field_delimiter;

  /// No description provided for @field_encoding.
  ///
  /// In en, this message translates to:
  /// **'Accented letters'**
  String get field_encoding;

  /// No description provided for @field_transferAccount.
  ///
  /// In en, this message translates to:
  /// **'Transfer account'**
  String get field_transferAccount;

  /// No description provided for @column_line.
  ///
  /// In en, this message translates to:
  /// **'Line'**
  String get column_line;

  /// No description provided for @column_content.
  ///
  /// In en, this message translates to:
  /// **'Content'**
  String get column_content;

  /// No description provided for @column_reason.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get column_reason;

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
  /// **'What is in the file of {account}?'**
  String import_profileTitle(String account);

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
  /// **'{count, plural, =1{1 line is not imported.} other{{count} lines are not imported.}}'**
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
  /// **'This file is empty.'**
  String get import_noSample;

  /// No description provided for @import_dateColumnRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose the column that has the date.'**
  String get import_dateColumnRequired;

  /// No description provided for @import_encodingUtf8.
  ///
  /// In en, this message translates to:
  /// **'Standard (UTF-8)'**
  String get import_encodingUtf8;

  /// No description provided for @import_encodingLatin1.
  ///
  /// In en, this message translates to:
  /// **'Older files (Latin-1)'**
  String get import_encodingLatin1;

  /// No description provided for @field_numberFormat.
  ///
  /// In en, this message translates to:
  /// **'Numbers are written like'**
  String get field_numberFormat;

  /// No description provided for @import_profileIntro.
  ///
  /// In en, this message translates to:
  /// **'These are only the first lines of your file, as an example. If a column is wrong, change the menu above it.'**
  String get import_profileIntro;

  /// No description provided for @import_previewExample.
  ///
  /// In en, this message translates to:
  /// **'Example with the first {shown} of {count} transactions. All {count} will be imported.'**
  String import_previewExample(int shown, int count);

  /// No description provided for @import_importCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 transaction} other{Import all {count} transactions}}'**
  String import_importCount(int count);

  /// No description provided for @import_columnIgnored.
  ///
  /// In en, this message translates to:
  /// **'Ignore'**
  String get import_columnIgnored;

  /// No description provided for @import_sectionCheck.
  ///
  /// In en, this message translates to:
  /// **'How it will be imported'**
  String get import_sectionCheck;

  /// No description provided for @import_dateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which day is {date}?'**
  String import_dateQuestion(String date);

  /// No description provided for @import_swapSigns.
  ///
  /// In en, this message translates to:
  /// **'Swap money in and money out'**
  String get import_swapSigns;

  /// No description provided for @import_dateMeaning.
  ///
  /// In en, this message translates to:
  /// **'{date} means'**
  String import_dateMeaning(String date);

  /// No description provided for @import_noSignQuestion.
  ///
  /// In en, this message translates to:
  /// **'This file does not say if the money went out or came in. These amounts are:'**
  String get import_noSignQuestion;

  /// No description provided for @import_moneyOut.
  ///
  /// In en, this message translates to:
  /// **'Money out'**
  String get import_moneyOut;

  /// No description provided for @import_moneyIn.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get import_moneyIn;

  /// No description provided for @import_fileOptions.
  ///
  /// In en, this message translates to:
  /// **'Does something look wrong?'**
  String get import_fileOptions;

  /// No description provided for @import_detectAgain.
  ///
  /// In en, this message translates to:
  /// **'Detect again'**
  String get import_detectAgain;

  /// No description provided for @import_delimiterSemicolon.
  ///
  /// In en, this message translates to:
  /// **'Semicolon ( ; )'**
  String get import_delimiterSemicolon;

  /// No description provided for @import_delimiterComma.
  ///
  /// In en, this message translates to:
  /// **'Comma ( , )'**
  String get import_delimiterComma;

  /// No description provided for @import_delimiterTab.
  ///
  /// In en, this message translates to:
  /// **'Tab'**
  String get import_delimiterTab;

  /// No description provided for @import_delimiterBar.
  ///
  /// In en, this message translates to:
  /// **'Bar ( | )'**
  String get import_delimiterBar;

  /// No description provided for @import_noReadableLine.
  ///
  /// In en, this message translates to:
  /// **'No line can be read this way. Check the date and amount columns.'**
  String get import_noReadableLine;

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

  /// No description provided for @import_amountColumnRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose at least one column: amount, money out or money in.'**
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

  /// No description provided for @column_suggestion.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get column_suggestion;

  /// No description provided for @import_suggestedTransfer.
  ///
  /// In en, this message translates to:
  /// **'Transfer: {account}'**
  String import_suggestedTransfer(String account);

  /// No description provided for @import_postSuggested.
  ///
  /// In en, this message translates to:
  /// **'Post ({count})'**
  String import_postSuggested(int count);

  /// No description provided for @import_stageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Add the rows of a CSV file to the list'**
  String get import_stageTooltip;

  /// No description provided for @import_profileTooltip.
  ///
  /// In en, this message translates to:
  /// **'Choose the columns of the CSV file: date, amount, payee and notes'**
  String get import_profileTooltip;

  /// No description provided for @import_postSuggestedTooltip.
  ///
  /// In en, this message translates to:
  /// **'Post all the rows with a suggestion, without the duplicates'**
  String get import_postSuggestedTooltip;

  /// No description provided for @import_discardAllTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove all the rows from the list'**
  String get import_discardAllTooltip;

  /// No description provided for @import_postSuggestedTitle.
  ///
  /// In en, this message translates to:
  /// **'Post suggested rows'**
  String get import_postSuggestedTitle;

  /// No description provided for @import_postSuggestedConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Post 1 row with its suggestion?} other{Post {count} rows with their suggestions?}} Possible duplicates are left out.'**
  String import_postSuggestedConfirm(int count);

  /// No description provided for @import_postedSuggested.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No rows posted.} =1{1 row posted.} other{{count} rows posted.}}'**
  String import_postedSuggested(int count);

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

  /// No description provided for @dashboard_investmentGains.
  ///
  /// In en, this message translates to:
  /// **'Investment gains'**
  String get dashboard_investmentGains;

  /// No description provided for @dashboard_assetAllocation.
  ///
  /// In en, this message translates to:
  /// **'Investments by asset class'**
  String get dashboard_assetAllocation;

  /// No description provided for @dashboard_noAllocation.
  ///
  /// In en, this message translates to:
  /// **'No investment has a balance.'**
  String get dashboard_noAllocation;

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

  /// No description provided for @login_demo.
  ///
  /// In en, this message translates to:
  /// **'Try the demo'**
  String get login_demo;

  /// No description provided for @demo_notice.
  ///
  /// In en, this message translates to:
  /// **'Demo: your changes are not saved.'**
  String get demo_notice;

  /// No description provided for @demo_exit.
  ///
  /// In en, this message translates to:
  /// **'Exit the demo'**
  String get demo_exit;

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
  /// **'Your data is here, but its password file is missing. Enter your recovery code and choose a new password, or join the data of your other device.'**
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

  /// No description provided for @firstLaunch_title.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to keep your data?'**
  String get firstLaunch_title;

  /// No description provided for @firstLaunch_hint.
  ///
  /// In en, this message translates to:
  /// **'For now, your data is only on this device. If you lose the device or uninstall the app, you can lose your data.'**
  String get firstLaunch_hint;

  /// No description provided for @firstLaunch_choices.
  ///
  /// In en, this message translates to:
  /// **'Choose one'**
  String get firstLaunch_choices;

  /// No description provided for @firstLaunch_oneDevice.
  ///
  /// In en, this message translates to:
  /// **'Only on this device'**
  String get firstLaunch_oneDevice;

  /// No description provided for @firstLaunch_oneDeviceHint.
  ///
  /// In en, this message translates to:
  /// **'Save an encrypted backup file, for example on a USB drive'**
  String get firstLaunch_oneDeviceHint;

  /// No description provided for @firstLaunch_backup.
  ///
  /// In en, this message translates to:
  /// **'Save a backup'**
  String get firstLaunch_backup;

  /// No description provided for @firstLaunch_severalDevices.
  ///
  /// In en, this message translates to:
  /// **'On several devices'**
  String get firstLaunch_severalDevices;

  /// No description provided for @firstLaunch_severalDevicesHint.
  ///
  /// In en, this message translates to:
  /// **'Sync with a free online service or your own NAS'**
  String get firstLaunch_severalDevicesHint;

  /// No description provided for @firstLaunch_sync.
  ///
  /// In en, this message translates to:
  /// **'Set up sync'**
  String get firstLaunch_sync;

  /// No description provided for @firstLaunch_later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get firstLaunch_later;

  /// No description provided for @sync_account.
  ///
  /// In en, this message translates to:
  /// **'Sync between devices'**
  String get sync_account;

  /// No description provided for @sync_accountHint.
  ///
  /// In en, this message translates to:
  /// **'Your data is encrypted before it leaves this device.'**
  String get sync_accountHint;

  /// No description provided for @sync_preset.
  ///
  /// In en, this message translates to:
  /// **'Where do you want to keep your data?'**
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

  /// No description provided for @sync_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get sync_password;

  /// No description provided for @sync_certificate.
  ///
  /// In en, this message translates to:
  /// **'Trusted certificate'**
  String get sync_certificate;

  /// No description provided for @sync_saveAccount.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get sync_saveAccount;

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
  /// **'Stop syncing this device?'**
  String get sync_removeAccountTitle;

  /// No description provided for @sync_removeAccountMessage.
  ///
  /// In en, this message translates to:
  /// **'This device stops syncing. The data on the server and on this device stays.'**
  String get sync_removeAccountMessage;

  /// No description provided for @sync_accountRemoved.
  ///
  /// In en, this message translates to:
  /// **'This device no longer syncs.'**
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

  /// No description provided for @sync_otherKeyDone.
  ///
  /// In en, this message translates to:
  /// **'This device now uses the password of your other device.'**
  String get sync_otherKeyDone;

  /// No description provided for @backup_statusSaved.
  ///
  /// In en, this message translates to:
  /// **'Backed up'**
  String get backup_statusSaved;

  /// No description provided for @backup_statusUnsaved.
  ///
  /// In en, this message translates to:
  /// **'Not backed up'**
  String get backup_statusUnsaved;

  /// No description provided for @backup_statusNone.
  ///
  /// In en, this message translates to:
  /// **'No backup yet. Click to choose where to save it.'**
  String get backup_statusNone;

  /// No description provided for @backup_statusMissing.
  ///
  /// In en, this message translates to:
  /// **'The last backup is no longer at {path}. Click to choose where to save a new one.'**
  String backup_statusMissing(String path);

  /// No description provided for @backup_statusDate.
  ///
  /// In en, this message translates to:
  /// **'Last backup: {date}. Click to update the file.'**
  String backup_statusDate(String date);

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

  /// No description provided for @sync_preset_koofr.
  ///
  /// In en, this message translates to:
  /// **'Koofr (European, free, suggested)'**
  String get sync_preset_koofr;

  /// No description provided for @sync_preset_synology.
  ///
  /// In en, this message translates to:
  /// **'Synology NAS'**
  String get sync_preset_synology;

  /// No description provided for @sync_preset_other.
  ///
  /// In en, this message translates to:
  /// **'Other WebDAV server'**
  String get sync_preset_other;

  /// No description provided for @sync_koofrAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'1. Create a Koofr account'**
  String get sync_koofrAccountTitle;

  /// No description provided for @sync_koofrAccountText.
  ///
  /// In en, this message translates to:
  /// **'Koofr is an online storage service. The free plan is enough. Already have an account? Go to step 2.'**
  String get sync_koofrAccountText;

  /// No description provided for @sync_koofrAccountButton.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get sync_koofrAccountButton;

  /// No description provided for @sync_koofrPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'2. Create a password for Carbonado'**
  String get sync_koofrPasswordTitle;

  /// No description provided for @sync_koofrPasswordText.
  ///
  /// In en, this message translates to:
  /// **'In Koofr, type a name, for example Carbonado, and generate the password. Copy it: this is not your Koofr password.'**
  String get sync_koofrPasswordText;

  /// No description provided for @sync_koofrPasswordButton.
  ///
  /// In en, this message translates to:
  /// **'Open Koofr'**
  String get sync_koofrPasswordButton;

  /// No description provided for @sync_koofrEmail.
  ///
  /// In en, this message translates to:
  /// **'Koofr email'**
  String get sync_koofrEmail;

  /// No description provided for @sync_koofrPassword.
  ///
  /// In en, this message translates to:
  /// **'Generated password'**
  String get sync_koofrPassword;

  /// No description provided for @sync_synologyHint.
  ///
  /// In en, this message translates to:
  /// **'First install the WebDAV Server package on the NAS and turn on HTTPS.'**
  String get sync_synologyHint;

  /// No description provided for @sync_nasAddress.
  ///
  /// In en, this message translates to:
  /// **'NAS address'**
  String get sync_nasAddress;

  /// No description provided for @sync_nasAddressHint.
  ///
  /// In en, this message translates to:
  /// **'192.168.1.20'**
  String get sync_nasAddressHint;

  /// No description provided for @sync_sharedFolder.
  ///
  /// In en, this message translates to:
  /// **'Shared folder'**
  String get sync_sharedFolder;

  /// No description provided for @sync_otherHint.
  ///
  /// In en, this message translates to:
  /// **'Enter the full address of a WebDAV folder. If the server has app passwords, use one. With http://, your user name and password are not encrypted on the network.'**
  String get sync_otherHint;

  /// No description provided for @sync_connect.
  ///
  /// In en, this message translates to:
  /// **'Connect this device'**
  String get sync_connect;

  /// No description provided for @sync_connectHint.
  ///
  /// In en, this message translates to:
  /// **'Checks the account and starts the first sync.'**
  String get sync_connectHint;

  /// No description provided for @sync_koofrConnectHint.
  ///
  /// In en, this message translates to:
  /// **'Creates the folder carbonado in Koofr and starts the first sync.'**
  String get sync_koofrConnectHint;

  /// No description provided for @sync_addressHint.
  ///
  /// In en, this message translates to:
  /// **'Where your synced data is kept'**
  String get sync_addressHint;

  /// No description provided for @sync_userHint.
  ///
  /// In en, this message translates to:
  /// **'Used to sign in to the server'**
  String get sync_userHint;

  /// No description provided for @sync_passwordHint.
  ///
  /// In en, this message translates to:
  /// **'The password of this user on the server'**
  String get sync_passwordHint;

  /// No description provided for @sync_certificateHint.
  ///
  /// In en, this message translates to:
  /// **'You chose to trust this certificate'**
  String get sync_certificateHint;

  /// No description provided for @sync_sharedFolderHint.
  ///
  /// In en, this message translates to:
  /// **'A folder that already exists on the NAS'**
  String get sync_sharedFolderHint;

  /// No description provided for @sync_koofrEmailHint.
  ///
  /// In en, this message translates to:
  /// **'The email of your Koofr account'**
  String get sync_koofrEmailHint;

  /// No description provided for @sync_koofrPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'The password from step 2'**
  String get sync_koofrPasswordHint;

  /// No description provided for @sync_manageAccount.
  ///
  /// In en, this message translates to:
  /// **'Change or remove'**
  String get sync_manageAccount;

  /// No description provided for @sync_manageAccountHint.
  ///
  /// In en, this message translates to:
  /// **'Removing stops the sync. The data on the server and on this device stays.'**
  String get sync_manageAccountHint;

  /// No description provided for @sync_maintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get sync_maintenance;

  /// No description provided for @sync_repairHint.
  ///
  /// In en, this message translates to:
  /// **'Uploads what this device has and the server is missing. Use it after moving to a new server.'**
  String get sync_repairHint;

  /// No description provided for @sync_repairButton.
  ///
  /// In en, this message translates to:
  /// **'Repair'**
  String get sync_repairButton;

  /// No description provided for @sync_checkHint.
  ///
  /// In en, this message translates to:
  /// **'Downloads everything and repairs damaged files. Use it when a device reports changes that could not be read.'**
  String get sync_checkHint;

  /// No description provided for @sync_checkButton.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get sync_checkButton;

  /// No description provided for @sync_rebuildButton.
  ///
  /// In en, this message translates to:
  /// **'Rebuild'**
  String get sync_rebuildButton;

  /// No description provided for @login_restore.
  ///
  /// In en, this message translates to:
  /// **'Restore a backup'**
  String get login_restore;

  /// No description provided for @login_restore_hint.
  ///
  /// In en, this message translates to:
  /// **'Choose the backup file. Then enter the password used at the time of the backup, or its recovery code.'**
  String get login_restore_hint;

  /// No description provided for @login_restore_choose.
  ///
  /// In en, this message translates to:
  /// **'Choose the file'**
  String get login_restore_choose;

  /// No description provided for @login_restore_secret.
  ///
  /// In en, this message translates to:
  /// **'Password or recovery code'**
  String get login_restore_secret;

  /// No description provided for @login_restore_button.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get login_restore_button;

  /// No description provided for @login_join.
  ///
  /// In en, this message translates to:
  /// **'Join my existing data'**
  String get login_join;

  /// No description provided for @login_join_hint.
  ///
  /// In en, this message translates to:
  /// **'Choose where your data is kept, and enter the password you use on your other device.'**
  String get login_join_hint;

  /// No description provided for @login_join_button.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get login_join_button;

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

  /// No description provided for @nav_whatsNew.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get nav_whatsNew;

  /// No description provided for @whatsNew_newDatabase.
  ///
  /// In en, this message translates to:
  /// **'The database has a new version. Update the app on all your devices.'**
  String get whatsNew_newDatabase;

  /// No description provided for @whatsNew_v190ArchiveAccount.
  ///
  /// In en, this message translates to:
  /// **'Archive an account that you no longer use, when its balance is 0. Its history stays, and you can restore it later.'**
  String get whatsNew_v190ArchiveAccount;

  /// No description provided for @whatsNew_v190DiscardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard your latest changes, before they are synced, in the History page.'**
  String get whatsNew_v190DiscardChanges;

  /// No description provided for @whatsNew_v182Stores.
  ///
  /// In en, this message translates to:
  /// **'The app is now in the Microsoft Store and the Snap Store.'**
  String get whatsNew_v182Stores;

  /// No description provided for @whatsNew_v181MoneyColumns.
  ///
  /// In en, this message translates to:
  /// **'Import CSV files with separate Money out and Money in columns.'**
  String get whatsNew_v181MoneyColumns;

  /// No description provided for @whatsNew_v181Fees.
  ///
  /// In en, this message translates to:
  /// **'Import the fees of a CSV file: choose Money out for the fee column, next to the Amount column.'**
  String get whatsNew_v181Fees;

  /// No description provided for @whatsNew_v181SkippedLines.
  ///
  /// In en, this message translates to:
  /// **'The Column mapping window lists the lines that are not imported, with the reason.'**
  String get whatsNew_v181SkippedLines;

  /// No description provided for @whatsNew_v180AssetClasses.
  ///
  /// In en, this message translates to:
  /// **'Choose the asset classes of each investment, such as stocks, bonds or real estate.'**
  String get whatsNew_v180AssetClasses;

  /// No description provided for @whatsNew_v180Dashboard.
  ///
  /// In en, this message translates to:
  /// **'The Dashboard shows the amount and the percent of each asset class.'**
  String get whatsNew_v180Dashboard;

  /// No description provided for @whatsNew_v180ImportDetection.
  ///
  /// In en, this message translates to:
  /// **'The Import file page finds the columns, the date format and the number format of a CSV file.'**
  String get whatsNew_v180ImportDetection;

  /// No description provided for @whatsNew_v180ImportPreview.
  ///
  /// In en, this message translates to:
  /// **'The Column mapping window shows how the transactions will be imported, and how many.'**
  String get whatsNew_v180ImportPreview;

  /// No description provided for @whatsNew_v180Reconcile.
  ///
  /// In en, this message translates to:
  /// **'When you reconcile an account, the app shows the difference between the statement and the account.'**
  String get whatsNew_v180Reconcile;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'fr': return AppLocalizationsFr();
    case 'pt': return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
