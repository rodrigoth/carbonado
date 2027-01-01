import 'dart:async';
import 'dart:io';

import 'package:get_it/get_it.dart';
import 'package:carbonado_cli/app/ai/ai_group.dart';
import 'package:carbonado_cli/app/backup/backup_group.dart';
import 'package:carbonado_cli/app/budget/budget_groups.dart';
import 'package:carbonado_cli/app/cli_command_access.dart';
import 'package:carbonado_cli/app/cli_command_context.dart';
import 'package:carbonado_cli/app/command_registry.dart';
import 'package:carbonado_cli/app/command_runner.dart';
import 'package:carbonado_cli/app/core/core_groups.dart';
import 'package:carbonado_cli/app/history/history_group.dart';
import 'package:carbonado_cli/app/settings/settings_group.dart';
import 'package:carbonado_cli/app/sync/sync_group.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/logger/cli_log_service.dart';
import 'package:carbonado_cli/repl/shell_session.dart';
import 'package:carbonado_domain/api/agent_token_service.dart';
import 'package:carbonado_domain/api/ai_chat_service.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/backup_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/rebuild_service.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/core/change_source.dart';
import 'package:carbonado_domain/database/app_database.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/sync/sync_service.dart';
import 'package:carbonado_platform/logger/log_service.dart';
import 'package:carbonado_platform/logger/log_service_null.dart';

// ---------------------------------------------------------------------------
// Dependency injection
// ---------------------------------------------------------------------------

final getIt = GetIt.instance;

Future<void> setupCliDependencies({required String source, bool debug = false, String? dataDir}) async {
  final logService = getIt.registerSingleton<LogService>(debug ? const CliLogService() : const NullLogService());

  final vault = VaultService(
    logService,
    path: dataDir == null ? null : _dataFilePath(dataDir, VaultService.folderName),
  );
  final accounts = WebDavAccountService(
    vault,
    logService,
    path: dataDir == null ? null : _dataFilePath(dataDir, WebDavAccountService.fileName),
  );
  getIt
    ..registerSingleton<VaultService>(vault)
    ..registerSingleton<WebDavAccountService>(accounts)
    ..registerSingleton<AgentTokenService>(AgentTokenService(vault, logService))
    ..registerSingleton<LoginService>(
      LoginService(
        vault,
        accounts,
        logService,
        databasePath: dataDir == null ? null : _dataFilePath(dataDir, AppDatabase.fileName),
        source: ChangeSource.values.byName(source),
      ),
    )
    ..registerSingleton<ShellConsole>(StdShellConsole());
}

ShellSession openShellSession(LocalStore store) {
  final logService = getIt<LogService>();
  final login = getIt<LoginService>();
  final console = getIt<ShellConsole>();
  final settings = SettingsService(store, logService);
  final aiModels = AiModelService(store, logService);
  final aiSettings = AiSettingsService(store, aiModels, logService);

  final registry = CommandRegistry.build(
    core: buildCoreGroups(login: login, tokens: getIt<AgentTokenService>(), console: console),
    extra: [
      ...buildBudgetGroups(store: store, log: logService),
      buildSettingsGroup(settings: settings),
      buildHistoryGroup(history: HistoryService(store, logService), login: login),
      if (!login.isDemo) ...[
        buildAiGroup(
          models: aiModels,
          settings: aiSettings,
          chat: AiChatService(store, aiSettings, logService),
          login: login,
          console: console,
        ),
        buildSyncGroup(
          sync: SyncService(store, getIt<VaultService>(), getIt<WebDavAccountService>(), logService),
          rebuild: RebuildService(store, logService),
          accounts: getIt<WebDavAccountService>(),
          login: login,
          console: console,
        ),
        buildBackupGroup(backups: BackupService(store, getIt<VaultService>(), logService), login: login),
      ],
    ],
  );

  const access = CliCommandAccess();
  final runner = CommandRunner(
    registry: registry,
    access: access,
    context: buildCliCommandContext(log: logService, console: console),
    log: logService,
  );

  return ShellSession(
    registry: registry,
    access: access,
    runner: runner,
    settings: settings,
    console: console,
    login: login,
  );
}

String _dataFilePath(String dataDir, String fileName) {
  Directory(dataDir).createSync(recursive: true);
  return '$dataDir${Platform.pathSeparator}$fileName';
}
