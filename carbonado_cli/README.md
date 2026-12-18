# carbonado_cli

Pure-Dart command-line interface for Carbonado. Runs as an interactive REPL shell or in script mode using the shared command tree in `carbonado_domain`.

---

## Entry point

- `bin/carbonado_cli.dart`

## Modes

| Mode | Start | Behaviour |
| --- | --- | --- |
| Shell | `carbonado-cli` | Displays the banner and asks for the password, then starts the interactive command shell. |
| Script | `carbonado-cli --script <file>` or piped via `stdin` | Runs one command per line. Blank lines and `#` comments are skipped. Stops at the first failure. |
| Info | `carbonado-cli --version` / `carbonado-cli --help` | Prints version or usage and exits. |

### Options

| Option | Meaning |
| --- | --- |
| `--script <file>` | Run the command lines in a file. |
| `--token-file <file>` | Log in with an agent token from a file. `CARBONADO_TOKEN` also works. Changes are recorded as `agent`. |
| `--data-dir <folder>` | Folder for the app database. |
| `--join <address>` | On the first login, join the WebDAV folder at this address. Asks for the app password, then the password of your data, or uses the agent token. |
| `--join-user <user>` | User name on the WebDAV server. Needed with `--join`. |
| `--join-certificate <fingerprint>` | SHA-256 fingerprint of a server certificate this system does not trust, with `--join`. |
| `--debug` | Write log messages to `stderr`. |
| `--version`, `-h`/`--help` | Print version or usage and exit. |

### Sync

| Command | Meaning |
| --- | --- |
| `/sync/account <address> <user> [--certificate <fingerprint>]` | Check and save the WebDAV account. Asks for the app password. A server certificate this system does not trust needs its fingerprint. The error shows it. |
| `/sync/remove-account` | Remove the saved WebDAV account. |
| `/sync/presets` | List the address patterns of known providers. |
| `/sync/status` | Show the server, this device, the changes to send, and the devices with changes. |
| `/sync/run` | Send and receive the changes now. |
| `/sync/repair` | Upload the blocks this device has that are missing on the server, from any device. Use it after moving to a new server. |
| `/sync/check` | Download every block on the server, check it, and upload damaged ones again when this device has them. |
| `/sync/rebuild-preview` | Count the values of the local database that differ from the stored changes. |
| `/sync/rebuild` | Rebuild the local database from the stored changes. Asks for confirmation. |

### Exit codes

| Code | Meaning |
| --- | --- |
| `0` | OK |
| `1` | Command failed |
| `2` | Usage error (unknown command, invalid arguments, or missing `--yes` in script mode) |
| `3` | Login failed |
| `4` | Precondition failed, or command not allowed in this session, for example token commands in an agent session |

---

## Package structure

| Folder | Contents |
| --- | --- |
| `bin/` | CLI entry point (`carbonado_cli.dart`). |
| `lib/bootstrap/` | CLI options (`cli_options.dart`) and dependency setup (`setup_cli_dependencies.dart`). |
| `lib/app/` | Command registry, runner, exit codes, and the command groups: `core/` (session, tokens), `budget/`, `history/`, `settings/`, `sync/`. |
| `lib/console/` | Command line tokenizer, parser, text renderer, and console abstraction. |
| `lib/repl/` | Shell session, built-ins, navigator, prompt, login, REPL loop, and script runner. |
| `lib/logger/` | CLI log service writing to `stderr`. |
| `lib/strings/` | User-facing CLI strings (`strings.dart`). |

---

## Tests

```text
dart test test/app test/console test/bootstrap
```
