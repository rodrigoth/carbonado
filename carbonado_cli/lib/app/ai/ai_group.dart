import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/console/shell_console.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/ai_chat_service.dart';
import 'package:carbonado_domain/api/ai_model_service.dart';
import 'package:carbonado_domain/api/ai_settings_service.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/auth/login_service.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_results.dart';
import 'package:carbonado_domain/dto/ai/ai_limit.dart';
import 'package:carbonado_domain/dto/ai/ai_model_list.dart';
import 'package:carbonado_domain/dto/ai/ai_provider.dart';
import 'package:carbonado_domain/util/day_date.dart';

// ---------------------------------------------------------------------------
// /ai
// ---------------------------------------------------------------------------

CommandGroup buildAiGroup({
  required AiModelService models,
  required AiSettingsService settings,
  required AiChatService chat,
  required LoginService login,
  required ShellConsole console,
}) {
  return CommandGroup(
    id: 'ai',
    description: CliStrings.aiGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'ask',
        description: CliStrings.aiAskDescription,
        params: const [CommandParam.text(name: 'question', description: CliStrings.paramQuestion)],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiAskAgentRefused);
          context.progress.report(const CommandProgressStep(label: CliStrings.aiAsking));
          final result = await chat.ask(args.text('question'));
          final answer = result.data;
          if (answer == null) return failureOf(result);
          final usage = answer.usage;
          return OpResult.okData(
            FieldsOutput([
              CommandField(label: CliStrings.aiAnswerLabel, value: answer.text),
              CommandField(
                label: CliStrings.aiTokensLabel,
                value: CliStrings.aiTokens(usage.inputTokens, usage.cachedInputTokens, usage.outputTokens),
              ),
            ]),
          );
        },
      ),
      CommandDescriptor(
        id: 'new',
        description: CliStrings.aiNewDescription,
        handler: (args, context) async {
          chat.clear();
          return OpResult.okData(const MessageOutput(CliStrings.aiNewStarted));
        },
      ),
      CommandDescriptor(
        id: 'providers',
        description: CliStrings.aiProvidersDescription,
        handler: (args, context) async => OpResult.okData(_providersTable(settings.provider)),
      ),
      CommandDescriptor(
        id: 'provider',
        description: CliStrings.aiProviderDescription,
        params: [
          CommandParam.choice(name: 'provider', description: CliStrings.paramAiProvider, choices: AiProvider.names),
        ],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiSettingsAgentRefused);
          final result = settings.setProvider(args.text('provider'));
          return messageResult(result, _providerSet(settings.provider));
        },
      ),
      CommandDescriptor(
        id: 'models',
        description: CliStrings.aiModelsDescription,
        handler: (args, context) async => _modelsResult(await models.load(settings.provider, settings.apiKey), settings.provider),
      ),
      CommandDescriptor(
        id: 'refresh',
        description: CliStrings.aiRefreshDescription,
        handler: (args, context) async => _modelsResult(await models.refresh(settings.provider, settings.apiKey), settings.provider),
      ),
      CommandDescriptor(
        id: 'key',
        description: CliStrings.aiKeyDescription,
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiKeyAgentRefused);
          final provider = settings.provider.label;
          final apiKey = await console.readSecret(CliStrings.aiKeyPrompt(provider)) ?? '';
          return messageResult(settings.setApiKey(apiKey), CliStrings.aiKeySaved(provider));
        },
      ),
      CommandDescriptor(
        id: 'remove-key',
        description: CliStrings.aiRemoveKeyDescription,
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiKeyAgentRefused);
          return messageResult(settings.removeApiKey(), CliStrings.aiKeyRemoved(settings.provider.label));
        },
      ),
      CommandDescriptor(
        id: 'use',
        description: CliStrings.aiUseDescription,
        params: const [CommandParam.text(name: 'model', description: CliStrings.paramModel)],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiSettingsAgentRefused);
          final model = args.text('model');
          return messageResult(await settings.setModel(model), CliStrings.aiModelSet(model));
        },
      ),
      CommandDescriptor(
        id: 'limit',
        description: CliStrings.aiLimitDescription,
        params: [
          CommandParam.choice(name: 'limit', description: CliStrings.paramAiLimit, choices: AiLimit.names),
          const CommandParam.text(name: 'number', description: CliStrings.paramAiLimitNumber),
        ],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiSettingsAgentRefused);
          final limit = args.text('limit');
          final number = args.text('number');
          return messageResult(settings.setLimit(limit, number), CliStrings.aiLimitSet(limit, number));
        },
      ),
      CommandDescriptor(
        id: 'status',
        description: CliStrings.aiStatusDescription,
        handler: (args, context) async => OpResult.okData(
          FieldsOutput([
            CommandField(label: CliStrings.columnProvider, value: settings.provider.label),
            CommandField(label: CliStrings.columnRetention, value: _retentionLabel(settings.provider)),
            CommandField(
              label: CliStrings.aiKeyLabel,
              value: settings.apiKey == null ? CliStrings.aiNotSet : CliStrings.aiKeySet,
            ),
            CommandField(label: CliStrings.columnModel, value: settings.modelId ?? CliStrings.aiNotSet),
            for (final limit in AiLimit.values)
              CommandField(label: _limitLabel(limit), value: '${settings.limit(limit)}'),
          ]),
        ),
      ),
    ],
  );
}

String _limitLabel(AiLimit limit) => switch (limit) {
  AiLimit.transactions => CliStrings.aiTransactionLimitLabel,
  AiLimit.lookups => CliStrings.aiLookupLimitLabel,
  AiLimit.rounds => CliStrings.aiRoundLimitLabel,
  AiLimit.seconds => CliStrings.aiSecondLimitLabel,
};

String _retentionLabel(AiProvider provider) => switch (provider.retention) {
  AiRetention.zeroByDefault => CliStrings.aiZeroRetentionByDefault,
  AiRetention.zeroOnRequest => CliStrings.aiZeroRetentionOnRequest,
};

String _providerSet(AiProvider provider) => [
  CliStrings.aiProviderSet(provider.label),
  if (provider.retention == AiRetention.zeroOnRequest) CliStrings.aiRetentionWarning(provider.label),
].join('\n');

TableOutput _providersTable(AiProvider chosen) => TableOutput(
  columns: const [
    CliStrings.columnProvider,
    CliStrings.columnRetention,
    CliStrings.columnStatus,
    CliStrings.columnPolicyChecked,
    CliStrings.columnPolicy,
  ],
  rows: [
    for (final provider in AiProvider.values)
      CommandTableRow([
        provider.name,
        _retentionLabel(provider),
        provider == chosen ? CliStrings.aiProviderChosen : '',
        provider.policyCheckedOn,
        provider.policyUrl,
      ]),
  ],
  note: [
    for (final provider in AiProvider.values)
      if (provider.retention == AiRetention.zeroOnRequest) CliStrings.aiRetentionWarning(provider.label),
  ].join('\n'),
);

OpResult<CommandOutput> _agentRefused(String message) =>
    OpResult.fail(code: OpErrorCode.notAllowed, message: message);

OpResult<CommandOutput> _modelsResult(OpResult<AiModelList> result, AiProvider provider) {
  final list = result.data;
  if (list == null) return failureOf(result);
  final date = DayDate.format(HistoryService.dayOf(list.downloadedMs));
  return OpResult.okData(
    TableOutput(
      columns: const [CliStrings.columnModel],
      rows: [
        for (final model in list.models) CommandTableRow([model]),
      ],
      note: CliStrings.aiModelsNote(date, provider.pricesUrl),
    ),
  );
}
