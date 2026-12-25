# carbonado_ui

Shared Flutter UI components for Carbonado.

This package hosts the Flutter code that another app, such as an Android version, can reuse. `carbonado_gui` uses it.

| Folder | Contents |
| --- | --- |
| `lib/view/common/` | Widgets, dialogs, form fields, labels, and `ViewSettings` shared by the pages. |
| `lib/widgets/` | Panel bar, dropdown, buttons, toggle button, snack messages. |
| `lib/l10n/` | Translations in English, French and Brazilian Portuguese (`AppLocalizations`). After editing an `.arb` file, run `flutter gen-l10n` in this folder. |
| `lib/theme/` | Status colors. |
| `lib/controller/`, `lib/navigation/` | `PageNavController` and `PageNavigator`. |
