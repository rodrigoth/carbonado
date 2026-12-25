# carbonado_platform

Platform abstraction interfaces and OS implementations for Carbonado. Pure Dart — no Flutter dependency.

---

## Package structure

| Path | Contents |
| --- | --- |
| `lib/config/app_version.dart` | `AppVersion` — version shown by the GUI and the CLI. |
| `lib/config/application_paths.dart` | `ApplicationPaths` — resolves the data folder under `%APPDATA%` on Windows, `$CARBONADO_DATA_HOME`, `$XDG_DATA_HOME` or `~/.local/share` on Linux. |
| `lib/logger/log_service.dart` | `LogService` — abstract logging interface (`info`, `warn`, `error`, `debug`, `trace`). |
| `lib/logger/log_service_composite.dart` | `LogServiceComposite` — forwards log calls to multiple `LogService` instances. |
| `lib/logger/log_service_null.dart` | `LogServiceNull` — no-op logger implementation. |
| `lib/logger/log_service_pretty.dart` | `LogServicePretty` — formatted console and file logger. |
| `lib/notifier/platform_notifier.dart` | `PlatformNotifier` — lightweight observable (`addListener`, `removeListener`, `notifyListeners`, `dispose`). |
| `lib/system_user/system_user_name.dart` | `SystemUserName` — full name of the logged-in Windows or Linux user, or the login name when it has none. |

---

## Key services

### `ApplicationPaths`

Resolves per-user application storage paths (`ApplicationPaths.baseDir` and `ApplicationPaths.filePath(fileName)`).

### `PlatformNotifier`

Minimal observable without a Flutter dependency. Implements `addListener`, `removeListener`, `notifyListeners`, and `dispose`.

### `LogService`

Abstract logging contract used across domain, CLI, and GUI layers.
