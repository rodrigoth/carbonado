# Carbonado Budget

A personal budget tool to plan each month and compare it with what you really spend.

Website: [carbonadobudget.org](https://carbonadobudget.org)

<a href="https://apps.microsoft.com/detail/9PN0HQQRMJTG">
  <img src="https://get.microsoft.com/images/en-us%20dark.svg" height="56" alt="Get it from Microsoft">
</a>
<a href="https://snapcraft.io/carbonado-budget">
  <img src="https://snapcraft.io/en/dark/install.svg" height="56" alt="Get it from the Snap Store">
</a>

## What is Carbonado Budget

The main idea of Carbonado Budget is to plan your months ahead. It is inspired by the envelope method.

Before a month starts, you estimate your income and split it between categories, such as food, rent and savings. You then have a good idea of how much money you will have at the end of the month. No more feeling bad about spending money: you planned for it.

Unlike zero-based budgeting, Carbonado does not ask you to assign every cent of your income. During the month, you compare each planned amount with what you really spend. At the end, whatever is left, positive or negative, moves to the next month as one total, and every category starts fresh.

You can also settle the balance yourself before the month ends. I prefer this: I send what is left to my savings account, or take from it what is missing. The choice is yours.

## Features

- Monthly and yearly views of planned and real amounts.
- CSV import with settings saved per account.
- Account reconciliation with the balance of a bank statement.
- A history of every change to accounts, categories, plans, transactions and settings. The latest changes can be discarded before they are synced.
- An encrypted local database, unlocked by a password. A recovery code can reset a lost password.
- A backup of your data in one encrypted file, from **Settings**, the status bar or with `backup/save`. The status bar shows if there are changes that are not backed up, or if the last backup file is missing. **Verify** or `backup/verify` checks the file. Restore it on a device without data, from the login screen or with `--restore`.
- Optional sync between devices through a WebDAV server: your own NAS or an online provider. The data is encrypted, and the server cannot read it.
- A desktop GUI and a command-line interface that share the same data.
- A GUI in English, French and Brazilian Portuguese.
- A currency for the budget: euro, Brazilian real, US dollar, pound sterling, Swiss franc or Canadian dollar.
- An optional AI chat, with the provider of your choice or a local model, to ask questions about your budget. It cannot change anything.
- Agent tokens for AI agents and scripts, whose changes are marked in the history.
- Runs on Windows, installed from the Microsoft Store, and on Linux, installed from the Snap Store or a deb package.

## Try the demo

**Try the demo** in the login screen opens the app with 18 months of sample data. No password is needed. You can change everything: the data stays in memory and disappears when you exit the demo. Your own data is not touched.

Sync, AI chat, passwords, recovery codes and agent tokens are not available in the demo.

## How it works

1. **Add your accounts.** Each account, for example a bank account, cash or a credit card, has an initial balance. Current accounts count in your budget. The value of an investment does not affect the budget, but a transfer to or from it does. The transfer counts on its category or, without one, on the line of the investment. Archive an account that you no longer use, when its balance is 0: it keeps its history and is no longer offered for new transactions. Restore it to use it again.
2. **Set a closing day if needed.** Any account can have a closing day. Transactions dated after the closing day count for the next month. Use it for credit cards.
3. **Create categories.** Each category has one of four types: income, debt (like loan repayments), expense or saving. Archive a category that you no longer use: it keeps its history and shows only in the months where it has a planned or real amount. Restore it to use it again.
4. **Plan each month.** Set a planned amount for each category. Plans are only targets and do not move money.
5. **Record transactions.** Type them by hand or import a CSV file from your bank. The import settings are saved per account. Transfers between current accounts have no category and do not change the budget.
6. **Compare planned and real.** For each category, Carbonado shows the planned amount, the real amount and what remains. A yearly view shows the same figures month by month.
7. **Carry over the leftover.** The leftover is what stays from the month after the real income and spending:

   ```text
   Leftover = carry in + income − debt − expenses − savings + adjustments
   ```

   - **Carry in:** the leftover of the previous month, plus the initial balances of the current accounts opened that month.
   - **Adjustments:** the corrections you choose to add when a current account does not match the bank statement during reconciliation.

   The leftover becomes the carry in of the next month. A negative leftover is carried over as a negative balance.
8. **Check the planned leftover.** It is what stays at the end of the month if everything goes as planned. It has the same formula and the same carry in, with the planned income, debt, expenses and savings. The carry in uses the real leftover of the previous month, so enter the transactions of that month first.
9. **Follow your investments.** Reconcile each investment with its current value, for example every month. In the **Accounts** page, **Performance** shows its value, the money put in and the gain, in total and per month:

   ```text
   Money put in = initial balance + transfers in − transfers out
   Gain = value − money put in
   ```

   The **Dashboard** shows the gains of all your investments per month of the year.

   - Record the transfers before the reconciliation. A missing transfer counts as a gain or a loss.
   - The percent is the gain divided by the money put in. It is not an annual return.

   To see how your investments are split, choose the **Asset classes** of each one in the **Accounts** page, such as stocks, bonds, real estate, savings accounts or cash. If an account has several classes, for example stocks and money that is not invested, enter one amount per class. The **Dashboard** shows the amount and the percent of each class.

   - Reconcile an investment with one amount per class, or with only the total to keep the last split.
   - Transfers between two reconciliations follow the last split.
   - An investment with a zero or negative balance is not in the allocation.

## Several devices

You can use the same budget on several devices. The devices sync through an online folder that all of them can reach. Open **Sync** and choose where to keep the data:

- **Koofr:** an online storage service, for users without a server. The free plan is enough. The screen shows how to create the account and the password.
- **Synology NAS:** needs the WebDAV Server package with HTTPS.
- **Other WebDAV server:** needs the full address of the folder.

How it works:

- Each device keeps a full local copy and works offline.
- The first sync starts when you connect or join. After that, press **Sync now** to send and receive changes.
- The data on the server is encrypted. The server cannot read your budget.
- Changes are merged field by field. When two devices change the same field, the newest change wins. Keep the clocks of the devices correct.

### Add a new device

On the new device, choose **Join my existing data** at login. Choose where your data is kept, sign in to it, and enter the password you use on your other device.

A device can already have its own data, protected by another password. In this case, **Sync now** shows **Data of another password**. Enter the password of your other device and press **Join**:

- The device keeps its data and sends it to the server on the next sync.
- It then uses the password of your other device.
- Its old password, recovery code and agent tokens stop working.

## Command-line interface

`carbonado-cli` lets you work on the same budget from a terminal. It uses the same data and the same rules as the GUI. See the [CLI user guide](docs/carbonado_cli_user_guide.md).

- **Interactive shell:** commands are organized like folders. Browse them with `cd` and `ls`, or run a full path like `/budget/summary 2026-12`.
- **Script mode:** run the commands of a file with `--script <file>`, or send commands through standard input.
- **Join at first login:** `--join <address> --join-user <user>` sets up a new device from WebDAV. It asks for the WebDAV app password and your password. With an agent token, the token replaces the password. Add `--join-certificate <fingerprint>` to trust a server certificate by its SHA-256 fingerprint.
- **Demo:** `--demo` opens sample data without a password. Nothing is saved.
- **Data folder:** `--data-dir <folder>` uses a database in another folder.

## AI chat

Ask questions about your budget, for example "How much did I spend on groceries this month?". The chat is optional and works with any provider that has an OpenAI-compatible API, in the cloud or on your own computer.

1. In **Settings**, add a provider: a name and its base URL. Common providers, such as OpenAI, Anthropic, Google Gemini, Mistral, OpenRouter or Ollama, can be filled in for you.
2. Save the API key of the provider, if it needs one. Choose a model from the list, or type its name. The model must support function calling.
3. Ask your questions in **AI chat**, or with `ai/ask` in the CLI.

- **Read-only:** the model cannot change your budget.
- **Privacy:** see the [privacy policy](PRIVACY.md). Carbonado does not check how a provider uses or keeps your data. Read its privacy policy first. With an `http://` address outside your computer, the data and the key are not encrypted on the network.
- **Data sent to the provider:** your questions, the current conversation and the data needed for the answer. This is the names and balances of accounts, the categories, the planned and real amounts, the net worth, and the transactions with their date, budget month, amount and payee.
- **Data not sent:** your notes, the change history, the staged imports and your password.
- **Conversation:** it is not saved. It disappears with a new conversation, at logout or when the app closes.
- **API key:** it is saved in the encrypted database of the device and is not synced. A new URL removes the key.
- **Report:** **Report inappropriate content** opens the [contact page](https://carbonadobudget.org/contact/). Nothing is filled in or sent for you.
- **Cost:** the provider can bill each question. The limits in **Settings** reduce the cost of a question.

Without a provider and a model, no budget data is sent.

## AI agents

AI agents and scripts can work on your budget through the CLI.

- Create an agent token in the GUI or in the CLI. The token is shown only once.
- The agent passes the token with `--token-file <file>` or the `CARBONADO_TOKEN` environment variable. No password is needed.
- Changes made with a token are recorded as agent changes in the history, so you can see what an agent did.
- Agent sessions cannot change the password, make a recovery code, manage tokens, ask questions to the AI chat, change its providers, key, model or limits, change the sync account or discard changes.
- You can revoke a token at any time.
- Tokens reach your other devices through sync. Sync both devices before using a new token on another device, and after revoking one.

---

## Installation

### Microsoft Store

On Windows, install **Carbonado Budget** from the [Microsoft Store](https://apps.microsoft.com/detail/9PN0HQQRMJTG). Run `carbonado-cli` in a terminal to use the CLI.

Uninstalling the app deletes its data.

The app does not see the data of the MSIX package from earlier releases. Use sync to move it before you uninstall the old app.

### Run from source

Requirements on Windows: Flutter and Visual Studio with the **Desktop development with C++** workload.

Requirements on Linux: Flutter and the build packages. On Ubuntu or Debian:

```bash
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev
```

On Windows:

- `./tool/run-gui.ps1` starts the GUI. `--seed` first adds demo data to the development database. Start the app once and create a password before you use it.
- `./tool/run-cli.ps1` starts the CLI.
- `flutter build windows --release` in `carbonado_gui/` builds `carbonado_gui\build\windows\x64\runner\Release\carbonado.exe`.

On Linux:

- `./tool/run-gui.sh` starts the GUI, with the same options.
- `./tool/run-cli.sh` starts the CLI.
- `flutter build linux --release` in `carbonado_gui/` builds `carbonado_gui/build/linux/x64/release/bundle/carbonado`.

Runs from source keep their data in `%APPDATA%\carbonado\carbonado-dev`. Release builds outside the Microsoft Store use `%APPDATA%\carbonado\carbonado`. On Linux, `$XDG_DATA_HOME` replaces `%APPDATA%`, with `~/.local/share` as the default. `$CARBONADO_DATA_HOME` replaces both.

### deb package

`tool/build-deb.sh` builds `dist/carbonado_<version>_amd64.deb` with the GUI and the CLI. It needs Ubuntu 22.04, Debian 12 or a newer version.

1. Run `./tool/build-deb.sh`. The requirements are the same as to [run from source](#run-from-source).
2. Run `sudo apt install ./dist/carbonado_<version>_amd64.deb` to install or update Carbonado.
3. Start **Carbonado Budget** from the applications menu, or `carbonado-cli` in a terminal.

The installed app keeps its data in `~/.local/share/carbonado/carbonado`. Uninstalling keeps it.

Each GitHub release contains the deb and its checksum. Download both files to the same folder, then check the deb:

```bash
sha256sum -c carbonado_<version>_amd64.deb.sha256
```

### Snap package

To install the published version, run `sudo snap install carbonado-budget`.

`snapcraft` builds `dist/carbonado-budget_<version>_amd64.snap` with the GUI and the CLI. Only committed changes are included.

1. Run `sudo snap install snapcraft --classic` once.
2. Run `mkdir -p dist && snapcraft pack --output dist`. Snapcraft downloads Flutter and builds in a container. Before you build a newer version, run `snapcraft clean carbonado`.
3. Run `sudo snap install --dangerous ./dist/carbonado-budget_<version>_amd64.snap` to install or update Carbonado.
4. Start **Carbonado Budget** from the applications menu, or `carbonado-budget.cli` in a terminal.

The installed app keeps its data in `~/snap/carbonado-budget/common/carbonado/carbonado`. Updates keep it. Removing the snap deletes it.

The snap does not see the data of the deb package. Use sync to move it.

The snap cannot open hidden files and folders of the home folder, like `~/.config`. This also applies to `--token-file`, `--script` and `--data-dir`.

---

## Architecture

### Repository structure

```text
carbonado/
 ├── carbonado_gui/                 # Flutter GUI app
 ├── carbonado_cli/                 # Pure Dart CLI app
 │
 ├── packages/
 │     ├── carbonado_domain/        # Pure Dart business logic (core)
 │     ├── carbonado_platform/      # Platform abstraction interfaces and services
 │     └── carbonado_ui/            # Shared Flutter UI components and navigation
 │
 ├── assets/logo/                   # SVG source of the logo
 ├── docs/                          # User and developer documentation
 ├── packaging/linux/               # Linux menu entry
 ├── site/                          # Website, in English, French and Brazilian Portuguese
 ├── snap/                          # Snap package definition
 └── tool/                          # Workspace tooling scripts
```

### Projects

#### carbonado_gui

A Flutter desktop app (`lib/main.dart`). Provides the login screen, the navigation shell and the budget pages.

Depends on `carbonado_domain`, `carbonado_platform` and `carbonado_ui`.

#### carbonado_cli

A pure Dart command-line app. See [Command-line interface](#command-line-interface).

Depends on `carbonado_domain` and `carbonado_platform`.

#### carbonado_domain

Framework-independent business logic: login and key slots, services, command tree definitions, encrypted local database, repositories, sync and domain models.

Depends on `carbonado_platform`. This package adds no dependency on Flutter or the UI.

#### carbonado_platform

Interfaces and implementations of the platform services:
- `ApplicationPaths`
- `AppVersion`
- `SystemUserName`
- `PlatformNotifier`
- `LogService`

Used by `carbonado_domain`, `carbonado_gui` and `carbonado_cli`.

#### carbonado_ui

Shared Flutter code: the widgets, dialogs and form fields of the pages, the translations, the status colors and the navigation (`PageNavController`, `PageNavigator`). Another app, such as an Android version, can reuse it.

Depends on `carbonado_domain`. Used by `carbonado_gui`.

### Architecture goals

- The business logic stays in pure Dart (`carbonado_domain`) so it can be tested without Flutter.
- Platform-specific services are isolated in `carbonado_platform`.
- Shared Flutter widgets and navigation are in `carbonado_ui`.
- The GUI and the CLI share the same domain and platform layers, and can be developed and tested independently.

---

## Feedback and contributions

Send bugs and ideas to [feedback@carbonadobudget.org](mailto:feedback@carbonadobudget.org). Do not include private data.

Carbonado is open source, but not open to contributions. The GitHub repository is a read-only mirror.

---

## Disclaimer

Carbonado is a personal budget tool. It does not give financial, accounting or tax advice.

- The amounts shown can contain errors. Check your balances and transactions against the official statements from your bank.
- The answers of the AI chat can be wrong. Check them in the app.
- You are responsible for your data, your backups and the decisions you make from the app.
- You are responsible for the changes made by the AI agents and scripts you give a token to.
- **If you lose both your password and your recovery code, your data cannot be recovered.** Nobody, including the authors, can decrypt it or reset the access. Keep the recovery code in a safe place.

Carbonado is provided "as is", without any warranty. To the extent permitted by law, the authors are not liable for losses or damages related to its use. See sections 15 and 16 of the [LICENSE](LICENSE).

---

## License

Carbonado is distributed under the GNU General Public License v3.0 or later (`GPL-3.0-or-later`). See [LICENSE](LICENSE).

You are free to create a fork, but do not publish it under the name Carbonado or Carbonado Budget.
