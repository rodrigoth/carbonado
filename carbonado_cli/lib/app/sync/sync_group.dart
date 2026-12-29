import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/api/rebuild_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_results.dart';
import 'package:carbonado_domain/dto/storage_report.dart';
import 'package:carbonado_domain/dto/sync_progress.dart';
import 'package:carbonado_domain/dto/webdav_preset.dart';
import 'package:carbonado_domain/sync/sync_service.dart';

// ---------------------------------------------------------------------------
// /sync
// ---------------------------------------------------------------------------

const certificateOption = 'certificate';

CommandGroup buildSyncGroup({
  required SyncService sync,
  required RebuildService rebuild,
  required WebDavAccountService accounts,
  required LoginService login,
  required ShellConsole console,
}) {
  return CommandGroup(
    id: 'sync',
    description: CliStrings.syncGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'account',
        description: CliStrings.syncAccountDescription,
        params: const [
          CommandParam.text(name: 'address', description: CliStrings.paramAddress),
          CommandParam.text(name: 'user', description: CliStrings.paramUser),
          CommandParam.text(name: certificateOption, description: CliStrings.paramCertificate, isRequired: false),
        ],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused();
          final address = args.text('address');
          final certificate = await trustedCertificate(accounts, address, args.optionalText(certificateOption));
          if (!certificate.ok) return failureOf(certificate);
          final password = await console.readSecret(CliStrings.appPasswordPrompt) ?? '';
          final saved = await accounts.save(
            url: address,
            user: args.text('user'),
            password: password,
            certificateSha256: certificate.data,
          );
          return messageResult(saved, CliStrings.syncAccountSaved);
        },
      ),
      CommandDescriptor(
        id: 'remove-account',
        description: CliStrings.syncRemoveAccountDescription,
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused();
          return messageResult(await accounts.remove(), CliStrings.syncAccountRemoved);
        },
      ),
      CommandDescriptor(
        id: 'presets',
        description: CliStrings.syncPresetsDescription,
        handler: (args, context) async => OpResult.okData(
          TableOutput(
            columns: const [CliStrings.columnPreset, CliStrings.columnAddress],
            rows: [
              for (final preset in WebDavPreset.values)
                if (preset.address case final address?) CommandTableRow([preset.name, address]),
            ],
          ),
        ),
      ),
      CommandDescriptor(
        id: 'status',
        description: CliStrings.syncStatusDescription,
        handler: (args, context) async {
          final account = await accounts.load();
          final devices = account == null ? null : await sync.devicesWithChanges();
          if (devices != null && !devices.ok) return failureOf(devices);
          return OpResult.okData(
            FieldsOutput([
              CommandField(
                label: CliStrings.syncServerLabel,
                value: account?.url.toString() ?? CliStrings.syncNoAccount,
              ),
              if (account != null && !login.isAgent) CommandField(label: CliStrings.syncUserLabel, value: account.user),
              CommandField(label: CliStrings.syncDeviceLabel, value: sync.deviceId),
              CommandField(label: CliStrings.syncPendingLabel, value: '${sync.pendingChanges().data}'),
              if (devices != null)
                CommandField(label: CliStrings.syncDevicesWithChangesLabel, value: '${devices.data}'),
            ]),
          );
        },
      ),
      CommandDescriptor(
        id: 'run',
        description: CliStrings.syncRunDescription,
        handler: (args, context) async {
          final result = await sync.run(onProgress: _reporter(context));
          final report = result.data;
          final warning = result.warning;
          if (report == null) return failureOf(result);
          return OpResult.okData(
            FieldsOutput([
              CommandField(label: CliStrings.syncReceivedLabel, value: '${report.receivedChanges}'),
              CommandField(label: CliStrings.syncSentLabel, value: '${report.sentChanges}'),
              if (warning != null) CommandField(label: CliStrings.syncWarningLabel, value: warning),
            ]),
          );
        },
      ),
      CommandDescriptor(
        id: 'repair',
        description: CliStrings.syncRepairDescription,
        handler: (args, context) async => _storageResult(await sync.repairStorage(onProgress: _reporter(context))),
      ),
      CommandDescriptor(
        id: 'check',
        description: CliStrings.syncCheckDescription,
        handler: (args, context) async => _storageResult(await sync.fullCheck(onProgress: _reporter(context))),
      ),
      CommandDescriptor(
        id: 'rebuild-preview',
        description: CliStrings.syncRebuildPreviewDescription,
        handler: (args, context) async {
          final result = rebuild.preview();
          final differences = result.data;
          if (differences == null) return failureOf(result);
          return OpResult.okData(
            MessageOutput(
              differences.isEmpty ? CliStrings.syncRebuildNone : CliStrings.syncRebuildDifferences(differences.length),
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'rebuild',
        description: CliStrings.syncRebuildDescription,
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          return messageResult(rebuild.rebuild(), CliStrings.syncRebuilt);
        },
      ),
    ],
  );
}

OpResult<CommandOutput> _agentRefused() {
  return const OpResult.fail(code: OpErrorCode.notAllowed, message: CliStrings.syncAgentRefused);
}

SyncProgressListener _reporter(CommandContext context) =>
    (progress) => context.progress.report(
      CommandProgressStep(
        label: _stepLabel(progress.step),
        done: progress.total == 0 ? null : progress.done,
        total: progress.total == 0 ? null : progress.total,
      ),
    );

String _stepLabel(SyncStep step) => switch (step) {
  SyncStep.keys => CliStrings.syncStepKeys,
  SyncStep.heads => CliStrings.syncStepHeads,
  SyncStep.download => CliStrings.syncStepDownload,
  SyncStep.upload => CliStrings.syncStepUpload,
  SyncStep.repair => CliStrings.syncStepRepair,
  SyncStep.check => CliStrings.syncStepCheck,
};

OpResult<CommandOutput> _storageResult(OpResult<StorageReport> result) {
  final report = result.data;
  if (report == null) return failureOf(result);
  return OpResult.okData(
    FieldsOutput([
      CommandField(label: CliStrings.syncCheckedLabel, value: '${report.checkedBlocks}'),
      CommandField(label: CliStrings.syncUploadedLabel, value: '${report.uploadedBlocks}'),
      CommandField(label: CliStrings.syncHeadsLabel, value: '${report.writtenHeads}'),
      CommandField(label: CliStrings.syncNotRepairedLabel, value: '${report.notRepairedBlocks}'),
    ]),
  );
}

Future<OpResult<String?>> trustedCertificate(WebDavAccountService accounts, String address, String? given) async {
  final untrusted = await accounts.untrustedCertificate(address);
  if (untrusted == null || untrusted == given?.trim().toUpperCase()) return OpResult.okData(untrusted);
  return OpResult.fail(
    code: OpErrorCode.notAllowed,
    message: CliStrings.certificateUntrusted(untrusted, '--$certificateOption'),
  );
}
