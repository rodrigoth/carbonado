import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/month_summary.dart';
import 'package:carbonado_domain/entities/category.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/account_appearance.dart';
import 'package:carbonado_gui/view/budget/budget_controller.dart';
import 'package:carbonado_ui/view/common/budget_widgets.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/op_result_feedback.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';
import 'package:carbonado_ui/widgets/app_panel_bar.dart';

class BudgetContent extends StatelessWidget {
  const BudgetContent({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BudgetController>();
    final summary = controller.summary;

    if (summary == null) return const AppPanelBar(child: SizedBox.expand());

    return AppPanelBar(
      child: Scrollbar(
        controller: controller.scrollController,
        child: SingleChildScrollView(
          controller: controller.scrollController,
          padding: const EdgeInsets.only(right: ViewSettings.scrollbarGutter),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ViewSettings.categorySectionGap,
            children: [
              _Summary(summary),
              _TypeSection(type: CategoryType.income, totals: summary.income),
              _TypeSection(type: CategoryType.debt, totals: summary.debt),
              _TypeSection(type: CategoryType.expense, totals: summary.expense),
              _TypeSection(type: CategoryType.saving, totals: summary.saving),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Summary
// ---------------------------------------------------------------------------

class _Summary extends StatelessWidget {
  final MonthSummary summary;

  const _Summary(this.summary);

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (ViewSettings.isCompactContent(constraints)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ViewSettings.toolbarSpacing,
            children: [_LeftoverCard(summary), IntrinsicHeight(child: _buildTiles(context))],
          );
        }

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: ViewSettings.toolbarSpacing,
            children: [
              Expanded(flex: ViewSettings.leftoverFlex, child: _LeftoverCard(summary)),
              Expanded(flex: ViewSettings.summaryTilesFlex, child: _buildTiles(context)),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTiles(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      spacing: ViewSettings.toolbarSpacing,
      children: [
        _buildTileRow([
          SummaryTile(icon: Icons.login, label: loc.budget_carryIn, cents: summary.carryInCents),
          SummaryTile(icon: Icons.south_west, label: loc.budget_income, cents: summary.income.realCents),
          SummaryTile(icon: Icons.tune, label: loc.budget_adjustments, cents: summary.adjustmentsCents),
        ]),
        _buildTileRow([
          SummaryTile(icon: Icons.credit_card_outlined, label: loc.budget_debt, cents: summary.debt.realCents),
          SummaryTile(icon: Icons.north_east, label: loc.budget_expenses, cents: summary.expense.realCents),
          SummaryTile(icon: Icons.savings_outlined, label: loc.budget_savings, cents: summary.saving.realCents),
        ]),
      ],
    );
  }

  Widget _buildTileRow(List<SummaryTile> tiles) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ViewSettings.toolbarSpacing,
        children: tiles,
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Leftover card
// ---------------------------------------------------------------------------

class _LeftoverCard extends StatelessWidget {
  final MonthSummary summary;

  const _LeftoverCard(this.summary);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final cents = summary.leftoverCents;
    final plannedCents = summary.plannedLeftoverCents;

    return Container(
      padding: const EdgeInsets.all(ViewSettings.leftoverPadding),
      decoration: BoxDecoration(
        color: cs.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(ViewSettings.panelRadius),
        border: Border.all(color: cs.primary.withValues(alpha: ViewSettings.panelBorderAlpha)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined, size: ViewSettings.headerIconSize, color: cs.primary),
              const SizedBox(width: ViewSettings.summaryIconGap),
              Text(
                loc.budget_leftover,
                style: TextStyle(
                  fontSize: ViewSettings.titleFontSize,
                  fontWeight: FontWeight.w600,
                  color: cs.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: ViewSettings.summaryValueGap),
          Text(
            Money.formatCurrency(cents),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: ViewSettings.leftoverValueFontSize,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: cents < 0 ? cs.error : cs.onSurface,
            ),
          ),
          const SizedBox(height: ViewSettings.summaryValueGap),
          Text(
            loc.budget_leftoverFormula,
            style: TextStyle(fontSize: ViewSettings.summaryLabelFontSize, color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: ViewSettings.plannedLeftoverGap),
          Row(
            spacing: ViewSettings.summaryIconGap,
            children: [
              Expanded(
                child: Text(
                  loc.budget_plannedLeftover,
                  style: TextStyle(fontSize: ViewSettings.titleFontSize, color: cs.onSurfaceVariant),
                ),
              ),
              Text(
                Money.formatCurrency(plannedCents),
                style: TextStyle(
                  fontSize: ViewSettings.summaryValueFontSize,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: plannedCents < 0 ? cs.error : cs.onSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Type section
// ---------------------------------------------------------------------------

class _TypeSection extends StatelessWidget {
  final CategoryType type;
  final PlanTotals totals;

  const _TypeSection({required this.type, required this.totals});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<BudgetController>();
    final loc = AppLocalizations.of(context)!;
    final lines = controller.linesOf(type);
    final isExpense = type == CategoryType.expense;

    return SectionCard(
      icon: _icon,
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      title: loc.budget_sectionTitle(categoryTypeLabel(loc, type), lines.length),
      trailing: loc.budget_sectionTotals(
        Money.formatCurrency(totals.plannedCents),
        Money.formatCurrency(totals.realCents),
        Money.formatCurrency(totals.remainingCents),
      ),
      child: FlexTable(
        expand: false,
        emptyText: loc.budget_noCategories,
        columns: [
          FlexColumn(loc.column_category, flex: 3),
          FlexColumn(loc.column_progress, flex: 2),
          FlexColumn(loc.column_planned, alignEnd: true),
          FlexColumn(loc.column_real, alignEnd: true),
          FlexColumn(loc.column_remaining, alignEnd: true),
        ],
        rows: [
          for (final line in lines)
            FlexTableRow([
              line.isAccount
                  ? _AccountCell(account: controller.accountOf(line), name: line.name)
                  : CategoryCell(category: controller.categoryOf(line), name: line.name),
              UsageBar(
                realCents: line.realCents,
                plannedCents: line.plannedCents,
                category: controller.categoryOf(line),
                warnWhenOver: isExpense,
              ),
              _PlannedField(
                key: ValueKey('${controller.month}:${line.categoryId}'),
                line: line,
                enabled:
                    !(controller.categoryOf(line)?.archived ?? false) &&
                    !(controller.accountOf(line)?.archived ?? false),
              ),
              MoneyText(line.realCents),
              MoneyText(line.remainingCents, bold: isExpense && line.remainingCents < 0, colorNegative: isExpense),
            ], onTap: () => controller.openTransactions(line)),
        ],
      ),
    );
  }

  IconData get _icon => switch (type) {
    CategoryType.income => Icons.south_west,
    CategoryType.debt => Icons.credit_card_outlined,
    CategoryType.expense => Icons.north_east,
    CategoryType.saving => Icons.savings_outlined,
  };
}

// ---------------------------------------------------------------------------
// Account cell
// ---------------------------------------------------------------------------

class _AccountCell extends StatelessWidget {
  final Account? account;
  final String name;

  const _AccountCell({required this.account, required this.name});

  @override
  Widget build(BuildContext context) {
    final account = this.account;

    return Row(
      children: [
        if (account != null) AccountBadge(account),
        const SizedBox(width: ViewSettings.summaryIconGap),
        Expanded(child: TableText(name)),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Planned amount field
// ---------------------------------------------------------------------------

class _PlannedField extends StatefulWidget {
  final CategoryLine line;
  final bool enabled;

  const _PlannedField({super.key, required this.line, required this.enabled});

  @override
  State<_PlannedField> createState() => _PlannedFieldState();
}

class _PlannedFieldState extends State<_PlannedField> {
  late final TextEditingController _textController = TextEditingController(text: _plannedText);
  final FocusNode _focusNode = FocusNode();

  String get _plannedText => Money.format(widget.line.plannedCents);

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void didUpdateWidget(covariant _PlannedField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_focusNode.hasFocus && oldWidget.line.plannedCents != widget.line.plannedCents) {
      _textController.text = _plannedText;
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: ViewSettings.plannedFieldWidth,
      child: TextField(
        controller: _textController,
        focusNode: _focusNode,
        enabled: widget.enabled,
        textAlign: TextAlign.end,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [patternFormatter(Money.positiveInputPattern)],
        style: const TextStyle(fontSize: ViewSettings.tableFontSize),
        decoration: fieldDecoration(),
        onSubmitted: (_) => _focusNode.unfocus(),
        onTapOutside: (_) => _focusNode.unfocus(),
      ),
    );
  }

  void _onFocusChanged() {
    if (_focusNode.hasFocus) return;

    final result = context.read<BudgetController>().setPlanned(widget.line, _textController.text);
    if (result.ok) return;

    _textController.text = _plannedText;
    showOpResult(context, result);
  }
}
