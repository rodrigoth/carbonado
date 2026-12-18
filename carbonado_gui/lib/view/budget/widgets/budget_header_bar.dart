import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_gui/view/budget/budget_controller.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/page_header_bar.dart';
import 'package:carbonado_ui/view/common/page_icons.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/icon_button_widget.dart';

class BudgetHeaderBar extends StatelessWidget {
  const BudgetHeaderBar({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BudgetController>();
    final loc = AppLocalizations.of(context)!;

    return PageHeaderBar(
      icon: PageIcons.budget,
      title: loc.nav_budget,
      actions: (compact) => [
        Tooltip(
          message: loc.budget_previousMonth,
          child: IconButtonWidget(
            icon: Icons.arrow_back,
            buttonWidth: ViewSettings.iconButtonWidth,
            onPressed: controller.showPreviousMonth,
          ),
        ),
        SizedBox(
          width: ViewSettings.monthLabelWidth,
          child: Text(
            DateFormat.yMMMM().format(DateTime(controller.month.year, controller.month.month)),
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
        Tooltip(
          message: loc.budget_nextMonth,
          child: IconButtonWidget(
            icon: Icons.arrow_forward,
            buttonWidth: ViewSettings.iconButtonWidth,
            onPressed: controller.showNextMonth,
          ),
        ),
        HeaderButton(
          compact: compact,
          icon: Icons.copy_all_outlined,
          label: loc.budget_copyPlans,
          onPressed: () => _onCopyPressed(context, controller),
        ),
      ],
    );
  }

  void _onCopyPressed(BuildContext context, BudgetController controller) {
    final loc = AppLocalizations.of(context)!;
    final result = controller.copyPreviousPlans();

    showOpResult(context, result, successMessage: loc.budget_plansCopied(result.data?.length ?? 0));
  }
}
