import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:carbonado_domain/dto/investment/allocation.dart';
import 'package:carbonado_domain/dto/investment/asset_class_amount.dart';
import 'package:carbonado_domain/entities/investment.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
import 'package:carbonado_gui/view/accounts/widgets/target_dialog.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/labels.dart';
import 'package:carbonado_ui/view/common/risk_pill.dart';
import 'package:carbonado_ui/view/common/tile_section.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

// ---------------------------------------------------------------------------
// Allocation section
// ---------------------------------------------------------------------------

class AllocationSection extends StatelessWidget {
  const AllocationSection({super.key});

  @override
  Widget build(BuildContext context) {
    final allocation = context.watch<AccountsController>().allocation;
    final loc = AppLocalizations.of(context)!;

    return SectionCard(
      icon: Icons.pie_chart_outline,
      title: loc.allocation_title,
      trailing: loc.accounts_total(Money.formatCurrency(allocation.totalCents)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: ViewSettings.categorySectionPadding,
        children: [
          const _StatusLines(),
          const _Pyramid(),
          const _InvestField(),
          if (allocation.holdings.isNotEmpty) _HoldingsList(allocation.holdings),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Risk, safety cushion and reminder
// ---------------------------------------------------------------------------

class _StatusLines extends StatelessWidget {
  static const int _tenthsPerUnit = 10;

  const _StatusLines();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AccountsController>();
    final loc = AppLocalizations.of(context)!;
    final allocation = controller.allocation;
    final risks = allocation.risks;
    final reminder = controller.reminder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: ViewSettings.categoryTileTextGap,
      children: [
        if (allocation.totalCents == 0)
          FormHelpText(loc.allocation_empty)
        else
          Text(
            InvestmentStrings.riskSummary(risks.lowPercent, risks.mediumPercent, risks.highPercent),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        FormHelpText(loc.allocation_help),
        FormHelpText(_cushionText(loc, controller)),
        if (reminder.accountCount > 0)
          FormHelpText(
            toBeginningOfSentenceCase(
              InvestmentStrings.monthlyReminder(
                monthLabel(reminder.month),
                reminder.updatedCount,
                reminder.accountCount,
              ),
            ),
          ),
      ],
    );
  }

  String _cushionText(AppLocalizations loc, AccountsController controller) {
    final cushion = controller.cushion;
    if (cushion == null) return loc.allocation_cushionMissing;

    final tenths = cushion.coveredMonthTenths;

    return '${InvestmentStrings.safetyCushion(tenths ~/ _tenthsPerUnit, tenths % _tenthsPerUnit)} '
        '${InvestmentStrings.cushionBasis(cushion.basedOnMonths)}';
  }
}

// ---------------------------------------------------------------------------
// Pyramid
// ---------------------------------------------------------------------------

class _Pyramid extends StatelessWidget {
  static const int _tenthsPerUnit = 10;
  static final NumberFormat _shareFormat = NumberFormat('0.0');

  const _Pyramid();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AccountsController>();
    final loc = AppLocalizations.of(context)!;
    final split = controller.split;
    final headerStyle = TextStyle(
      fontSize: ViewSettings.tableHeaderFontSize,
      fontWeight: FontWeight.w600,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final pyramidWidth = constraints.maxWidth >= ViewSettings.pyramidWideContentWidth
            ? ViewSettings.pyramidWidth
            : ViewSettings.pyramidCompactWidth;

        return Column(
          spacing: ViewSettings.pyramidLevelGap,
          children: [
            _buildRow(pyramidWidth, const SizedBox.shrink(), [
              const TableText(''),
              TableText(loc.holdings_riskColumn, style: headerStyle),
              TableText(loc.allocation_amountColumn, style: headerStyle),
              TableText(loc.allocation_shareColumn, style: headerStyle),
              TableText(loc.allocation_targetColumn, style: headerStyle),
              TableText(split.isEmpty ? '' : loc.allocation_investColumn, style: headerStyle),
            ]),
            for (final level in controller.allocation.levels) _buildLevel(loc, pyramidWidth, level, split),
          ],
        );
      },
    );
  }

  Widget _buildLevel(AppLocalizations loc, double pyramidWidth, AllocationLevel level, List<AssetClassAmount> split) {
    final assetClass = level.assetClass;
    final targetPercent = level.targetPercent;

    return _buildRow(
      pyramidWidth,
      Tooltip(
        message: InvestmentStrings.riskExplanations[assetClass.name]!,
        child: CustomPaint(size: Size.infinite, painter: _LevelPainter(assetClass)),
      ),
      [
        TableText(assetClassLabel(assetClass), style: const TextStyle(fontWeight: FontWeight.w600)),
        RiskPill(assetClass),
        MoneyText(level.amountCents),
        TableText(loc.allocation_share(_shareFormat.format(level.shareTenths / _tenthsPerUnit))),
        TableText(targetPercent == null ? '' : loc.allocation_share('$targetPercent')),
        if (split.isEmpty) const TableText('') else MoneyText(split[assetClass.index].amountCents, bold: true),
      ],
    );
  }

  Widget _buildRow(double pyramidWidth, Widget shape, List<Widget> cells) {
    return SizedBox(
      height: ViewSettings.pyramidLevelHeight,
      child: Row(
        children: [
          SizedBox(width: pyramidWidth, height: ViewSettings.pyramidLevelHeight, child: shape),
          const SizedBox(width: ViewSettings.tableCellGap),
          Expanded(child: cells[0]),
          SizedBox(
            width: ViewSettings.holdingRiskWidth,
            child: Align(alignment: Alignment.centerLeft, child: cells[1]),
          ),
          for (final (index, width) in const [
            ViewSettings.allocationAmountWidth,
            ViewSettings.allocationPercentWidth,
            ViewSettings.allocationPercentWidth,
            ViewSettings.allocationAmountWidth,
          ].indexed)
            SizedBox(
              width: width,
              child: Align(alignment: Alignment.centerRight, child: cells[index + 2]),
            ),
        ],
      ),
    );
  }
}

class _LevelPainter extends CustomPainter {
  final AssetClass assetClass;

  const _LevelPainter(this.assetClass);

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.width / 2;
    final halfStep = center / AssetClass.values.length;
    final top = halfStep * assetClass.index;
    final bottom = top + halfStep;

    canvas.drawPath(
      Path()
        ..moveTo(center - top, 0)
        ..lineTo(center + top, 0)
        ..lineTo(center + bottom, size.height)
        ..lineTo(center - bottom, size.height)
        ..close(),
      Paint()..color = riskColor(assetClass.risk),
    );
  }

  @override
  bool shouldRepaint(_LevelPainter oldDelegate) => oldDelegate.assetClass != assetClass;
}

// ---------------------------------------------------------------------------
// Target and amount to invest
// ---------------------------------------------------------------------------

class _InvestField extends StatefulWidget {
  const _InvestField();

