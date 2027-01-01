import 'dart:typed_data';

import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/history_service.dart';
import 'package:carbonado_domain/api/import_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_args.dart';
import 'package:carbonado_domain/command/command_context.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/dto/import_preview.dart';
import 'package:carbonado_domain/dto/import_profile.dart';
import 'package:carbonado_domain/dto/staged_transaction.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';

// ---------------------------------------------------------------------------
// /import
// ---------------------------------------------------------------------------

const _idParam = CommandParam.text(name: 'id', description: CliStrings.paramStagedId);
const _transactionParam = CommandParam.text(
  name: 'transaction',
  description: CliStrings.paramTransactionId,
  isRequired: false,
);
const _fileParam = CommandParam.inputFile(name: 'file', description: CliStrings.paramCsvFile);
const _notesParam = CommandParam.text(name: 'notes', description: CliStrings.paramNotes, isRequired: false);
const _monthParam = CommandParam.text(name: 'month', description: CliStrings.paramBudgetMonth, isRequired: false);

CommandGroup buildImportGroup({required ImportService imports, required BudgetLookup lookup}) {
  CommandParam accountParam({bool isRequired = true}) => CommandParam.choice(
    name: 'account',
    description: CliStrings.paramAccount,
    valuesProvider: lookup.unarchivedAccountNames,
    isRequired: isRequired,
  );

  return CommandGroup(
    id: 'import',
    description: CliStrings.importGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'profile',
        description: CliStrings.importProfileDescription,
        params: [
          accountParam(),
          const CommandParam.text(name: 'delimiter', description: CliStrings.paramDelimiter),
          const CommandParam.integer(name: 'date-column', description: CliStrings.paramDateColumn),
          const CommandParam.text(name: 'date-format', description: CliStrings.paramDateFormat),
          const CommandParam.integer(name: 'amount', description: CliStrings.paramAmountColumn, isRequired: false),
          const CommandParam.integerList(name: 'payee', description: CliStrings.paramPayeeColumns, isRequired: false),
          const CommandParam.integerList(name: 'notes', description: CliStrings.paramNotesColumns, isRequired: false),
          const CommandParam.choice(
            name: 'decimal',
            description: CliStrings.paramDecimalSeparator,
            choices: ImportProfile.decimalSeparators,
            isRequired: false,
          ),
          CommandParam.choice(
            name: 'encoding',
            description: CliStrings.paramEncoding,
            choices: [for (final encoding in ImportEncoding.values) encoding.name],
            isRequired: false,
          ),
          const CommandParam.integer(name: 'skip', description: CliStrings.paramSkipLines, isRequired: false),
          const CommandParam.boolean(name: 'invert', description: CliStrings.paramInvertSign, isRequired: false),
          const CommandParam.integer(name: 'money-out', description: CliStrings.paramMoneyOutColumn, isRequired: false),
          const CommandParam.integer(name: 'money-in', description: CliStrings.paramMoneyInColumn, isRequired: false),
        ],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'), archived: false);
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final result = imports.saveProfile(
            accountId: account.id,
            delimiter: args.text('delimiter'),
            dateColumn: args.integer('date-column'),
            dateFormat: args.text('date-format'),
            amountColumn: args.optionalInteger('amount'),
            moneyOutColumn: args.optionalInteger('money-out'),
            moneyInColumn: args.optionalInteger('money-in'),
            payeeColumns: args.optionalIntegerList('payee') ?? const [],
            notesColumns: args.optionalIntegerList('notes') ?? const [],
            decimalSeparator: args.optionalText('decimal') ?? ImportProfile.commaSeparator,
            encoding: args.optionalText('encoding') ?? ImportEncoding.utf8.name,
            skipLines: args.optionalInteger('skip') ?? 1,
            invertSign: args.optionalBoolean('invert') ?? false,
          );
          return dataResult(result, (_) => CliStrings.importProfileSaved(account.name));
        },
      ),
      CommandDescriptor(
        id: 'preview',
        description: CliStrings.importPreviewDescription,
        params: [accountParam(), _fileParam],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'), archived: false);
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final file = await _readFile(args, context);
          final bytes = file.data;
          if (bytes == null) {
            return failureOf(file);
          }
          final result = imports.preview(account.id, bytes);
          final preview = result.data;
          if (preview == null) {
            return failureOf(result);
          }
          return OpResult.okData(_previewTable(preview));
        },
      ),
      CommandDescriptor(
        id: 'stage',
        description: CliStrings.importStageDescription,
        params: [accountParam(), _fileParam],
        handler: (args, context) async {
          final found = lookup.account(args.text('account'), archived: false);
          final account = found.data;
          if (account == null) {
            return failureOf(found);
          }
          final file = await _readFile(args, context);
          final bytes = file.data;
          if (bytes == null) {
            return failureOf(file);
          }
          return dataResult(imports.stage(account.id, bytes), _stageMessage);
        },
      ),
      CommandDescriptor(
        id: 'list',
        description: CliStrings.importListDescription,
        params: [accountParam(isRequired: false)],
        handler: (args, context) async {
          final name = args.optionalText('account');
          final found = name == null ? null : lookup.account(name, archived: false);
          if (found != null && !found.ok) {
            return failureOf(found);
          }
          final accountNames = lookup.accountNamesById();
          final categoryNames = lookup.categoryNamesById();
          final showsSuggestions = imports.suggestionsEnabled;
          return OpResult.okData(
            TableOutput(
              columns: [
                CliStrings.columnId,
                CliStrings.columnAccount,
                CliStrings.columnDate,
                CliStrings.columnPayee,
                CliStrings.columnAmount,
                CliStrings.columnMatch,
                if (showsSuggestions) CliStrings.columnSuggestion,
              ],
              rows: [
                for (final line in imports.list(accountId: found?.data?.id))
                  CommandTableRow([
                    HistoryService.shortId(line.row.id),
                    accountNames[line.row.accountId] ?? '',
                    DayDate.format(line.row.dateMs),
                    line.row.payee,
                    Money.formatCurrency(line.row.amountCents),
                    _matchCell(line),
                    if (showsSuggestions) _suggestionCell(line, accountNames, categoryNames),
                  ]),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'post',
        description: CliStrings.importPostDescription,
        params: [
          _idParam,
          CommandParam.choice(
            name: 'category',
            description: CliStrings.paramCategory,
            valuesProvider: lookup.unarchivedCategoryNames,
            isRequired: false,
          ),
          CommandParam.choice(
            name: 'transfer',
            description: CliStrings.paramTransferAccount,
            valuesProvider: lookup.unarchivedAccountNames,
            isRequired: false,
          ),
          _notesParam,
          _monthParam,
        ],
        handler: (args, context) async {
          final categoryName = args.optionalText('category');
          final category = categoryName == null ? null : lookup.category(categoryName, archived: false);
          if (category != null && !category.ok) {
            return failureOf(category);
          }
          final transferName = args.optionalText('transfer');
          final transfer = transferName == null ? null : lookup.account(transferName, archived: false);
          if (transfer != null && !transfer.ok) {
            return failureOf(transfer);
          }
          final result = imports.post(
            args.text('id'),
            categoryId: category?.data?.id,
            transferAccountId: transfer?.data?.id,
            notes: args.optionalText('notes'),
            budgetMonth: args.optionalText('month'),
          );
          return dataResult(result, (transaction) => CliStrings.importPosted(transaction.id));
        },
      ),
      CommandDescriptor(
        id: 'post-suggested',
        description: CliStrings.importPostSuggestedDescription,
        params: [accountParam(isRequired: false)],
        handler: (args, context) async {
          final name = args.optionalText('account');
          final found = name == null ? null : lookup.account(name, archived: false);
          if (found != null && !found.ok) {
            return failureOf(found);
          }
          if (!imports.suggestionsEnabled) {
            return const OpResult.fail(code: OpErrorCode.notAllowed, message: CliStrings.importSuggestionsOff);
          }
          return dataResult(imports.postSuggested(accountId: found?.data?.id), CliStrings.importPostedSuggested);
        },
      ),
      CommandDescriptor(
        id: 'link',
        description: CliStrings.importLinkDescription,
        params: const [_idParam, _transactionParam],
        handler: (args, context) async => dataResult(
          imports.link(args.text('id'), transactionId: args.optionalText('transaction')),
          (transaction) => CliStrings.importLinked(transaction.id),
        ),
      ),
      CommandDescriptor(
        id: 'discard',
        description: CliStrings.importDiscardDescription,
        params: const [_idParam],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          final result = imports.discard(args.text('id'));
          return result.ok ? OpResult.okData(const MessageOutput(CliStrings.importDiscarded)) : failureOf(result);
        },
      ),
      CommandDescriptor(
        id: 'discard-all',
        description: CliStrings.importDiscardAllDescription,
        params: [accountParam(isRequired: false)],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          final name = args.optionalText('account');
          final found = name == null ? null : lookup.account(name, archived: false);
          if (found != null && !found.ok) {
            return failureOf(found);
          }
          return dataResult(imports.discardAll(accountId: found?.data?.id), CliStrings.importDiscardedAll);
        },
      ),
      CommandDescriptor(
        id: 'discard-duplicates',
        description: CliStrings.importDiscardDuplicatesDescription,
        params: [accountParam(isRequired: false)],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          final name = args.optionalText('account');
          final found = name == null ? null : lookup.account(name, archived: false);
          if (found != null && !found.ok) {
            return failureOf(found);
          }
          return dataResult(imports.discardDuplicates(accountId: found?.data?.id), CliStrings.importDiscardedAll);
        },
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

Future<OpResult<Uint8List>> _readFile(CommandArgs args, CommandContext context) =>
    context.files.readBytes(args.text('file'));

TableOutput _previewTable(ImportPreview preview) => TableOutput(
  columns: const [
    CliStrings.columnLine,
    CliStrings.columnDate,
    CliStrings.columnPayee,
    CliStrings.columnNotes,
    CliStrings.columnAmount,
    CliStrings.columnError,
  ],
  rows: [
    for (final row in preview.rows)
      CommandTableRow([
        row.lineNumber.toString(),
        DayDate.format(row.dateMs),
        row.payee,
        row.notes,
        Money.formatCurrency(row.amountCents),
        '',
      ]),
    for (final error in preview.errors) CommandTableRow([error.lineNumber.toString(), '', '', '', '', error.message]),
  ],
);

String _stageMessage(ImportStageResult result) => [
  CliStrings.importStaged(result.stagedCount),
  if (result.alreadyImportedCount > 0) CliStrings.importAlreadyImportedCount(result.alreadyImportedCount),
  if (result.alreadyStagedCount > 0) CliStrings.importRefreshedCount(result.alreadyStagedCount),
  for (final error in result.errors) CliStrings.importLineSkipped(error.lineNumber, error.message),
].join(' ');

String _suggestionCell(StagedLine line, Map<String, String> accountNames, Map<String, String> categoryNames) {
  final suggestion = line.suggestion;
  final transfer = accountNames[suggestion?.transferAccountId];
  return [
    ?categoryNames[suggestion?.categoryId],
    if (transfer != null) CliStrings.importSuggestedTransfer(transfer),
  ].join(', ');
}

String _matchCell(StagedLine line) {
  final match = line.match;
  return match == null ? '' : CliStrings.importPossibleDuplicate(DayDate.format(match.dateOccurred), match.payee);
}
