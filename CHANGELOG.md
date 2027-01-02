# Changelog

## [Unreleased]

- The new **What's new** page shows the main changes of each version. After an update, a dot marks it in the menu until you open it.
- A click on the version number opens the **What's new** page.
- The tooltip of the **Net worth** chart is no longer cut off in January.
- Archive an account that you no longer use, and restore it later, in the **Accounts** page or with `accounts/archive` and `accounts/restore`. Its balance must be 0. It keeps its transactions, and past budgets and net worth do not change. Archiving removes its planned amounts after the current month.
- `accounts/list` has an **Archived** column.
- Discard your latest changes before they are synced. The **History** page highlights them, and the icon of a change discards it and all the newer ones. In the CLI, use `history/unsent` and `history/discard`, which discards the changes since the login by default.
- The database has a new version. Update the app on all your devices.
- **Report inappropriate content** opens the new [contact page](https://carbonadobudget.org/contact/). Send problems and ideas by email.

## [1.8.2] - 2027-01-01

- The app is the same as 1.8.1. This version brings it to the Microsoft Store and the Snap Store.

## [1.8.1] - 2026-12-31

- Import CSV files with separate **Money out** and **Money in** columns. The app finds them when each line fills only one.
- Import the fees of a CSV file: choose **Money out** for the fee column, next to the **Amount** column.
- The **Column mapping** window lists the lines that are not imported, with their number and the reason, and shows them in red in the file preview.
- `import/profile` accepts `--money-out` and `--money-in`.
- The database has a new version. Update the app on all your devices.

## [1.8.0] - 2026-12-31

- Choose the asset classes of each investment, such as stocks, bonds, real estate, savings accounts or cash. An investment can have several classes, with one amount per class.
- The **Dashboard** and `accounts/allocation` show the amount and the percent of each class, across all investments.
- Reconcile an investment with one amount per class, or with only the total to keep the last split.
- The **Dashboard** shows the budget first, then the net worth and the investments.
- The reconcile dialog shows the current balance, and the statement, the account and their difference when they do not match.
- The **Import file** page finds the columns, the separator, the date format and the number format of a CSV file. To correct a column, use the menu above it.
- When a date can be read in more than one way, the app asks which day it means.
- The **Column mapping** window shows how the transactions will be imported, and how many.
- The database has a new version. Update the app on all your devices.

## [1.7.0] - 2026-12-29

- Save a backup of your data in one encrypted file, from **Settings**, the status bar or with `backup/save`. The next backups update the same file.
- Check that the backup file is not damaged and opens, in **Settings** or with `backup/verify`.
- Restore a backup on a device without data, from the login screen or with `--restore`.
- The status bar and `backup/status` show if there are changes that are not backed up, or if the backup file is missing.
- The **Settings** page has four sections, with one setting per row and a short explanation of each one.
- After creating a password, a new user can save a backup or set up the sync right away.
- Setting up the sync is simpler. Choose **Koofr**, a **Synology NAS** or another WebDAV server, and follow the steps on the screen. The app builds the server address for Koofr and Synology.
- In the app, the first sync starts when you connect or join.
- Agent sessions cannot change the sync account or see its user name.
- A server address with a user name or a password in it is refused.
- Sending many changes is faster: the sync sends several files at the same time.
- Fixed a cancelled sync that downloaded everything again: the next sync continues where it stopped.
- Joining your existing data at login has the same choices.
- The [privacy policy](PRIVACY.md) explains what the sync server receives, such as your email address with Koofr.
- Removed the Nextcloud, kDrive and pCloud presets. Use **Other WebDAV server** for them.
- Fixed `status` inside the `backup`, `sync` and `ai` folders of the CLI: it runs the command of the folder instead of showing the session state.

## [1.6.2] - 2026-12-28

- The app is now called **Carbonado Budget**. The commands and the data folders keep their names.
- On Windows, install the app from the Microsoft Store. The releases no longer contain an MSIX package.
- The Microsoft Store app does not see the data of the MSIX package. Use sync to move it, and check it in the new app, before you uninstall the old one: uninstalling deletes its data.

## [1.6.1] - 2026-12-27

- Fixed Tab in a planned amount of the **Monthly budget** page: it moves to the next planned amount instead of the left menu.
- The import suggests the category of each row, or the account of a transfer, from similar past transactions. It is off by default: turn it on in **Settings** or with `settings/import-suggestions`.
- **Post** in the **Import file** page and `import/post-suggested` post all the rows with a suggestion, without the possible duplicates.
- The sync status counts the tokens, passwords and recovery codes that are not sent yet as changes to send.
- Fixed a revoked token or an old password that could work again after a sync, when the clocks of the devices differ.
- Joining the same server again keeps the changes to tokens and recovery codes that are not sent yet.

## [1.6.0] - 2026-12-26

- The **Monthly budget** page and `budget/summary` show the planned leftover: what stays at the end of the month if everything goes as planned.
- The carry in includes the initial balances of the current accounts opened that month. The separate starting balances are removed from the **Monthly budget** page, `budget/summary` and the AI chat.
- The leftover is named **Solde** in French, instead of Reste, and **Saldo** in Portuguese, instead of Sobra.
- Archive a category that you no longer use, and restore it later, in the **Categories** page or with `categories/archive` and `categories/restore`. An archived category shows only in the months and years where it has a planned or real amount. Archiving removes its planned amounts after the current month.
- `categories/list` has an **Archived** column.
- See the performance of an investment in the **Accounts** page or with `accounts/performance` and `accounts/performance-months`: its value, the money put in and the gain, in total and per month.
- The **Dashboard** shows the gains of your investments per month of the year, also with `accounts/investment-gains`.
- **Try the demo** in the login screen opens the app with sample data, without a password. Your changes are not saved. In the CLI, use `--demo`.
- Fixed an error at log off after opening **Settings** without an AI provider.
- The AI model is chosen in a single **Model** field in **Settings**. It suggests the models of the downloaded list while you type.

## [1.5.1] - 2026-12-25

- **Report inappropriate content** in the **AI chat** page opens a form on GitHub.
- A [privacy policy](PRIVACY.md) explains which data is stored and sent.

## [1.5.0] - 2026-12-25

- Carbonado can be built as a snap, with the GUI and the CLI (`carbonado.cli`).
- The GUI is available in English, French and Brazilian Portuguese. Choose the language in **Settings**. The first launch uses the system language, or English.
- Amounts follow the language of the GUI. The CLI shows them in the English format, like `€1,234.56`.
- Choose the currency of the budget in **Settings** or with `settings/currency`: euro, Brazilian real, US dollar, pound sterling, Swiss franc or Canadian dollar. The amounts are not converted. The currency is synced with your other devices.
- The **AI chat** works with any OpenAI-compatible provider, in the cloud or on your own computer. Add, edit and remove providers in **Settings** or with the `ai/` commands. The API key is optional, and a model name can be typed. Saved keys and models are kept.
- A privacy message replaces the data retention and the address of the prices of each provider. Carbonado does not check how a provider uses your data.
- In the CLI, `ai/provider` uses the provider names as shown by `ai/providers`, like `Mistral`.
- The window can be placed on one half of the screen.
- All dates in the GUI use `YYYY-MM-DD`, except the titles written in words.
- The AI chat answers in the language of the app. In the CLI, it answers in English. A question in another language gets its answer in that language.

## [1.4.0] - 2026-12-24

- The GUI and the CLI also run on Linux, from a deb package.
- The **AI chat** works with Scaleway, OVHcloud or Mistral, each with its own API key and model. The data retention of each provider is shown.
- The model prices are replaced by the address of the official prices.
- Fix: the **Remaining** of income categories has the correct sign, in the GUI and the CLI. It is positive when you receive more than planned and negative when you receive less.
- Fix: accounts created with version 1.0.0 are kept in a rebuild and received on the other devices.

## [1.3.0] - 2026-12-21

- An optional AI chat answers questions about the budget, in the **AI chat** page and with `ai/ask`. It uses the models of Scaleway with your own API key, and cannot change the budget.
- The data needed for the answer is sent to Scaleway, without your notes. Without an API key, nothing is sent.
- **Settings** and the `ai/` commands set the API key, the model and the limits of a question.
- Agent sessions cannot use the chat or change its settings.
- The disclaimer is shown in the GUI and the CLI.
- The CLI keeps line breaks in tables and removes control characters.

## [1.2.2] - 2026-12-21

- Fix the tests on Windows. The app does not change.

## [1.2.1] - 2026-12-21

- The database is closed when opening it fails.

## [1.2.0] - 2026-12-21

- An imported row can be linked to a chosen transaction of the same account, in the GUI and with `import/link`.
- A row that the bank changed is marked as a possible duplicate.
- A link takes the date of the row and fills in an empty description and empty notes. A reconciled transaction does not change.
- Changing the date of one side of a transfer no longer changes the date of the other side.
- The account card and `accounts/list` show the date of the last imported transaction.
- Two accounts of the same type can no longer have the same name.
- The account groups are renamed **Current accounts** and **Investments** in the GUI and the CLI.

## [1.1.1] - 2026-12-19

- A category whose plans are all 0 can be deleted.

## [1.1.0] - 2026-12-19

- Investments are saving lines of the budget. Transfers without a category to them count there.
- The **Show in budget** setting hides the line of an investment.
- The database moves to version 2.
