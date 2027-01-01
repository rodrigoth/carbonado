# Carbonado Budget command line user guide

The Carbonado command line lets you use Carbonado Budget from a terminal. Command groups work like folders, and each command is an item in a folder.

The command line has two modes:
- **Interactive shell:** type commands one by one and see the result immediately.
- **Script mode:** run a text file, one command per line, from start to end.

The command line is always in English. The language chosen in the desktop app does not change it.

---

## 1. Start the command line

Start the CLI executable from a terminal:

```text
carbonado-cli
```

In the snap, the command is `carbonado-budget.cli`. It cannot open hidden files and folders of the home folder.

To start it from the source code, use `tool/run-cli.ps1` on Windows or `tool/run-cli.sh` on Linux, at the root of the repository. They accept the same options:

```powershell
./tool/run-cli.ps1
./tool/run-cli.ps1 --script november.txt
```

The database is stored in the user data folder. Use `--data-dir <folder>` to store it in another folder.

The program shows a banner with the disclaimer and asks for your Carbonado password.

At the first launch, it asks for your name and a new password, then shows a recovery code once. Save the recovery code, then type its last 4 characters to confirm. It is the only way back in if you forget the password. The desktop app uses the same password.

If the data is in the folder but its password file is missing, it asks for the recovery code and a new password. It then shows a new recovery code to confirm.

To join existing data, start with `--join` and `--join-user`. This only works if the device has no password yet. The CLI asks for the WebDAV app password, then your Carbonado password. With an agent token, the token replaces the password.

To restore a backup, start with `--restore <file>`. This only works if the device has no data and no password. The CLI asks for the password used at the time of the backup, or its recovery code. With the recovery code, it then asks for the code again and a new password. Agents cannot restore a backup.

