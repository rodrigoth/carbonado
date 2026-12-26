import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/category_service.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_output.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/command/command_results.dart';
import 'package:carbonado_domain/dto/budget_month.dart';
import 'package:carbonado_domain/dto/category_stats.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/util/day_date.dart';
import 'package:carbonado_domain/util/money.dart';

// ---------------------------------------------------------------------------
// /categories
// ---------------------------------------------------------------------------

const _noteParam = CommandParam.text(name: 'note', description: CliStrings.paramCategoryNote, isRequired: false);
const _statsMonthParam = CommandParam.text(name: 'month', description: CliStrings.paramStatsMonth, isRequired: false);

CommandGroup buildCategoriesGroup({required CategoryService categories, required BudgetLookup lookup}) {
  final categoryParam = CommandParam.choice(
    name: 'category',
    description: CliStrings.paramCategory,
    valuesProvider: lookup.categoryNames,
  );

  return CommandGroup(
    id: 'categories',
    description: CliStrings.categoriesGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'list',
        description: CliStrings.categoriesListDescription,
        params: const [_statsMonthParam],
        handler: (args, context) async {
          final month = args.optionalText('month') ?? BudgetMonth.forDate(DateTime.now().millisecondsSinceEpoch).toString();
          final result = categories.stats(month);
          final stats = result.data;
          if (stats == null) {
            return failureOf(result);
          }
          final statsById = {for (final entry in stats) entry.categoryId: entry};
          return OpResult.okData(
            TableOutput(
              columns: const [
                CliStrings.columnName,
                CliStrings.columnType,
                CliStrings.columnRecurrent,
                CliStrings.columnArchived,
                CliStrings.columnNote,
                CliStrings.columnTransactions,
                CliStrings.columnLastUsed,
                CliStrings.columnMonthlyAverage,
                CliStrings.columnYearToDate,
              ],
              rows: [
                for (final category in categories.listUserCategories())
                  _categoryRow(category, statsById[category.id] ?? CategoryStats(categoryId: category.id)),
              ],
            ),
          );
        },
      ),
      CommandDescriptor(
        id: 'create',
        description: CliStrings.categoriesCreateDescription,
        params: [
          const CommandParam.text(name: 'name', description: CliStrings.paramCategory),
          CommandParam.choice(
            name: 'type',
            description: CliStrings.paramCategoryType,
            choices: [for (final type in CategoryType.values) type.name],
          ),
          const CommandParam.boolean(name: 'recurrent', description: CliStrings.paramRecurrent, isRequired: false),
          _noteParam,
        ],
        handler: (args, context) async {
          final result = categories.create(
            name: args.text('name'),
            type: args.text('type'),
            isRecurrent: args.optionalBoolean('recurrent') ?? false,
            note: args.optionalText('note') ?? '',
          );
          return dataResult(result, (category) => CliStrings.categoryCreated(category.name));
        },
      ),
      CommandDescriptor(
        id: 'update',
        description: CliStrings.categoriesUpdateDescription,
        params: [
          categoryParam,
          const CommandParam.text(name: 'name', description: CliStrings.paramCategory, isRequired: false),
          const CommandParam.boolean(name: 'recurrent', description: CliStrings.paramRecurrent, isRequired: false),
          _noteParam,
        ],
        handler: (args, context) async {
          final found = lookup.category(args.text('category'));
          final category = found.data;
          if (category == null) {
            return failureOf(found);
          }
          final result = categories.update(
            category.id,
            name: args.optionalText('name'),
            isRecurrent: args.optionalBoolean('recurrent'),
            note: args.optionalText('note'),
          );
          return dataResult(result, (updated) => CliStrings.categoryUpdated(updated.name));
        },
      ),
      CommandDescriptor(
        id: 'rename',
        description: CliStrings.categoriesRenameDescription,
        params: [
          categoryParam,
          const CommandParam.text(name: 'name', description: CliStrings.paramCategory),
        ],
        handler: (args, context) async {
          final found = lookup.category(args.text('category'));
          final category = found.data;
          if (category == null) {
            return failureOf(found);
          }
          final result = categories.rename(category.id, args.text('name'));
          return dataResult(result, (renamed) => CliStrings.categoryRenamed(category.name, renamed.name));
        },
      ),
      CommandDescriptor(
        id: 'archive',
        description: CliStrings.categoriesArchiveDescription,
        params: [
          CommandParam.choice(
            name: 'category',
            description: CliStrings.paramCategory,
            valuesProvider: lookup.unarchivedCategoryNames,
          ),
        ],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          final found = lookup.category(args.text('category'), archived: false);
          final category = found.data;
          if (category == null) {
            return failureOf(found);
          }
          return dataResult(
            categories.archive(category.id),
            (archived) => CliStrings.categoryArchived(archived.name),
          );
        },
      ),
      CommandDescriptor(
        id: 'restore',
        description: CliStrings.categoriesRestoreDescription,
        params: [
          CommandParam.choice(
            name: 'category',
            description: CliStrings.paramCategory,
            valuesProvider: lookup.archivedCategoryNames,
          ),
        ],
        handler: (args, context) async {
          final found = lookup.category(args.text('category'), archived: true);
          final category = found.data;
          if (category == null) {
            return failureOf(found);
          }
          return dataResult(
            categories.restore(category.id),
            (restored) => CliStrings.categoryRestored(restored.name),
          );
        },
      ),
      CommandDescriptor(
        id: 'delete',
        description: CliStrings.categoriesDeleteDescription,
        params: [categoryParam],
        destructiveWhen: (_) => true,
        handler: (args, context) async {
          final found = lookup.category(args.text('category'));
          final category = found.data;
          if (category == null) {
            return failureOf(found);
          }
          return messageResult(categories.delete(category.id), CliStrings.categoryDeleted(category.name));
        },
      ),
    ],
  );
}

// ---------------------------------------------------------------------------
// Rows
// ---------------------------------------------------------------------------

CommandTableRow _categoryRow(Category category, CategoryStats stats) {
  final lastUsed = stats.lastUsedMs;
  final average = stats.monthlyAverageCents;
  return CommandTableRow([
    category.name,
    category.type.name,
    category.isRecurrent ? CliStrings.yesLabel : '',
    category.archived ? CliStrings.yesLabel : '',
    category.note,
    stats.transactionCount.toString(),
    lastUsed == null ? '' : DayDate.format(lastUsed),
    average == null ? '' : Money.formatCurrency(average),
    Money.formatCurrency(stats.yearCents),
  ]);
}