import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_results.dart';
import 'package:carbonado_domain/dto/app_currency.dart';

// ---------------------------------------------------------------------------
// /settings
// ---------------------------------------------------------------------------

CommandGroup buildSettingsGroup({required SettingsService settings}) {
  return CommandGroup(
    id: 'settings',
    description: CliStrings.settingsGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'currency',
        description: CliStrings.settingsCurrencyDescription,
        params: [
          CommandParam.choice(name: 'currency', description: CliStrings.paramCurrency, choices: AppCurrency.codes),
        ],
        handler: (args, context) async {
          final result = settings.setCurrency(args.text('currency'));
          return messageResult(result, CliStrings.currencySet(settings.currency.code));
        },
      ),
      CommandDescriptor(
        id: 'import-suggestions',
        description: CliStrings.settingsImportSuggestionsDescription,
        params: const [CommandParam.boolean(name: 'enabled', description: CliStrings.paramImportSuggestions)],
        handler: (args, context) async {
          final result = settings.setImportSuggestions(args.boolean('enabled'));
          return messageResult(result, CliStrings.importSuggestionsSet(enabled: settings.importSuggestions));
        },
      ),
      CommandDescriptor(
        id: 'auto-logoff',
        description: CliStrings.settingsAutoLogoffDescription,
        params: const [CommandParam.text(name: 'minutes', description: CliStrings.paramMinutes)],
        handler: (args, context) async {
          final result = settings.setAutoLogoff(args.text('minutes'));
          return messageResult(result, CliStrings.autoLogoffSet(settings.autoLogoffMinutes));
        },
      ),
    ],
  );
}
