import 'package:material_ui/material_ui.dart';
import 'package:carbonado_domain/api/asset_split_parser.dart';
import 'package:carbonado_domain/api/op_result.dart';
import 'package:carbonado_domain/dto/asset_class.dart';
import 'package:carbonado_domain/entities/account.dart';
import 'package:carbonado_domain/strings/strings.dart';
import 'package:carbonado_domain/util/money.dart';
import 'package:carbonado_ui/l10n/app_localizations.dart';
import 'package:carbonado_ui/theme/status_colors.dart';
import 'package:carbonado_gui/view/accounts/accounts_controller.dart';
import 'package:carbonado_ui/view/common/asset_class_appearance.dart';
import 'package:carbonado_ui/view/common/flex_table.dart';
import 'package:carbonado_ui/view/common/form_dialog.dart';
import 'package:carbonado_ui/view/common/form_fields.dart';
import 'package:carbonado_ui/view/common/view_settings.dart';

class AssetClassesDialog extends StatefulWidget {
  final AccountsController controller;
  final Account account;

  const AssetClassesDialog({super.key, required this.controller, required this.account});

  @override
  State<AssetClassesDialog> createState() => _AssetClassesDialogState();
}

class _AssetClassesDialogState extends State<AssetClassesDialog> {
  late final int _balanceCents = widget.controller.statsOf(widget.account).balanceCents;
  final Map<AssetClass, TextEditingController> _amounts = {
    for (final assetClass in AssetClass.values) assetClass: TextEditingController(),
  };
  final Set<AssetClass> _selected = {};

  @override
  void initState() {
    super.initState();
    for (final share in widget.account.assetSplit.allocate(_balanceCents)) {
      _selected.add(share.assetClass);
      _setAmount(share.assetClass, share.cents);
    }
  }

  @override
  void dispose() {
    for (final controller in _amounts.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return FormDialog(
      title: loc.accounts_assetClassesTitle(widget.account.name),
      submitLabel: loc.common_save,
      onSubmit: _submit,
      children: [
        _buildHeader(context),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: ViewSettings.assetClassRowGap,
          children: [
            for (final MapEntry(key: assetClass, value: controller) in _amounts.entries)
              _AssetClassRow(
                assetClass: assetClass,
                isSelected: _selected.contains(assetClass),
                onToggled: () => _onToggled(assetClass),
                trailing: _selected.contains(assetClass) ? _buildAmount(context, assetClass, controller) : null,
              ),
          ],
        ),
        if (_isMixed) _buildSummary(context),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final loc = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: Text(
            loc.accounts_assetClassesHint,
            style: TextStyle(
              fontSize: ViewSettings.labelFontSize,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: ViewSettings.tableCellGap),
        TableText(
          loc.accounts_assetClassesBalance(Money.formatCurrency(_balanceCents)),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildAmount(BuildContext context, AssetClass assetClass, TextEditingController controller) {
    if (!_isMixed) return MoneyText(_balanceCents, bold: true);

    final total = _totalCents;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        FormTextField(
          controller: controller,
          width: ViewSettings.assetClassAmountWidth,
          allowedPattern: Money.positiveInputPattern,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
        ),
        SizedBox(
          width: ViewSettings.assetClassPercentWidth,
          child: Text(
            total == 0 ? '' : Money.formatPercent(_centsOf(assetClass) / total),
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: ViewSettings.tableHeaderFontSize,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final loc = AppLocalizations.of(context)!;
    final left = _leftCents;
    final (icon, color, text) = switch (left) {
      0 when _balanceCents == 0 => (Icons.error_outline, cs.error, AssetStrings.totalZero),
      0 => (Icons.check_circle_outline, StatusColors.positive, loc.accounts_assetClassesMatch),
      > 0 => (
        Icons.info_outline,
        cs.onSurfaceVariant,
        loc.accounts_assetClassesLeft(Money.formatCurrency(left)),
      ),
      _ => (Icons.error_outline, cs.error, loc.accounts_assetClassesOver(Money.formatCurrency(-left))),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: ViewSettings.titleGap,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(ViewSettings.assetSplitBarRadius),
          child: SizedBox(
            height: ViewSettings.assetSplitBarHeight,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final assetClass in _amounts.keys)
                  if (_selected.contains(assetClass) && _centsOf(assetClass) > 0)
                    Expanded(
                      flex: _centsOf(assetClass),
                      child: ColoredBox(color: AssetClassAppearance.colorOf(assetClass)),
                    ),
                if (left > 0)
                  Expanded(
                    flex: left,
                    child: ColoredBox(color: cs.surfaceContainerHighest),
                  ),
              ],
            ),
          ),
        ),
        Row(
          children: [
            Icon(icon, size: ViewSettings.errorIconSize, color: color),
            const SizedBox(width: ViewSettings.errorIconGap),
            Expanded(
              child: Text(
                text,
                style: TextStyle(fontSize: ViewSettings.labelFontSize, color: color == cs.error ? color : null),
              ),
            ),
          ],
        ),
      ],
    );
  }

  bool get _isMixed => _selected.length > 1;

  int get _totalCents => _selected.fold(0, (sum, assetClass) => sum + _centsOf(assetClass));

  int get _leftCents => _balanceCents - _totalCents;

  int _centsOf(AssetClass assetClass) => Money.parseToCents(_amounts[assetClass]?.text ?? '') ?? 0;

  void _setAmount(AssetClass assetClass, int cents) => _amounts[assetClass]?.text = Money.format(cents);

  void _onToggled(AssetClass assetClass) {
    setState(() {
      if (_selected.remove(assetClass)) {
        if (_selected.length == 1) _setAmount(_selected.single, _balanceCents);
        return;
      }
      final left = _leftCents;
      _setAmount(assetClass, left > 0 ? left : 0);
      _selected.add(assetClass);
    });
  }

  OpResult<Object?> _submit() => widget.controller.setAssetClasses(widget.account, [
    if (_selected.length == 1)
      _selected.single.code
    else
      for (final assetClass in _amounts.keys)
        if (_selected.contains(assetClass)) AssetSplitParser.entryOf(assetClass, _centsOf(assetClass)),
  ]);
}

// ---------------------------------------------------------------------------
// Asset class row
// ---------------------------------------------------------------------------

class _AssetClassRow extends StatelessWidget {
  final AssetClass assetClass;
  final bool isSelected;
  final VoidCallback onToggled;
  final Widget? trailing;

  const _AssetClassRow({
    required this.assetClass,
    required this.isSelected,
    required this.onToggled,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final color = AssetClassAppearance.colorOf(assetClass);

    return Material(
      color: isSelected ? color.withValues(alpha: ViewSettings.assetClassSelectedAlpha) : Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(ViewSettings.fieldRadius),
        side: BorderSide(color: isSelected ? color : cs.outlineVariant),
      ),
      child: InkWell(
        canRequestFocus: false,
        onTap: onToggled,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: ViewSettings.assetClassRowHeight),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: ViewSettings.assetClassRowInset),
            child: Row(
              children: [
                Checkbox(
                  value: isSelected,
                  activeColor: color,
                  visualDensity: VisualDensity.compact,
                  semanticLabel: AssetStrings.nameOf(assetClass),
                  onChanged: (_) => onToggled(),
                ),
                const SizedBox(width: ViewSettings.assetClassRowGap),
                AssetClassBadge(assetClass),
                const SizedBox(width: ViewSettings.headerIconGap),
                Expanded(child: TableText(AssetStrings.nameOf(assetClass))),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
