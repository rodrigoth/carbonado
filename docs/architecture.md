# Carbonado Budget architecture overview

System-level architecture of Carbonado.

## Repository structure

```text
root/
 ├── carbonado_gui/            # Flutter desktop GUI
 ├── carbonado_cli/            # Pure Dart CLI
 ├── packages/
 │     ├── carbonado_domain/   # Business logic, local database, sync engine
 │     ├── carbonado_platform/ # Platform abstractions and system integrations
 │     └── carbonado_ui/       # Shared Flutter widgets and navigation
 ├── tool/                     # Workspace scripts
 └── docs/                     # Context and user documentation
```

## Product goals and constraints

- **Audience:** non-technical users first (no server or Docker, a WebDAV account chosen from a list of providers). The CLI serves advanced users and AI agents.
- **Platform:** Flutter desktop on Windows and Linux. The pure Dart core can be reused on other systems.
- **Installation:** user rights only. The data is in the user data folder.
- **Sync:** manual, from the sync button of the GUI or a CLI command. In the GUI, the first sync starts when the device connects or joins.
- **Language:** the GUI is in English, French or Brazilian Portuguese (`AppLanguage`). `LanguageService` saves the choice in the `language` file next to `app.db`, so the login screen can read it. Without a choice, it uses the system language, or English. The CLI is always in English.
- **What's new:** the GUI page lists the changes of each version (`releaseNotesList`). Each release adds its texts there and in the `.arb` files. `WhatsNewService` saves the last version seen in the `whats_new` file next to `app.db`. The menu shows a dot when it is not the current version. An installation without data starts without the dot.
- **Amounts:** one currency for the whole budget (`AppCurrency`, euro by default). `SettingsService` saves its code in `budget_settings`, so it is synced. A change does not convert the amounts. `Money` uses the format of the language: `€1,234.56`, `1 234,56 €` or `€ 1.234,56`. The CLI uses the English format.
- **Dates:** `YYYY-MM-DD` in every language, in the GUI and the CLI. Titles written in words follow the language.

## Packages

### carbonado_gui

`lib/main.dart`. The login, the navigation shell and one page per module: `dashboard`, `budget`, `transactions`, `ai_chat`, `import`, `accounts`, `categories`, `sync`, `history`, `settings`, `whats_new`.

Each module is in `lib/view/<module>/`:

```text
<module>_controller.dart          ChangeNotifier, created by the view with Provider
<module>_view.dart                Layout: header and content
widgets/<module>_header_bar.dart
widgets/<module>_content.dart
widgets/*_dialog.dart             Forms of the module
```

- Shared widgets, dialogs and translations come from `carbonado_ui`.
- Pages stay alive. Each controller reloads when its page is shown.
- A language change recreates the pages and keeps the current one open.

### carbonado_cli

`bin/carbonado_cli.dart`, compiled with `dart compile exe`. An interactive REPL and a script mode, with the same database and services as the GUI.

### carbonado_domain

- `ai/`: model list and chat client for OpenAI-compatible providers, and the read-only lookups the model can request (`AiLookups`).
- `api/`: services for the GUI and the CLI (`AccountService`, `CategoryService`, `TransactionService`, `ReconciliationService`, `PlanService`, `BudgetService`, `HistoryService`, `ImportService`, `SettingsService`, `LanguageService`, `WhatsNewService`, `AgentTokenService`, `VaultService`, `WebDavAccountService`, `BackupService`, `RebuildService`, `AiModelService`, `AiSettingsService`, `AiChatService`) and the `OpResult` result type.
- `auth/`: login with a password or an agent token (`LoginService`).
- `vault/`: key slots that lock the master key, and block encryption.
- `command/`: typed descriptors of the command tree, argument binding, access checks and output models. Used by the CLI.
- `core/`: domain configuration and constants.
- `database/`: SQLite schema and connection (`AppDatabase`).
- `demo/`: sample data of the demo (`DemoData`).
- `dto/`: typed service results (`BudgetMonth`, `MonthSummary`, `ReconciliationResult`, `SyncReport`, `HistoryLine`, `UnsentChanges`, `ImportProfile`, `ImportPreview`, `StagedTransaction`, `YearOverview`, `NetWorth`, `AssetSplit`, `AssetAllocation`).
- `entities/`: synced domain entities.
- `repository/`: SQLite repositories, the block writer and the `LocalStore` entry point.
- `strings/`: texts shown to the user in English, French and Brazilian Portuguese, also used by the history descriptions.
- `sync/`: device clock (`SyncClock`), WebDAV client, manual sync engine (`SyncService`).
- `util/`: date and amount parsing, CSV reading, ID generation.

### carbonado_platform

