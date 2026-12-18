import 'package:carbonado_cli/app/budget/budget_lookup.dart';
import 'package:carbonado_cli/strings/strings.dart';
import 'package:carbonado_domain/api/plan_service.dart';
import 'package:carbonado_domain/command/command_descriptor.dart';
import 'package:carbonado_domain/command/command_group.dart';
import 'package:carbonado_domain/command/command_param.dart';
import 'package:carbonado_domain/util/money.dart';

// ---------------------------------------------------------------------------
// /plans
// ---------------------------------------------------------------------------

CommandGroup buildPlansGroup({required PlanService plans, required BudgetLookup lookup}) {
  return CommandGroup(
    id: 'plans',
    description: CliStrings.plansGroupDescription,
    commands: [
      CommandDescriptor(
        id: 'set',
        description: CliStrings.plansSetDescription,
        params: [
          CommandParam.choice(
            name: 'category',
            description: CliStrings.paramCategory,
            valuesProvider: lookup.categoryNames,
          ),
          const CommandParam.text(name: 'month', description: CliStrings.paramMonth),
          const CommandParam.text(name: 'amount', description: CliStrings.paramPlannedAmount),
        ],
        handler: (args, context) async {
          final found = lookup.category(args.text('category'));
          final category = found.data;
          if (category == null) {
            return failureOf(found);
          }
          final amount = args.text('amount');
          final amountCents = Money.parseToCents(amount);
          if (amountCents == null) {
            return invalidAmount(amount);
          }
          final month = args.text('month');
          final result = plans.setPlanned(categoryId: category.id, month: month, amountCents: amountCents);
          return dataResult(result, (_) => CliStrings.planSet(category.name, month));
        },
      ),
      CommandDescriptor(
        id: 'copy',
        description: CliStrings.plansCopyDescription,
        params: const [
          CommandParam.text(name: 'from', description: CliStrings.paramFromMonth),
          CommandParam.text(name: 'to', description: CliStrings.paramToMonth),
        ],
        handler: (args, context) async {
          final from = args.text('from');
          final to = args.text('to');
          final result = plans.copyRecurrent(from: from, to: to);
          return dataResult(result, (copies) => CliStrings.plansCopied(copies.length, from, to));
        },
      ),
    ],
  );
}
