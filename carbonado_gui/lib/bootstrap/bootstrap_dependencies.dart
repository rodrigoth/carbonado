import 'dart:async';

import 'package:get_it/get_it.dart';
import 'package:carbonado_domain/api/account_service.dart';
import 'package:carbonado_domain/api/agent_token_service.dart';
import 'package:carbonado_domain/api/ai_chat_service.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/allocation_service.dart';
import 'package:carbonado_domain/api/budget_service.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/deposit_limit_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/api/investment_service.dart';
import 'package:carbonado_domain/api/investment_status_service.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/api/rebuild_service.dart';
import 'package:carbonado_domain/api/reconciliation_service.dart';
import 'package:carbonado_domain/api/settings_service.dart';
import 'package:carbonado_domain/api/transaction_service.dart';
import 'package:carbonado_domain/api/vault_service.dart';
import 'package:carbonado_domain/api/webdav_account_service.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/core/domain_config.dart';
import 'package:carbonado_domain/repository/local_store.dart';
import 'package:carbonado_domain/sync/sync_service.dart';
import 'package:carbonado_gui/shell/sync_status_controller.dart';
import 'package:carbonado_platform/logger/log_service.dart';

// ---------------------------------------------------------------------------
// Dependency injection
// ---------------------------------------------------------------------------

final getIt = GetIt.instance;

const String _sessionScope = 'session';

Future<void> setupDependencies(DomainConfig config, LogService logService) async {
  final vault = VaultService(logService);
  final accounts = WebDavAccountService(vault, logService);
  getIt
    ..registerSingleton<DomainConfig>(config)
    ..registerSingleton<VaultService>(vault)
    ..registerSingleton<WebDavAccountService>(accounts)
    ..registerSingleton<AgentTokenService>(AgentTokenService(vault, logService))
    ..registerSingleton<LoginService>(LoginService(vault, accounts, logService));
}

SettingsService openSessionDependencies(LocalStore store) {
  final logService = getIt<LogService>();
  getIt.pushNewScope(scopeName: _sessionScope);
  final settings = getIt.registerSingleton<SettingsService>(SettingsService(store, logService));
  final aiModels = AiModelService(store, logService);
  final aiSettings = AiSettingsService(store, aiModels, logService);
  final investments = InvestmentService(store, logService);
  getIt
    ..registerSingleton<AiModelService>(aiModels, dispose: (models) => models.close())
    ..registerSingleton<AiSettingsService>(aiSettings)
    ..registerSingleton<AiChatService>(
      AiChatService(store, aiSettings, logService),
      dispose: (chat) => chat.cancel(),
    )
    ..registerSingleton<AccountService>(AccountService(store, logService))
    ..registerSingleton<CategoryService>(CategoryService(store, logService))
    ..registerSingleton<TransactionService>(TransactionService(store, logService))
    ..registerSingleton<ReconciliationService>(ReconciliationService(store, logService))
    ..registerSingleton<InvestmentService>(investments)
    ..registerSingleton<AllocationService>(AllocationService(store, logService, investments))
    ..registerSingleton<InvestmentStatusService>(InvestmentStatusService(store, investments))
    ..registerSingleton<DepositLimitService>(DepositLimitService(store, investments))
    ..registerSingleton<PlanService>(PlanService(store, logService))
    ..registerSingleton<BudgetService>(BudgetService(store, logService))
    ..registerSingleton<HistoryService>(HistoryService(store, logService))
    ..registerSingleton<ImportService>(ImportService(store, logService))
    ..registerSingleton<RebuildService>(RebuildService(store, logService))
    ..registerSingleton<SyncStatusController>(
      SyncStatusController(
        SyncService(store, getIt<VaultService>(), getIt<WebDavAccountService>(), logService),
        getIt<WebDavAccountService>(),
      ),
    );
  return settings;
}

Future<void> closeSessionDependencies() => getIt.dropScope(_sessionScope);