- `ApplicationPaths`: data folder under `%APPDATA%` on Windows, `$CARBONADO_DATA_HOME`, `$XDG_DATA_HOME` or `~/.local/share` on Linux. The snap sets `CARBONADO_DATA_HOME` to `$SNAP_USER_COMMON`, which updates do not change.
- `SystemUserName`: full name of the Windows or Linux user, or the login name if there is none. Default name at first launch.
- `LogService`, `PlatformNotifier`.
- `AppVersion`: the only place where the version is written. The GUI, the CLI and the builds read it.

### carbonado_ui

Shared Flutter code, so that another app (such as Android) can reuse it:
- `lib/view/common/`: widgets, dialogs, form fields, labels and `ViewSettings` shared by the pages.
- `lib/widgets/`: panel bar, dropdown, buttons, toggle button, snack messages.
- `lib/l10n/`: translations in English, French and Brazilian Portuguese (`AppLocalizations`). After editing an `.arb` file, run `flutter gen-l10n` in `packages/carbonado_ui`.
- Status colors and navigation (`PageNavController`, `PageNavigator`).

## Dependency rules

```text
carbonado_gui    -> carbonado_ui, carbonado_domain, carbonado_platform
carbonado_cli    -> carbonado_domain, carbonado_platform
carbonado_ui     -> carbonado_domain
carbonado_domain -> carbonado_platform
```

- `carbonado_domain` and `carbonado_platform` stay pure Dart.
- `carbonado_cli` never depends on Flutter or `carbonado_ui`.

## Local database (`app.db`)

- Path: `%APPDATA%\carbonado\carbonado\app.db` for release builds, `%APPDATA%\carbonado\carbonado-dev\app.db` for debug builds. On Linux, `~/.local/share` replaces `%APPDATA%`, or `~/snap/carbonado-budget/common` in the snap.
- Encrypted with the master key (SQLite3 Multiple Ciphers, ChaCha20-Poly1305), selected by the `hooks` user define in the root `pubspec.yaml`.
- `LoginService` opens `LocalStore` after the unlock and closes it at logout. Meanwhile, it holds an exclusive lock on `app.db.lock`. A second login from the GUI or the CLI is refused with `VaultStrings.databaseInUse`.
- Demo: `LoginService.openDemo` opens an in-memory `LocalStore` filled by `DemoData`. It uses no file and no key. `LoginService.isDemo` hides sync, AI, passwords, recovery codes and agent tokens in the GUI and the CLI.
- Development data: `DemoData` also fills a real database with `dart run tool/seed_dev_data.dart <folder>` from `carbonado_cli` (the folder must contain `keys/`), or `./tool/run-gui.ps1 --seed` (`./tool/run-gui.sh --seed` on Linux) for `carbonado-dev` (not with `--release`). It adds nothing if the folder already has accounts.
- Import suggestions: `dart run tool/check_import_suggestions.dart <folder>` from `carbonado_cli` tries several limits on the imported transactions of a data folder. It only prints percentages. The limits are in `ImportSuggester`.
- **Domain tables:** `accounts`, `import_profiles` (id = account id), `categories`, `category_periods` (id = `<category_id>:<YYYY-MM>`, so two devices that plan the same month write the same row), `transactions`, `budget_settings` (one row per shared setting, id = key; `budget_currency` is the currency of the budget, `currency` is an old key that is no longer used, `import_suggestions` turns on the import suggestions).
  - Amounts are integer cents. Dates are milliseconds at UTC midnight. Services take `YYYY-MM-DD` dates and `YYYY-MM` months.
  - `accounts.reconciled_through` is the date of the last reconciled statement.
  - `accounts.asset_split` is the last split of an investment between asset classes, such as `guaranteed-funds:613000,stocks:427000`. The amounts are weights: the current balance is shared in the same proportions. It is one column, so the merge never mixes the splits of two devices. A single class has the weight 1. Empty means unclassified.
  - `import_profiles` has an amount, a money out and a money in column. Each one can be empty, but not all three. The imported amount is `amount + money in - money out`.
  - `categories.archived` (`0`/`1`) hides a category from the choices and from the months and years where it has no planned or real amount.
  - `accounts.archived` (`0`/`1`) hides an account from the choices, and an investment from the months and years where it has no planned or real amount. The balance of an archived account stays 0.
  - `deleted` (`0`/`1`) is a soft delete marker.
  - `transactions.import_fingerprint` is the SHA-256 of the source CSV line. It is synced, so a file imported on two devices is detected.
