import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_results.dart';

// ---------------------------------------------------------------------------
// /settings
// ---------------------------------------------------------------------------

CommandGroup buildSettingsGroup({required SettingsService settings}) {
  return CommandGroup(
    id: 'settings',
    description: CliStrings.settingsGroupDescription,
    commands: [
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
