# carbonado_domain

Core domain layer for Carbonado. Contains pure-Dart services, models, the local database, and the sync engine shared by `carbonado_gui` and `carbonado_cli`. Has no Flutter dependency.

---

## Package structure

| Folder | Contents |
| --- | --- |
| `lib/api/` | Services used by the GUI and CLI, and the result types (`OpResult`, `OpErrorCode`). |
| `lib/auth/` | Login with the password or an agent token (`LoginService`). |
| `lib/vault/` | Key slots that lock the master key, recovery codes, the key files on the server, and the cipher of the sync files. |
| `lib/command/` | Typed command tree descriptors, argument binding, gates, and output models. |
| `lib/core/` | Domain configuration, change source, and build constants. |
| `lib/database/` | Encrypted SQLite schema, migrations, and connection (`AppDatabase`). |
| `lib/dto/` | Typed values returned by services. |
| `lib/entities/` | Synced domain entities. |
| `lib/repository/` | SQLite repositories, the block writer, the block and history queries, and the `LocalStore` entry point. |
| `lib/sync/` | Block format (`Block`), device clock (`SyncClock`), WebDAV client (`WebDavClient`), and manual sync (`SyncService`). |
| `lib/strings/` | User-facing domain strings in English, French and Brazilian Portuguese. |
| `lib/util/` | Date and money parsing, CSV reading, and id generation. |

---

## Dependencies

| Package | Purpose |
| --- | --- |
| `carbonado_platform` | Platform service interfaces (paths, logging, notifier). |
| `sqlite3` | Local database, encrypted with SQLite3 Multiple Ciphers. |
| `cryptography` | Argon2id, HKDF, and XChaCha20-Poly1305. |
| `crypto` | SHA-256 and HMAC-SHA-256. |
| `intl` | Number and date formats. |
