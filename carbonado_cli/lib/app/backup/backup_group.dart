import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_results.dart';
import 'package:carbonado_domain/util/day_date.dart';

// ---------------------------------------------------------------------------
// /backup
// ---------------------------------------------------------------------------

CommandGroup buildBackupGroup({required BackupService backups, required LoginService login}) {
  return CommandGroup(
    id: 'backup',
    description: CliStrings.backupGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'save',
        description: CliStrings.backupSaveDescription,
        params: const [CommandParam.outputFile(name: 'file', description: CliStrings.paramBackupFile, isRequired: false)],
        handler: (args, context) async {
          if (login.isAgent) {
            return const OpResult.fail(code: OpErrorCode.notAllowed, message: CliStrings.backupAgentRefused);
          }
          final status = await backups.status();
          final path = args.optionalText('file') ?? (status.fileExists ? status.path : null);
          if (path == null) {
            return const OpResult.fail(code: OpErrorCode.notFound, message: CliStrings.backupFileNeeded);
          }
          return messageResult(backups.save(path), CliStrings.backupSaved(path));
        },
      ),
      CommandDescriptor(
        id: 'verify',
        description: CliStrings.backupVerifyDescription,
        handler: (args, context) async => messageResult(backups.verify(), CliStrings.backupVerified),
      ),
      CommandDescriptor(
        id: 'status',
        description: CliStrings.backupStatusDescription,
        handler: (args, context) async {
          final status = await backups.status();
          final savedMs = status.savedMs;
          return OpResult.okData(
            FieldsOutput([
              CommandField(
                label: CliStrings.backupLastLabel,
                value: savedMs == null ? CliStrings.backupNever : DayDate.format(HistoryService.dayOf(savedMs)),
              ),
              if (savedMs != null)
                CommandField(
                  label: CliStrings.backupFileLabel,
                  value: status.fileExists ? status.path : CliStrings.backupFileMissing(status.path),
                ),
              CommandField(
                label: CliStrings.backupStateLabel,
                value: status.isBackedUp ? CliStrings.backupStateSaved : CliStrings.backupStateUnsaved,
              ),
            ]),
          );
        },
      ),
    ],
  );
}