  @override
  State<_InvestField> createState() => _InvestFieldState();
}

class _InvestFieldState extends State<_InvestField> {
  static final RegExp _trailingSeparator = RegExp(r'[.,]$');

  final TextEditingController _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final hasTarget = context.watch<AccountsController>().target != null;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      spacing: ViewSettings.tableCellGap,
      children: [
        if (hasTarget)
          FormMoneyField(
            label: loc.allocation_investAmount,
            controller: _amountController,
            allowNegative: false,
            onChanged: _onAmountChanged,
          ),
        Expanded(child: FormHelpText(hasTarget ? loc.allocation_investHelp : loc.allocation_targetMissing)),
        OutlinedButton.icon(
          onPressed: _onTargetPressed,
          icon: const Icon(Icons.tune, size: ViewSettings.rowActionSize),
          label: Text(hasTarget ? loc.allocation_editTarget : loc.allocation_setTarget),
        ),
      ],
    );
  }

  void _onAmountChanged(String text) => context.read<AccountsController>().setInvestAmount(
    Money.parseToCents(text.replaceFirst(_trailingSeparator, '')) ?? 0,
  );

  void _onTargetPressed() {
    showFormDialog(
      context,
      dialog: TargetDialog(controller: context.read<AccountsController>()),
      successMessage: AppLocalizations.of(context)!.allocation_targetSaved,
    );
  }
}

// ---------------------------------------------------------------------------
// List of all holdings
// ---------------------------------------------------------------------------

class _HoldingsList extends StatelessWidget {
  final List<AllocationHolding> holdings;

  const _HoldingsList(this.holdings);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        Text(loc.allocation_holdings, style: const TextStyle(fontWeight: FontWeight.w600)),
        FlexTable(
          expand: false,
          emptyText: '',
          columns: [
            FlexColumn(loc.field_assetClass, flex: 3),
            FlexColumn(loc.holdings_riskColumn, width: ViewSettings.holdingRiskWidth),
            FlexColumn(loc.holdings_column, flex: 3),
            FlexColumn(loc.allocation_accountColumn, flex: 2),
            FlexColumn(loc.field_institution, flex: 2),
            FlexColumn(loc.field_owner, flex: 2),
            FlexColumn(loc.allocation_amountColumn, width: ViewSettings.allocationAmountWidth, alignEnd: true),
          ],
          rows: [
            for (final assetClass in AssetClass.values)
              for (final (index, holding) in _ofClass(assetClass).indexed) _buildRow(loc, holding, isFirst: index == 0),
          ],
        ),
      ],
    );
  }

  FlexTableRow _buildRow(AppLocalizations loc, AllocationHolding holding, {required bool isFirst}) {
    final investment = holding.position.investment;
    final account = holding.account;
    final type = account.accountType;
    final explanation = type == null ? null : accountTypeExplanation(loc, type);
    final accountName = TableText(account.name);

    return FlexTableRow([
      TableText(
        isFirst ? assetClassLabel(investment.assetClass) : '',
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      RiskPill(investment.assetClass),
      TableText(investment.name),
      if (explanation == null) accountName else Tooltip(message: explanation, child: accountName),
      TableText(account.institution ?? ''),
      TableText(account.owner ?? ''),
      MoneyText(holding.position.amountCents!),
    ]);
  }

  List<AllocationHolding> _ofClass(AssetClass assetClass) =>
      holdings.where((holding) => holding.position.investment.assetClass == assetClass).toList()
        ..sort((a, b) => b.position.amountCents!.compareTo(a.position.amountCents!));
}
