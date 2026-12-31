import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/year_overview.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_gui/view/dashboard/dashboard_controller.dart';
import 'package:carbonado_gui/view/dashboard/widgets/asset_allocation_section.dart';
import 'package:carbonado_gui/view/dashboard/widgets/attention_section.dart';
import 'package:carbonado_gui/view/dashboard/widgets/expense_categories_section.dart';
import 'package:carbonado_gui/view/dashboard/widgets/investment_gains_section.dart';
import 'package:carbonado_gui/view/dashboard/widgets/monthly_trend_section.dart';
import 'package:carbonado_gui/view/dashboard/widgets/net_worth_section.dart';
import 'package:carbonado_gui/view/dashboard/widgets/over_budget_section.dart';
import 'package:carbonado_gui/view/dashboard/widgets/savings_rate_section.dart';
import 'package:carbonado_gui/view/dashboard/widgets/year_totals_section.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<DashboardController>();
    final overview = controller.overview;
    final hasInvestments = controller.investmentGains.accounts.isNotEmpty;

    if (overview == null) return const AppPanelBar(child: SizedBox.expand());

    return AppPanelBar(
      child: Scrollbar(
        controller: controller.scrollController,
        child: SingleChildScrollView(
          controller: controller.scrollController,
          padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
          child: LayoutBuilder(
            builder: (context, constraints) => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: ViewSettings.categorySectionGap,
              children: ViewSettings.isWideContent(constraints)
                  ? _buildWideSections(overview, hasInvestments: hasInvestments)
                  : _buildSections(
                      overview,
                      compact: ViewSettings.isCompactContent(constraints),
                      hasInvestments: hasInvestments,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSections(YearOverview overview, {required bool compact, required bool hasInvestments}) {
    return [
      YearTotalsSection(overview: overview),
      _buildPair(
        const MonthlyTrendSection(),
        const SavingsRateSection(),
        ViewSettings.trendFlex,
        ViewSettings.savingsFlex,
        compact: compact,
      ),
      _buildPair(
        const ExpenseCategoriesSection(),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ViewSettings.categorySectionGap,
          children: [OverBudgetSection(), AttentionSection()],
        ),
        1,
        1,
        compact: compact,
      ),
      ..._buildWealthSections(hasInvestments: hasInvestments),
    ];
  }

  List<Widget> _buildWideSections(YearOverview overview, {required bool hasInvestments}) {
    return [
      _buildEqualPair(
        YearTotalsSection(overview: overview),
        const AttentionSection(),
        ViewSettings.trendFlex,
        ViewSettings.savingsFlex,
      ),
      _buildChartPair(),
      _buildEqualPair(const ExpenseCategoriesSection(), const OverBudgetSection(), 1, 1),
      ..._buildWealthSections(hasInvestments: hasInvestments),
    ];
  }

  List<Widget> _buildWealthSections({required bool hasInvestments}) => [
    const NetWorthSection(),
    if (hasInvestments) ...const [InvestmentGainsSection(), AssetAllocationSection()],
  ];

  Widget _buildEqualPair(Widget first, Widget second, int firstFlex, int secondFlex) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ViewSettings.categorySectionGap,
        children: [
          Expanded(flex: firstFlex, child: first),
          Expanded(flex: secondFlex, child: second),
        ],
      ),
    );
  }

  Widget _buildChartPair() {
    return Table(
      columnWidths: {
        0: FlexColumnWidth(ViewSettings.trendFlex.toDouble()),
        1: const FixedColumnWidth(ViewSettings.categorySectionGap),
        2: FlexColumnWidth(ViewSettings.savingsFlex.toDouble()),
      },
      children: const [
        TableRow(
          children: [
            MonthlyTrendSection(),
            SizedBox.shrink(),
            TableCell(verticalAlignment: TableCellVerticalAlignment.fill, child: SavingsRateSection(fill: true)),
          ],
        ),
      ],
    );
  }

  Widget _buildPair(Widget first, Widget second, int firstFlex, int secondFlex, {required bool compact}) {
    if (compact) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ViewSettings.categorySectionGap,
        children: [first, second],
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ViewSettings.categorySectionGap,
      children: [
        Expanded(flex: firstFlex, child: first),
        Expanded(flex: secondFlex, child: second),
      ],
    );
  }
}