Agents log in with a token. See [Run an agent](#run-an-agent).

### Startup options

| Option                             | What it does                                                       |
| ---------------------------------- | ------------------------------------------------------------------ |
| `--script <file>`                  | Runs the commands of a file. See Script mode.                      |
| `--token-file <file>`              | Logs in with the agent token in the file.                          |
| `--demo`                           | Opens a demo with sample data. See Demo.                           |
| `--data-dir <folder>`              | Uses the database of another folder.                               |
| `--join <address>`                 | WebDAV address of the folder to join. Needs `--join-user`.         |
| `--join-user <user>`               | User name on the WebDAV server, with `--join`.                     |
| `--join-certificate <fingerprint>` | SHA-256 fingerprint of the server certificate to trust, with `--join`. |
| `--restore <file>`                 | Restores a backup on a device without data.                        |
| `--debug`                          | Writes the log messages to the error output.                       |
| `--version`                        | Shows the version and the disclaimer, then exits.                  |
| `-h`, `--help`                     | Shows the help and exits.                                          |

---

### Demo

`--demo` opens 18 months of sample data in English. It asks for no password and uses no file, so your own data is not touched. Your changes are lost when the program closes: at `exit`, at `session/logout` or at the auto log off.

The `sync`, `ai`, `tokens` and `backup` commands, `session/password` and `session/recovery-code` do not exist in the demo. The agent token and the options `--join` and `--restore` have no effect.

```bash
carbonado-cli --demo
```

## 2. Move around

| Command          | What it does                                                                                              |
| ---------------- | --------------------------------------------------------------------------------------------------------- |
| `ls`             | Shows the folders and commands of the current folder.                                                     |
| `cd <folder>`    | Opens a folder. `cd ..` goes up one level, `cd /` goes to the root and `cd -` goes back to the previous folder. |
| `pwd`            | Shows the current folder.                                                                                 |
| `tree`           | Shows the tree under the current folder.                                                                  |
| `help`           | Lists the built-in commands.                                                                              |
| `help .`         | Describes the current folder and its content.                                                             |
| `help <command>` | Shows what a command does and the parameters it accepts.                                                  |
| `find <text>`    | Searches for a word in all folders and commands, and shows the full path of each result.                  |
| `status`         | Shows the session state and the login type: password or agent token.                                      |
| `exit` or `quit` | Closes the program.                                                                                       |

If the current folder has a command with the same name as a built-in command, the shell runs the command of the folder. For example, `status` inside `backup`, `sync` or `ai` runs `backup/status`, `sync/status` or `ai/status`. In the other folders, it shows the session state.

---

## 3. Run commands

- Type the name of the command and its arguments, separated by spaces.
- Arguments can be passed by position or by option name.
- Put values that contain spaces in quotes.
- Pass `?` instead of a value to list the possible choices, without running the command.
- Destructive commands ask for confirmation (`[y/N]`). Pass `--yes` to skip it. They are: `accounts/archive`, `accounts/delete`, `categories/archive`, `categories/delete`, `transactions/delete`, `import/discard`, `import/discard-all`, `import/discard-duplicates`, `history/discard`, `sync/remove-account` and `sync/rebuild`.
- Results are shown in tables. A message or an error is a `Result` row in a table with `Field` and `Value`. The examples below show the messages on a single short line.

---

## 4. Session commands

| Command                 | What it does                                                                              |
| ----------------------- | ----------------------------------------------------------------------------------------- |
| `session/logout`        | Closes the current session and goes back to the login.                                    |
| `session/password`      | Changes the password. Asks for the current one and the new one.                           |
| `session/recovery-code` | Shows the date of the current code and makes a new one. Asks for the current password. Type the last 4 characters of the new code to confirm. The old code stops working. |
| `tokens/create <name>`  | Creates an agent token. The token is shown only once.                                     |
| `tokens/list`           | Lists the agent tokens.                                                                   |
| `tokens/revoke <id>`    | Revokes an agent token.                                                                   |

Agent sessions cannot use the `tokens` commands, `backup/save`, `history/discard`, `sync/account`, `sync/remove-account`, `session/password`, `session/recovery-code`, `ai/ask`, `ai/provider`, `ai/add-provider`, `ai/edit-provider`, `ai/remove-provider`, `ai/key`, `ai/remove-key`, `ai/use` or `ai/limit`.

---

## 5. Budget commands

### Values

| Value       | Format                                                                             | Example              |
| ----------- | ---------------------------------------------------------------------------------- | -------------------- |
| Date        | `YYYY-MM-DD`                                                                       | `2026-11-05`         |
| Month       | `YYYY-MM`                                                                          | `2026-11`            |
| Amount      | Up to two decimals, with `.` or `,`. Negative is money out, positive is money in.  | `-12.50`, `2500`     |
| Account     | Name of the account. `?` lists the names.                                          | `Checking`           |
| Category    | Name of the category. `?` lists the names.                                         | `Groceries`          |
| Transaction | ID of the transaction, shown by `transactions/list`.                               | `85afe844f1eca01b…`  |

Optional parameters are shown `[in brackets]`. Pass them by position or by name, for example `--payee ACME` or `--payee=ACME`.

### Accounts

| Command                                                                   | What it does                                                           |
| ------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| `accounts/list`                                                           | Lists the accounts with their balance, note, transactions, last use and unreconciled transactions. |
| `accounts/create <name> <start-date> [balance] [on-budget] [closing-day] [--note] [--show-in-budget]` | Creates an account. `on-budget` and `--show-in-budget` are `true` by default. The name and the note can have up to 30 characters. |
| `accounts/update <account> [--name] [--balance] [--note] [--show-in-budget]` | Changes the name, the initial balance, the note or whether it shows in the budget. |
| `accounts/set-closing-day <account> [closing-day]`                        | Sets the closing day of a credit card. Without a day, it is cleared.   |
| `accounts/reconcile <account> <balance> <date> [--adjust]`                | Compares the account with a statement. See Reconciliation.             |
| `accounts/reconcile-classes <investment> <amounts> <date> [--adjust]`     | Reconciles an investment with one amount per asset class.              |
| `accounts/delete <account>`                                               | Deletes an account. An account with transactions cannot be deleted.    |
| `accounts/archive <account>`                                              | Archives an account with a balance of 0 and removes its plans after the current month. |
| `accounts/restore <account>`                                              | Restores an archived account. Its removed plans do not come back.      |
| `accounts/net-worth`                                                      | Shows the current net worth of current accounts and investments.       |
| `accounts/net-worth-year <year>`                                          | Shows the net worth at the end of each month of a year.                |
| `accounts/investment-gains <year>`                                        | Shows the gain of each investment per month of a year, and the total. |
| `accounts/performance <investment>`                                       | Shows the value, the money put in and the gain of an investment.       |
| `accounts/performance-months <investment>`                                | Shows the transfers, the gain, the money put in and the value of an investment per month. |
| `accounts/set-classes <investment> [classes]`                             | Sets the asset classes of an investment. Without a class, they are cleared. |
| `accounts/allocation`                                                     | Shows the amount and the percent of each asset class, across all investments. |

```text
carbonado> accounts/create Checking 2026-10-01 1000.00
Account Checking created.
carbonado> accounts/create Visa 2026-10-01 --closing-day 23
Account Visa created.
carbonado> accounts/create Savings 2026-10-01 500 false
Account Savings created.
carbonado> accounts/list

Name      Budget  Initial balance  Balance    Start       Note  Transactions  Last used  Unreconciled  Closing day  Asset classes  Archived
--------  ------  ---------------  ---------  ----------  ----  ------------  ---------  ------------  -----------  -------------  --------
Checking  on      €1,000.00        €1,000.00  2026-10-01        0                        0
Visa      on      €0.00            €0.00      2026-10-01        0                        0             23
Savings   off     €500.00          €500.00    2026-10-01        0                        0
```

Each investment is a saving line of the budget. `--show-in-budget false` hides it.

An archived account cannot be used for new transactions, transfers, imports, plans and reconciliations until it is restored. It keeps its transactions and its name, so a new account of the same type cannot use that name. A change that modifies its balance is refused. An archived investment shows in the budget only in the months and years where it has a planned or real amount. Post or discard the staged rows of an account before you archive it.

Performance of an investment:

- The money put in is the initial balance plus the transfers in, minus the transfers out. The gain is the value minus the money put in.
- The months go from the start date of the account to the current month. They follow the date of the transactions, not the budget month.
- A transfer that is not recorded before the reconciliation counts as a gain or a loss.
- The percent is the gain divided by the money put in. It is not an annual return. It is empty when the money put in is zero or negative.

```text
carbonado> accounts/performance-months Savings

Month    Transfers  Gain    Money put in  Value
-------  ---------  ------  ------------  -------
2026-10  €0.00      €0.00   €500.00       €500.00
2026-11  €200.00    €14.00  €700.00       €714.00
```

Asset classes of the investments:

- The classes are `stocks`, `bonds`, `real-estate`, `crypto`, `guaranteed-funds`, `savings`, `cash` and `other`. `savings` is for savings accounts. `guaranteed-funds` is for funds with a guaranteed capital. `cash` is for money that is not invested.
- With one class, the whole balance counts in it. With several classes, give one amount per class. The amounts must total the balance.
- `accounts/reconcile-classes` adds up the amounts and saves the new split. `accounts/reconcile` keeps the last split. A statement dated before the last one does not change the split.
- Transfers and other transactions follow the last split.
- An investment without a class is `Unclassified`. An investment with a zero or negative balance is not in the allocation.

```text
carbonado> accounts/set-classes Brokerage stocks:9500,cash:500
Account Brokerage updated.
carbonado> accounts/reconcile-classes Brokerage stocks:9900,cash:600 2026-10-31 --adjust true
Account Brokerage reconciled through 2026-10-31. Transactions locked: 0. Adjustment added: €500.00.
carbonado> accounts/allocation

Asset class  Amount     Share
-----------  ---------  -----
Stocks       €9,900.00  94.3%
Cash         €600.00    5.7%
```

### Categories

| Command                                          | What it does                                                                           |
| ------------------------------------------------ | -------------------------------------------------------------------------------------- |
| `categories/list [--month]`                      | Lists the categories with their usage: transactions, last use, average per month over the last 12 months and total of the year. `--month` is the current month by default. |
| `categories/create <name> <type> [recurrent] [--note]` | Creates a category. The type is `income`, `debt`, `expense` or `saving`. `recurrent` is `false` by default. The name and the note can have up to 30 characters. |
| `categories/update <category> [--name] [--recurrent] [--note]` | Changes the name, the recurrent flag or the note.                        |
| `categories/rename <category> <name>`            | Renames a category.                                                                    |
| `categories/archive <category>`                  | Archives a category and removes its plans after the current month.                     |
| `categories/restore <category>`                  | Restores an archived category. Its removed plans do not come back.                     |
| `categories/delete <category>`                   | Deletes a category. A category used by transactions or plans cannot be deleted.        |

The System Envelope is hidden. It is not listed and cannot be changed, archived, deleted or planned.

An archived category shows in the budget only in the months and years where it has a planned or real amount. It cannot be used for new transactions, transfers, imports and plans until it is restored. Its transactions keep it.

```text
carbonado> categories/create Groceries expense true
Category Groceries created.
carbonado> categories/create Salary income
Category Salary created.
carbonado> categories/create Emergency saving
Category Emergency created.
carbonado> categories/update Emergency --recurrent true
Category Emergency updated.
```

### Transactions

| Command                                                                                | What it does                                                    |
| -------------------------------------------------------------------------------------- | --------------------------------------------------------------- |
| `transactions/list <account>`                                                          | Lists the transactions of an account.                           |
| `transactions/create <account> <amount> <date> [category] [payee] [notes] [month]`     | Creates a transaction.                                          |
| `transactions/transfer <from> <to> <amount> <date> [category] [payee] [notes] [month]` | Moves a positive amount from one account to another.            |
| `transactions/update <id> [--amount] [--date] [--category] [--payee] [--notes] [--month]` | Changes a transaction. Both sides of a transfer change together, except the date: it changes only on the edited side. |
| `transactions/unlock <id>`                                                             | Unlocks a reconciled transaction. Both sides of a transfer are unlocked. |
| `transactions/delete <id>`                                                             | Deletes a transaction. Both sides of a transfer are deleted.    |

- Transactions of current accounts need a category. Transactions of investments do not have one.
- A transfer between a current account and an investment counts on its category, or otherwise on the line of the investment. Other transfers have no category.
- The budget month comes from the date and the closing day of the account. Pass `--month` to choose it.
- Reconciled transactions cannot change amount or date, and cannot be deleted. Unlock them first.

```text
carbonado> transactions/create Checking 2500 2026-10-25 Salary --payee ACME --month 2026-11
Transaction 85afe844f1eca01bf4d682145ff93b4e created.
carbonado> transactions/create Visa -45.30 2026-11-24 Groceries --payee Market
Transaction 4c13e14ac85c2ceb5fddc55388b912d0 created.
carbonado> transactions/create Checking -12.50 2026-11-05 Groceries
Transaction 67860b038054685fcde61c7ee94ca3ed created.
carbonado> transactions/transfer Checking Savings 200 2026-11-10 Emergency
Transfer created: 9c5ac27153edf12fc4d50452b1a777f4 and df250961a92f33afc9b00780e6ad043f.
carbonado> transactions/update 4c13e14ac85c2ceb5fddc55388b912d0 --amount -47.80
Transaction 4c13e14ac85c2ceb5fddc55388b912d0 updated.
carbonado> transactions/list Visa

Id                                Date        Month    Payee   Category   Transfer  Amount   Reconciled
--------------------------------  ----------  -------  ------  ---------  --------  -------  ----------
4c13e14ac85c2ceb5fddc55388b912d0  2026-11-24  2026-12  Market  Groceries            -€47.80
```

The closing day of Visa is the 23rd, so the purchase of 2026-11-24 counts in 2026-12.

### Reconciliation

Reconciliation checks an account against your bank statement. It uses the transaction date, not the budget month.

- The account balance is the initial balance plus all transactions up to the statement date.
- If the balances match, all transactions up to that date are locked.
- If they differ, nothing is locked and the command fails with exit code 4. Fix the transactions, or pass `--adjust true`.
- `--adjust true` adds a locked `Reconciliation Adjustment` for the difference, dated on the statement day. Current accounts use the System Envelope category.
- Adding a transaction, or moving one, to a date on or before the last statement date shows a warning.

```text
carbonado> accounts/reconcile Checking 640.00 2026-11-30
The balances do not match. Statement €640.00, account €650.00, difference -€10.00. Fix the transactions, or run again with --adjust true.
carbonado> accounts/reconcile Checking 650.00 2026-11-30
Account Checking reconciled through 2026-11-30. Transactions locked: 3.
carbonado> accounts/reconcile Savings 1000.00 2026-11-30 --adjust true
Account Savings reconciled through 2026-11-30. Transactions locked: 2. Adjustment added: €351.00.
```

### Plans

| Command                                   | What it does                                                                        |
| ----------------------------------------- | ----------------------------------------------------------------------------------- |
| `plans/set <category> <month> <amount>`   | Sets the planned amount of a category or an investment for a month.                 |
| `plans/copy <from> <to>`                  | Copies the plans of recurrent categories and investments to another month. Existing plans stay. |

```text
carbonado> plans/set Groceries 2026-11 300
Plan for Groceries in 2026-11 saved.
carbonado> plans/copy 2026-11 2026-12
Plans copied from 2026-11 to 2026-12: 1.
```

### Budget

| Command                       | What it does                                                          |
| ----------------------------- | --------------------------------------------------------------------- |
| `budget/categories <month>`   | Shows the planned, real and remaining amounts per category, with the totals. |
| `budget/summary <month>`      | Shows the carry in, the totals, the adjustments, the leftover and the planned leftover of a month. |
| `budget/year <year>`          | Shows the planned, real and remaining amounts per category and month, with the totals. |
| `budget/years`                | Lists the years that have plans or transactions.                      |

```text
carbonado> budget/categories 2026-11

Category       Type     Planned  Real       Remaining
-------------  -------  -------  ---------  ---------
Salary         income   €0.00    €2,500.00  €2,500.00
Groceries      expense  €300.00  €12.50     €287.50
Emergency      saving   €0.00    €200.00    -€200.00
Savings        saving   €0.00    €0.00      €0.00
Total income            €0.00    €2,500.00  €2,500.00
Total debt              €0.00    €0.00      €0.00
Total expense           €300.00  €12.50     €287.50
Total saving            €0.00    €200.00    -€200.00

carbonado> budget/summary 2026-11

Field             Value
----------------  ---------
Month             2026-11
Carry in          €1,000.00
Income            €2,500.00
Debt              €0.00
Expenses          €12.50
Savings           €200.00
Adjustments       €0.00
Leftover          €3,287.50
Planned leftover  €700.00
```

### Import

CSV files from banks and cards first go through a staging area. Post each row with its category, or discard it.

| Command | What it does |
| ------- | ------------ |
| `import/profile <account> <delimiter> <date-column> <date-format> [amount] [--payee] [--notes] [--decimal] [--encoding] [--skip] [--invert] [--money-out] [--money-in]` | Sets the column mapping of the CSV files of the account. Columns start at 1. In the amount column, negative is money out. `--money-out` is a debit or fee column and `--money-in` is a credit column. They can replace the amount column or be added to it. At least one of the three is needed. `--decimal` is `,` or `.`, by default `,`. `--encoding` is `utf8` or `latin1`, by default `utf8`. `--skip` is the number of header lines, by default 1. `--invert true` inverts the amount column, for files where money out is positive. |
| `import/preview <account> <file>` | Shows how the file is read, with the unreadable lines. Nothing is staged. |
| `import/stage <account> <file>` | Adds the rows of the file to the staging area. Rows already imported or linked are added and marked. Rows already staged are read again with the current profile. |
| `import/list [account]` | Lists the staged rows with their category and possible duplicates. |
| `import/post <id> [category] [--transfer] [--notes] [--month]` | Posts a row as a transaction with its category, or as a transfer to another account. `--month` is the month of the date by default. The row leaves the staging area. |
| `import/post-suggested [account]` | Posts all the rows with a suggestion, of the account or of all accounts, without the possible duplicates. The suggestions must be on: `settings/import-suggestions true`. |
| `import/link <id> [transaction]` | Links a row to a transaction of the same account, by default its possible match. The transaction takes the date of the row, and its description and notes if they are empty. A reconciled transaction does not change. The row leaves the staging area. |
| `import/discard <id>` | Removes a row from the staging area. Importing the file again brings it back. |
| `import/discard-all [account]` | Removes all staged rows of the account, or of all accounts. Importing the file again brings them back. |
| `import/discard-duplicates [account]` | Removes the possible duplicates of the account, or of all accounts. Importing the file again brings them back. |

Row IDs can be shortened to their first characters, as in `import/list`.

The Match column shows:

- **possible duplicate:** the same CSV line was already imported, or a transaction of the same account has the same amount, within 3 days.

The Suggestion column shows the category or the transfer account of similar past transactions. The column is hidden until the suggestions are turned on with `settings/import-suggestions true`. The payee is compared, or the notes if the payee is empty. Their dates, card numbers and references are ignored. The suggestion is empty when no transaction is similar enough, or when the similar ones have different categories.

```text
carbonado> import/profile Checking ; 1 dd/MM/yyyy 3 --payee 2
Column mapping of Checking saved.

carbonado> import/stage Checking ~/Downloads/november.csv
Staged 3 new rows.

carbonado> import/list Checking

Id        Account   Date        Payee    Amount     Match
--------  --------  ----------  -------  ---------  -----
973b93c8  Checking  2026-11-05  MERCADO  -€12.50
949d71fd  Checking  2026-11-06  CAFE     -€3.50
17cdfcf9  Checking  2026-11-07  SALARIO  €2,500.00

carbonado> import/post 973b93c8 Groceries
Transaction 0dc8937035080d4d15190880377f0e5e created.
```

### Settings

Amounts use the currency of the budget, in the English format. The currency is synced with your other devices. The import suggestions are off by default and synced too. Auto log off is set per device.

| Command                          | What it does                                                        |
| -------------------------------- | ------------------------------------------------------------------- |
| `settings/currency <currency>`   | Sets the currency: `EUR`, `BRL`, `USD`, `GBP`, `CHF` or `CAD`. The amounts are not converted. |
| `settings/import-suggestions <enabled>` | `true` suggests the category of the imported rows, `false` stops it. |
| `settings/auto-logoff <minutes>` | Sets the number of minutes without activity before the log off. From 1 to 120. |

The interactive shell logs off after this time without a command. The default is 10 minutes. Sessions with an agent token and scripts do not log off.

### Backup

| Command              | What it does                                                                  |
| -------------------- | ----------------------------------------------------------------------------- |
| `backup/save [file]` | Saves the data and the keys in one encrypted file. An existing file is replaced. Without `file`, updates the last backup. |
| `backup/status`      | Shows the last backup, and if its file is missing or there are changes after it. |
| `backup/verify`      | Checks that the file of the last backup is not damaged and opens. |

The password or the recovery code used at the time of the backup opens the data. To restore it, see `--restore` in [Start the command line](#1-start-the-command-line).

### AI chat

| Command                         | What it does                                                                                         |
| ------------------------------- | ---------------------------------------------------------------------------------------------------- |
| `ai/ask "<question>"`           | Asks a question about the budget.                                                                    |
| `ai/new`                        | Starts a new conversation.                                                                           |
| `ai/providers`                  | Lists the saved providers.                                                                           |
| `ai/presets`                    | Lists the names and URLs of known providers.                                                         |
| `ai/add-provider <name> <url>`  | Adds a provider and chooses it.                                                                      |
| `ai/provider <name>`            | Chooses a saved provider.                                                                            |
| `ai/edit-provider <provider>`   | Changes the name with `--name` or the URL with `--url`. A new URL removes the API key and the model. |
| `ai/remove-provider <provider>` | Removes a provider with its API key and model.                                                       |
| `ai/models`                     | Lists the models of the chosen provider.                                                             |
| `ai/refresh`                    | Downloads the list again.                                                                            |
| `ai/key`                        | Asks for the API key of the chosen provider and saves it.                                            |
| `ai/remove-key`                 | Removes the API key from the device.                                                                 |
| `ai/use <model>`                | Chooses the chat model. The name can be missing from the list.                                       |
| `ai/limit <limit> <number>`     | Changes a chat limit.                                                                                |
| `ai/status`                     | Shows the provider, the model, the limits and whether a key is saved.                                |

The chat can read the budget, but not change it. It works with any provider that has an OpenAI-compatible API. It first needs a provider and a model:

```text
ai/add-provider Mistral https://api.mistral.ai/v1
ai/key
ai/use <model>
ai/ask "How much did I spend on groceries this month?"
```

A local server, such as Ollama, usually needs no key:

```text
ai/add-provider Ollama http://localhost:11434/v1
ai/use <model>
```

The model must support function calling.

The chat answers in English, unless the question is in another language.

The provider can bill each question. The data needed for the answer is sent to the provider: names and balances of accounts, categories, planned and real amounts, net worth, and transactions with their date, budget month and payee. Notes are not sent. The conversation is not saved: it ends with the session or with `ai/new`. Check the answers, the model can be wrong.

Carbonado does not check how a provider uses or keeps your data. Read its privacy policy first. With an `http://` address outside your computer, the data and the key are not encrypted on the network.

To answer, the model requests lookups in the budget. It can request several in each round. `ai/limit` changes the limits:

| Limit          | Default | Values     | What it limits                                   |
| -------------- | ------- | ---------- | ------------------------------------------------ |
| `transactions` | 100     | 10 to 1000 | Transactions sent per lookup, newest first       |
| `lookups`      | 20      | 1 to 100   | Lookups per question                             |
| `rounds`       | 8       | 1 to 20    | Rounds of lookups per question                   |
| `seconds`      | 120     | 10 to 600  | Total time of a question, in seconds             |

Higher limits can cost more. If a question goes over `lookups`, `rounds` or `seconds`, it stops without an answer. The count and the total of the transactions always cover all the ones found.

The model list is saved on the device and stays available offline. `ai/models` downloads it if it is empty.

The providers, their API keys and models, and the limits are saved in the encrypted database of the device. They are not synced. The key is never shown.

---

## 6. Sync

Syncs the data with your other devices through a WebDAV server. With an `http://` address, the user name and password are not encrypted on the network.

| Command                                         | What it does                                                                        |
| ----------------------------------------------- | ----------------------------------------------------------------------------------- |
| `sync/account <address> <user> [--certificate]` | Checks and saves the WebDAV account. Asks for the app password. `--certificate` is the SHA-256 fingerprint of a server certificate to trust. |
| `sync/remove-account`                           | Removes the saved WebDAV account.                                                   |
| `sync/presets`                                  | Lists the addresses of Koofr and Synology.                                          |
| `sync/status`                                   | Shows the server, this device and the changes to sync.                              |
| `sync/run`                                      | Sends and receives changes now.                                                     |
| `sync/repair`                                   | Uploads the changes missing on the server, including those of other devices.        |
| `sync/check`                                    | Downloads all changes from the server and repairs damaged files.                    |
| `sync/rebuild-preview`                          | Counts the values of the local database that differ from the stored changes.        |
| `sync/rebuild`                                  | Rebuilds the local database from the stored changes.                                |

---

## 7. History

Carbonado keeps every change: when, who, the item, the field, and the value before and after. Only the changes that you discard before a sync are removed. Use it to see what an agent changed.

| Command                                        | What it does                                                        |
| ---------------------------------------------- | ------------------------------------------------------------------- |
| `history/list [--source] [--table] [--limit]`  | Lists the latest saves, from newest to oldest. 50 by default.       |
| `history/item <id>`                            | Lists all changes of an item, from oldest to newest.                |
| `history/unsent`                               | Lists the changes of this device that are not synced, with their number. |
| `history/discard [--from]`                     | Discards a change and all the newer ones. Asks for confirmation.    |

- `--source` is `user` or `agent`.
- `--table` is `accounts`, `import_profiles`, `categories`, `category_periods`, `transactions` or `budget_settings`.
- One line per saved item. `Added` lists its fields. `Changed` lists the changed fields, before → after.
- The `Id` column shows the first 8 characters of the item ID. `history/item` accepts this start or the full ID.
- Accounts and categories are shown by name, and dates as you type them.
- `history/discard` without `--from` discards the changes since the login. `--from` takes a number of the `Change` column of `history/unsent`.
- Discarded changes disappear from the history and cannot be restored. Changes that are already synced cannot be discarded. Import the discarded transactions of a file again.

### Run an agent

An AI agent logs in with an agent token. Each change made in a session with a token is marked `agent`.

1. Create a token with `tokens/create <name>`, or in the app, from the user menu, **Agent tokens**.
2. Copy the token. It is shown only once.
3. Give it to the agent in a file with `--token-file`, or in the `CARBONADO_TOKEN` environment variable.

```powershell
./tool/run-cli.ps1 --token-file $env:APPDATA\carbonado\agent.token --script agent_task.txt
$env:CARBONADO_TOKEN = '<token>'; carbonado-cli --script agent_task.txt
```

Each token unlocks the data with its own key slot. A device that already joined receives a new token at its next `sync/run`. If it can no longer log in, start with a new data folder and use `--join` again.

Revoke a token with `tokens/revoke <id>` when the agent no longer needs it.

```text
carbonado> history/list --source agent

When                 Who    Id        What
-------------------  -----  --------  -----------------------------------------------------------------------------------------
2026-11-17 20:58:15  agent  fbb951b8  Added transaction "Cafe" of 2026-11-17: account: Visa · category: Dining · amount: -€12.80
2026-11-17 20:58:14  agent  e8b1942d  Changed transaction "Market" of 2026-11-14: amount: -€54.20 → -€45.20
2026-11-17 20:58:14  agent  25d19534  Changed transaction of 2026-11-05: category: Groceries → Dining
```

---

## 8. Script mode

Run a script file with `--script`:

```text
carbonado-cli --script <file>
```

Or send the commands through standard input (`stdin`):

```bash
cat commands.txt | carbonado-cli
```

- Script mode asks for the password, or logs in with an agent token.
- Lines that start with `#` and empty lines are ignored.
- Destructive commands need `--yes` in script mode.
- The run stops at the first command that fails.

Example script `november.txt`:

```text
# Plan November and record the first expenses
plans/set Groceries 2026-11 300
plans/copy 2026-11 2026-12
transactions/create Checking -12.50 2026-11-05 Groceries --payee Market
transactions/create Visa -45.30 2026-11-24 Groceries --payee Market
budget/summary 2026-11
```

```text
carbonado-cli --script november.txt
```

### Exit codes

| Code | Meaning                                                                                           |
| ---- | ------------------------------------------------------------------------------------------------- |
| 0    | Success.                                                                                          |
| 1    | The command failed.                                                                               |
| 2    | Invalid syntax, unknown command, or missing `--yes` confirmation in script mode.                  |
| 3    | Login failed.                                                                                     |
| 4    | Action refused. For example: a token command in an agent session, different balances in a reconciliation, or an untrusted certificate. |
