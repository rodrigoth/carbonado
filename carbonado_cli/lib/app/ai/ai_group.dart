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
import 'package:carbonado_domain/dto/ai/ai_preset.dart';
import 'package:carbonado_domain/strings/strings.dart';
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
  final providerParam = CommandParam.choice(
    name: 'provider',
    description: CliStrings.paramAiProvider,
    valuesProvider: () => [for (final provider in settings.providers) provider.name],
  );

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
        handler: (args, context) async => OpResult.okData(_providersTable(settings)),
      ),
      CommandDescriptor(
        id: 'provider',
        description: CliStrings.aiProviderDescription,
        params: [providerParam],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiSettingsAgentRefused);
          return _providerSet(settings.setProvider(args.text('provider')), settings);
        },
      ),
      CommandDescriptor(
        id: 'presets',
        description: CliStrings.aiPresetsDescription,
        handler: (args, context) async => OpResult.okData(
          TableOutput(
            columns: const [CliStrings.columnProvider, CliStrings.columnUrl],
            rows: [
              for (final preset in AiPreset.values) CommandTableRow([preset.label, preset.url]),
            ],
          ),
        ),
      ),
      CommandDescriptor(
        id: 'add-provider',
        description: CliStrings.aiAddProviderDescription,
        params: const [
          CommandParam.text(name: 'name', description: CliStrings.paramAiProviderName),
          CommandParam.text(name: 'url', description: CliStrings.paramAiProviderUrl),
        ],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiSettingsAgentRefused);
          return _providerSet(settings.addProvider(name: args.text('name'), url: args.text('url')), settings);
        },
      ),
      CommandDescriptor(
        id: 'edit-provider',
        description: CliStrings.aiEditProviderDescription,
        params: [
          providerParam,
          const CommandParam.text(name: 'name', description: CliStrings.paramAiProviderName, isRequired: false),
          const CommandParam.text(name: 'url', description: CliStrings.paramAiProviderUrl, isRequired: false),
        ],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiSettingsAgentRefused);
          final provider = args.text('provider');
          final name = args.optionalText('name') ?? provider;
          final result = settings.updateProvider(provider, name: name, url: args.optionalText('url'));
          if (!result.ok) return failureOf(result);
          final updated = settings.providers.firstWhere((provider) => provider.name == name.trim());
          return OpResult.okData(
            MessageOutput([CliStrings.aiProviderUpdated(updated.name), AiStrings.privacy(updated)].join('\n')),
          );
        },
      ),
      CommandDescriptor(
        id: 'remove-provider',
        description: CliStrings.aiRemoveProviderDescription,
        params: [providerParam],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiSettingsAgentRefused);
          final provider = args.text('provider');
          final before = settings.provider;
          final result = settings.removeProvider(provider);
          final after = settings.provider;
          return messageResult(
            result,
            [
              CliStrings.aiProviderRemoved(provider),
              if (after != null && after != before) ...[
                CliStrings.aiProviderSet(after.name),
                AiStrings.privacy(after),
              ],
            ].join('\n'),
          );
        },
      ),
      CommandDescriptor(
        id: 'models',
        description: CliStrings.aiModelsDescription,
        handler: (args, context) async {
          final provider = settings.provider;
          if (provider == null) return _noProvider();
          return _modelsResult(await models.load(provider, settings.apiKey));
        },
      ),
      CommandDescriptor(
        id: 'refresh',
        description: CliStrings.aiRefreshDescription,
        handler: (args, context) async {
          final provider = settings.provider;
          if (provider == null) return _noProvider();
          return _modelsResult(await models.refresh(provider, settings.apiKey));
        },
      ),
      CommandDescriptor(
        id: 'key',
        description: CliStrings.aiKeyDescription,
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiKeyAgentRefused);
          final provider = settings.provider?.name;
          if (provider == null) return _noProvider();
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
          final provider = settings.provider?.name;
          if (provider == null) return _noProvider();
          return messageResult(settings.removeApiKey(), CliStrings.aiKeyRemoved(provider));
        },
      ),
      CommandDescriptor(
        id: 'use',
        description: CliStrings.aiUseDescription,
        params: const [CommandParam.text(name: 'model', description: CliStrings.paramModel)],
        handler: (args, context) async {
          if (login.isAgent) return _agentRefused(CliStrings.aiSettingsAgentRefused);
          final model = args.text('model');
          final result = settings.setModel(model);
          return messageResult(result, [CliStrings.aiModelSet(model), ?result.warning].join(' '));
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
            CommandField(label: CliStrings.columnProvider, value: settings.provider?.name ?? CliStrings.aiNotSet),
            CommandField(label: CliStrings.columnUrl, value: settings.provider?.url ?? CliStrings.aiNotSet),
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

OpResult<CommandOutput> _providerSet(OpResult<void> result, AiSettingsService settings) {
  final provider = settings.provider;
  if (!result.ok || provider == null) return failureOf(result);
  return OpResult.okData(
    MessageOutput([CliStrings.aiProviderSet(provider.name), AiStrings.privacy(provider)].join('\n')),
  );
}

TableOutput _providersTable(AiSettingsService settings) {
  final chosen = settings.provider;
  return TableOutput(
    columns: const [CliStrings.columnProvider, CliStrings.columnUrl, CliStrings.columnStatus],
    rows: [
      for (final provider in settings.providers)
        CommandTableRow([provider.name, provider.url, provider == chosen ? CliStrings.aiProviderChosen : '']),
    ],
    note: chosen == null ? CliStrings.aiNoProviders : AiStrings.privacy(chosen),
  );
}

OpResult<CommandOutput> _noProvider() =>
    OpResult.fail(code: OpErrorCode.notFound, message: AiStrings.providerMissing);

OpResult<CommandOutput> _agentRefused(String message) =>
    OpResult.fail(code: OpErrorCode.notAllowed, message: message);

OpResult<CommandOutput> _modelsResult(OpResult<AiModelList> result) {
  final list = result.data;
  if (list == null) return failureOf(result);
  final date = DayDate.format(HistoryService.dayOf(list.downloadedMs));
  return OpResult.okData(
    TableOutput(
      columns: const [CliStrings.columnModel],
      rows: [
        for (final model in list.models) CommandTableRow([model]),
      ],
      note: CliStrings.aiModelsNote(date),
    ),
  );
}