- **`blocks`:** one row per block of each device: hash, device ID, index, parent hash, timestamp, author (`user`/`agent`), upload flag for own blocks, and `content`. Blocks are the history and the sync data. Only a discard deletes them.
- **Local tables:** `local_meta` (device ID, auto log off, key files sent, last backup) and `staged_transactions` (imported rows until they are posted, linked or discarded; discarded rows are deleted and are never in a block).
- **Schema version:** `PRAGMA user_version`, currently 6. `AppDatabase` runs the missing migrations in order and refuses a higher version without touching the file.
- **Writes:** each SQLite transaction that changes the domain tables adds a block in the same transaction. Its timestamp comes from `SyncClock`, always later than any timestamp seen by the device.
- **Author:** `LocalStore` takes a `ChangeSource` that signs each block. The GUI uses `user`. The CLI uses `agent` with an agent token, otherwise `user`.
- **Startup:** `LocalStore` opens `app.db`, loads the device ID, creates the repositories and creates the System Envelope if it is missing.
- **No foreign keys:** sync delivers rows in any order. The services check references on local writes and refuse to delete accounts or categories in use.

## Key slots (`keys/`)

A slot encrypts the master key with a secret: password, recovery code or agent token.

### Files

- One `keys/<slot id>.json` file per slot, locally next to `app.db` and at the WebDAV root. `<slot id>`: 32 random hexadecimal characters, the same on all devices.
- Content: the 32-byte master key, encrypted in XChaCha20-Poly1305 with a key derived from the secret. A wrong secret fails the tag check.
  - **Password:** Argon2id (64 MiB, 3 iterations). Also contains the name of the person.
  - **Recovery:** HKDF-SHA-256, 24-character code.
  - **Agent:** HKDF-SHA-256, one per token. Token format: `cbd_<slot id>.<secret>`.
- HMAC-SHA-256 signature (key derived from the master key). A file with a wrong signature, or whose name does not match its ID, is ignored. `keyId` tells master keys apart.
- Sync exchanges the files: the newest `updatedMs` wins, then the highest signature. A change is always later than the file it replaces, even if the clock is behind. A deletion writes a signed file without a slot.
- `local_meta` keeps the signatures of the files on the server after each exchange. A local file with another signature counts as a change to send.

### Operations

- **First launch:** creates the slots and shows the recovery code once. If `app.db` exists without a password, asks for the recovery code or a join.
- **Unlock:** the password opens the newest password slot, so an old file brought back by sync does not work. The master key stays in memory until logout.
- **Recovery:** replaces the password and recovery slots of the key.
- **New recovery code:** asks for the password and replaces the other recovery slots.
- **Password change:** replaces the password slot under the same ID. Nothing is encrypted again.
- **Join (`LoginService.join`):** opens a slot of the server with a password or a token, then encrypts or re-encrypts `app.db` with this key. If the device already has this key, the newest version of each key file is kept, but the password used to join replaces the local one.
- **Other devices:** a new password, a new token or a revocation reaches them only at their next sync. Until then, they accept the old password and the revoked token.
- A copy of a slot file with its secret always gives the master key.

## Backup file

