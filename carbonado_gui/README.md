# carbonado_gui

Flutter desktop GUI for Carbonado. Provides the login screen, the navigation shell, and the budget pages.

---

## Entry point

- `lib/main.dart`: Initializes dependencies and launches the desktop window.

---

## Package structure

| Folder / File | Contents |
| --- | --- |
| `lib/main.dart` | Application entry point. |
| `lib/app_root.dart` | `AppRoot` — root widget; listens to `LoginService` and switches between `LoginPage` and `AppShell`. |
| `lib/bootstrap/` | `app_bootstrap.dart` and `bootstrap_dependencies.dart` — registers `get_it` singletons and window configuration. |
| `lib/navigation/` | `AppPage` descriptor, `ShellPageFactory`, and `TransactionsNavigator`. |
| `lib/shell/` | Shell UI: `AppShell`, `AppShellBar`, `AppShellBody`, `AppSidebar`, `AppMenuItem`, and the sync status chip. `appbar_support/` holds the user menu, the password change and the agent tokens dialogs. |
| `lib/view/<module>/` | One page per module: `dashboard`, `budget`, `transactions`, `import`, `accounts`, `categories`, `sync`, `history`, `settings`. |
| `lib/view/login/` | Login, first run, join, and recovery screens. |
| `lib/dto/` | Typed values used by the pages. |
| `lib/theme/` | Application theme. |

---

## Dependencies

| Package | Purpose |
| --- | --- |
| `carbonado_domain` | Authentication, permissions, and domain logic. |
| `carbonado_platform` | Logging, paths, version, and notifier services. |
| `carbonado_ui` | Shared widgets, dialogs, translations, and `PageNavController`. |
| `window_manager` | Desktop window sizing and state control. |
| `file_selector` | File and directory selection dialogs. |
| `fl_chart` | Dashboard charts. |
| `provider` | Page controllers. |
| `flutter_localizations` + `intl` | Localization. |
| `get_it` | Service locator. |