- `BackupService.save` writes one `.backup` file: gzip of a JSON object with `format` (version), `keys` (content of the key files) and `database` (`app.db` in base64).
- `app.db` and the key slots are already encrypted. The backup adds no encryption.
- The WebDAV account is not in the file.
- The file is written with a temporary name, then renamed. A failed backup keeps the existing file.
- **Status (`BackupService.status`):** `local_meta` keeps the date and the path of the last backup, and the number of blocks, the hash of the last own block and the signatures of the key files at that time. A missing file, a new block or a changed key file means that the data is not backed up.
- **One file:** the next backups replace the same file. The GUI and `backup/save` ask for a path only without a backup or if the file is missing. **Settings** and `backup/save <file>` choose another file. Shown in the status bar (`BackupStatusChip`) and by `backup/status`.
- **Verify (`BackupService.verify`):** reads the file of the last backup, checks its key files with the master key of the session and opens a temporary copy of its database (`app.db.verify`). It does not ask for the password.
- **Restore (`LoginService.restore`):** only without `app.db` and without a password. Opens a key slot of the file with the password or the recovery code, checks the database in `app.db.restore`, then renames it to `app.db` and writes the key files. A refused file changes nothing. With the recovery code, the user stays logged out and chooses a new password with the usual recovery.
- The restored data keeps its device ID. The sync handles it as a restored backup or a fork (see [Sync steps](#sync-steps-syncservicerun)).

## WebDAV account

- Server address, user and app password, saved in `webdav_account.json` next to `app.db`, encrypted with `VaultKeys.accountKey`. Never in `app.db`, `keys/` or on the server. Read and saved only when the database is unlocked; the join saves it after it succeeds.
- Presets: Koofr, Synology and other (`WebDavPreset`). Koofr has a fixed address. The Synology address is built from the NAS address and the shared folder, with HTTPS and port 5006 by default.
- An untrusted server certificate is shown by its SHA-256 fingerprint. Once confirmed, the account keeps the fingerprint and also accepts this certificate.
- An address with a user name or a password in it is refused.
- The setup creates the root folder, then writes and deletes a small file.
- Agent sessions cannot change or remove the account, or see its user name.

## WebDAV structure

```text
<webdav root>/
 ├── heads/<device id>.<index>.<hash>
 ├── blocks/<device id>/<index / 1000>/<index>.blk
 ├── blocks/<device id>/<index / 1000>.pack
 └── keys/<slot id>.json
```

- Each device writes only its own files on the server: its blocks, in `blocks/<device id>/`, and its head, in `heads/`. The blocks of a device form its chain: each one points to the previous one by its parent hash.
- Exception: **Repair storage**. Each device keeps a copy of the blocks of all devices. The repair sends the ones missing on the server again, including the blocks of other devices, and updates their head.
- **Head:** empty file named with the device ID, the last index and the last hash. A single listing of `heads/` gives all devices. With two heads, the higher index wins and the older one is deleted at the next sync.
- **Block file:** content compressed with gzip, then encrypted with XChaCha20-Poly1305 (sync key derived from the master key). 1000 blocks per folder: block 1234 of `pc` is `blocks/pc/1/1234.blk`.
- **Pack file:** a full folder as JSON (format, device ID, folder, contents in index order), compressed and encrypted like a block. Folder 1 of `pc` is `blocks/pc/1.pack`.

## Blocks and merge

- One block per SQLite transaction that changes the domain tables. Content: format, device ID, index, parent hash, timestamp, author and changes (table, row ID, column, value).
- The content is written once in a fixed form (field order, number format, encoding), stored as is and never changed. Upload and repair encrypt the stored content.
- **Hash:** SHA-256 of the whole content, never of a part. **Parent hash:** hash of the previous block of the device; the first block has none.
- **Merge:** the time of a field is the timestamp of the newest block that changed it. The newest value wins; on a tie, the device ID decides. The merge order does not matter, and merging a known block again changes nothing. The merge and the history read the changes in `blocks.content` with the JSON functions of SQLite.

## Sync steps (`SyncService.run`)

1. **Keys:** exchange `keys/`. Refuse a server whose keys open other data.
2. **Heads:** list `heads/` to know the last block of each device.
3. **Download:** download the missing blocks of the other devices in order, 8 at a time or one pack at a time. Check the hashes of each group, then apply it. A cancelled download continues after the last applied group.
4. **Upload:** list the own folders on the server. Skip the blocks already there, after comparing the ones this device has no record of sending. Upload the missing ones, 8 at a time, then the new head. A head is never written before its blocks. Blocks are sent with `If-None-Match: *`, which some servers (like Koofr) ignore.
5. **Pack:** group each full folder of 1000 blocks into a single file, then delete the folder.

Special cases:

- **Restored backup:** the device restores an old copy of `app.db`, which stops at block 100 while the server already has 120 of this device. Blocks 101 to 120 are downloaded before any upload, with a warning.
- **Fork:** two copies of the same database (folder copied instead of joined) each write a block 101. The server refuses the second one. That copy moves its unsent blocks to a new device ID and restarts the sync. Both changes are kept.

Counters: **pending changes** (not sent yet), **received changes** (in the last sync) and **devices with changes** (to receive).

## Sync errors

- Missing or damaged block or pack: the rest of this device is skipped with a warning and tried again at the next sync. The groups applied before it stay.
- Newer format, unknown table or column, or unknown head name: this device is skipped, its blocks are not saved, and the update warning is shown.
- Network error or timeout: the sync stops. The blocks already applied stay.

## Repair and rebuild

- **Check of own blocks:** each sync lists the current own folder and sends the missing blocks again from `blocks`.
- **Repair storage:** uploads each block of `blocks` missing on the server, from any device (packed blocks count as present), encrypted again with the same hash. Writes a head when the server has none or a lower one. A repair from a complete device fills a new server.
- **Full check:** downloads and checks each block. Uploads again the damaged blocks this device has, and writes a damaged pack again when it has the whole folder.
- **Rebuild local database:** rebuilds the domain tables from the content of the blocks, shows the differences and replaces the tables after confirmation.
- **Discard changes (`HistoryService.discard`):** deletes the last blocks of this device that are not sent, from a chosen block, and rebuilds the domain tables from the other blocks. Without a chosen block, it starts at the first block since `LocalStore` was opened. Staged rows of an account that no longer exists are deleted. Agent sessions cannot discard changes.
- **Lost local database:** join again with a password or an agent token.
